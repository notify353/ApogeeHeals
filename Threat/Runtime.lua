local _, A = ...
local Runtime, Model, View = {}, A.ThreatModel, A.ThreatView
A.Threat = Runtime

local RECOVERY_INTERVAL = 0.1
local STRIP_RETRY_INTERVAL = 0.5
local DEMO_INTERVAL = 0.05
local TOTEM_TYPE_ID = 11

local function isNameplate(unit)
    return A.Access.Readable(unit) and type(unit) == "string" and unit:match("^nameplate%d+$") ~= nil
end

local function isLive()
    return not Runtime.demo and not Runtime.suspended and A.db.threatEnabled == true
end

function Runtime.Reset()
    Runtime.model = Model.New()
    Runtime.exposed = {}
    Runtime.lastRefresh = 0
    Runtime.elapsed = 0
    Runtime.pending = nil
    Runtime.stripsPending = nil
    -- The list preserves event order. The set collapses repeated events.
    Runtime.pendingPlates = {}
    Runtime.queued = {}
    View.Clear()
end

-- Check access before GetUnit. Catching its error cannot prevent a blocked call.
local function readPlateUnit(plate)
    if not A.Access.Readable(plate) then return end
    if type(plate) ~= "table" and type(plate) ~= "userdata" then return end

    local access = plate.CanBeAccessedInContext
    if not A.Access.Readable(access) then return end
    if type(access) == "function" then
        if A.Access.Read(access, plate) ~= true then return end
    else
        local forbidden = plate.IsForbidden
        if not A.Access.Readable(forbidden) or A.Access.Read(forbidden, plate) ~= false then return end
    end
    return plate:GetUnit()
end

-- Only a readable numeric type can exclude a plate. The first result is
-- localized, and either result can be restricted in combat.
local function isTotem(unit)
    if type(UnitCreatureType) ~= "function" then return end
    local ok, _, id = pcall(UnitCreatureType, unit)
    if ok and A.Access.Readable(id) and type(id) == "number" and id > 0 and id % 1 == 0 then
        return id == TOTEM_TYPE_ID
    end
end

-- An exposed plate stores true when settled, or the time of its only retry.
-- Never carry a result across nameplate lifetimes.
local function admitPlate(unit)
    local totem = isTotem(unit)
    if totem then return end
    local retryAt = totem == nil and (Runtime.lastRefresh + Runtime.elapsed + RECOVERY_INTERVAL)
    Runtime.exposed[unit] = retryAt or true
    return true
end

function Runtime.Discover()
    local plates = A.Access.Read(C_NamePlate and C_NamePlate.GetNamePlates)
    if type(plates) ~= "table" then return end
    for _, plate in pairs(plates) do
        local ok, unit = pcall(readPlateUnit, plate)
        if ok and isNameplate(unit) and not Runtime.exposed[unit] then admitPlate(unit) end
    end
end

-- Only occupied rows receive these events. Use the bound unit, never the
-- possibly restricted event payload. A hit must not queue a threat refresh.
local stripEvents = {
    "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_CHANNEL_START",
    "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_CHANNEL_STOP",
}
local function registerStripEvents(row, unit)
    local complete = true
    for _, event in ipairs(stripEvents) do
        -- One unavailable event must not prevent later subscriptions.
        local ok, registered = pcall(row.RegisterUnitEvent, row, event, unit)
        if not ok or registered == false then complete = false end
    end
    return complete
end

local function onStripEvent(row, event)
    if not row.unit then return end
    if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
        if row.stripMode == "cast" or row.stripPending then return end
        row.stripPending = "health"
    elseif event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
        row.stripPending = "start"
    elseif row.stripPending ~= "start" then
        -- An older stop can arrive in the same frame as a new start.
        row.stripPending = "spell"
    end
    Runtime.stripsPending = true
end

local function refreshStrip(row, forceSpellCheck)
    local pending = row.stripPending
    row.stripPending = nil
    local checkSpell = forceSpellCheck or pending ~= "health"
    local active = View.PaintStrip(row, checkSpell)
    -- Health events must not postpone a pending spell check.
    if checkSpell then row.stripRetry = nil end
    if pending == "start" and row.stripMode ~= "cast" then
        -- A start can precede the spell data. Retry once on the recovery pass.
        row.stripRetry = Runtime.lastRefresh + Runtime.elapsed + RECOVERY_INTERVAL
    elseif not row.stripRetry and (active or not row.stripMode or row.stripEventsIncomplete) then
        row.stripRetry = Runtime.lastRefresh + Runtime.elapsed + STRIP_RETRY_INTERVAL
    end
end

-- A new plate can claim a free slot immediately. Use the same reading for
-- its first paint so restricted values never need to be stored in the model.
local function updateEnemy(unit, reason)
    local presence, warning, ok, tanking, raw = Model.Sample(unit)
    local entry = Model.Observe(Runtime.model, unit, presence, warning)
    if reason == "added" then Model.Fill(Runtime.model) end
    if entry and entry.slot then
        local row = View.rows[entry.slot]
        local changed = row.unit ~= unit
        if changed and row.unit then View.ClearRow(row) end
        View.Paint(row, unit, warning, ok, tanking, raw, reason == "threat")
        if changed then
            row.stripEventsIncomplete = not registerStripEvents(row, unit)
        end
        if changed or (row.stripRetry and Runtime.lastRefresh >= row.stripRetry) then
            refreshStrip(row, true)
        end
    end
end

local function syncRows()
    local model = Runtime.model
    repeat
        Model.Fill(model)
        for i = 1, Model.MAX_ROWS do
            local unit, row = model.slots[i], View.rows[i]
            if row.unit ~= unit then
                View.ClearRow(row)
                if unit then updateEnemy(unit) end
            end
        end
        -- A promoted enemy may have died while waiting. Each retry removes
        -- an invalid candidate and gives its slot to the next waiting enemy.
    until not model.dirty
end

local function updateMarkersAndFooter(targetChanged)
    local visible = 0
    local targetsKnown = true
    for _, row in ipairs(View.rows) do
        if row.unit then
            visible = visible + 1
            if targetChanged or not row.targetChecked then View.UpdateTargetMarker(row) end
            if not row.targetChecked then targetsKnown = false end
        end
    end
    View.UpdateFooter(visible, Runtime.model.count - visible, targetsKnown)
end

-- Process earlier events before a plate is added or removed. A recycled
-- token must never receive work queued for its previous occupant.
local function drainQueuedPlates(retired)
    for i = 1, #Runtime.pendingPlates do
        local unit = Runtime.pendingPlates[i]
        Runtime.pendingPlates[i] = nil
        Runtime.queued[unit] = nil
        if unit ~= retired and Runtime.exposed[unit] then updateEnemy(unit) end
    end
end

local function changePlate(unit, added)
    drainQueuedPlates(unit)
    local entry = Runtime.model.entries[unit]
    if entry and entry.slot then View.ClearRow(View.rows[entry.slot]) end
    Model.Remove(Runtime.model, unit)
    Runtime.exposed[unit] = nil
    if added and admitPlate(unit) then updateEnemy(unit, "added") end
    syncRows()
    updateMarkersAndFooter()
end

local function isVisible(unit)
    local entry = Runtime.model.entries[unit]
    return entry and entry.slot ~= nil
end

local function queueUnitUpdate(event, unit)
    if not A.Access.Readable(unit) then return end
    if unit ~= "player" and unit ~= "target" then
        if not isNameplate(unit) or not Runtime.exposed[unit] then return end
        if not isVisible(unit) and not Runtime.queued[unit] then
            Runtime.pendingPlates[#Runtime.pendingPlates + 1] = unit
            Runtime.queued[unit] = true
        end
    end

    -- Power updates also refresh the mana tint. A later threat event in
    -- the same frame must not downgrade that work.
    if event == "UNIT_MAXPOWER" or event == "UNIT_DISPLAYPOWER" then
        Runtime.pending = "power"
    else
        Runtime.pending = Runtime.pending or "threat"
    end
end

local function refreshExposed(skipVisible)
    for unit, state in pairs(Runtime.exposed) do
        -- Check queued plates too, before draining their events. A late
        -- confirmation frees the slot for syncRows in this same refresh.
        if not skipVisible and state ~= true and state <= Runtime.lastRefresh then
            state = not isTotem(unit)
            Runtime.exposed[unit] = state or nil
            if not state then Model.Remove(Runtime.model, unit) end
        end
        if state and not Runtime.queued[unit] and not (skipVisible and isVisible(unit)) then
            updateEnemy(unit)
        end
    end
end

local function finishRefresh(recheckTarget)
    drainQueuedPlates()
    syncRows()
    updateMarkersAndFooter(recheckTarget)
end

function Runtime.Refresh()
    if not isLive() then return end
    Runtime.pending = nil
    Runtime.lastRefresh = Runtime.lastRefresh + Runtime.elapsed
    Runtime.elapsed = 0
    refreshExposed(false)
    finishRefresh(true)
end

local function refreshPending()
    local model = Runtime.model
    -- Empty slots need discovery, even for broad player and target events.
    if model.count < Model.MAX_ROWS then return Runtime.Refresh() end

    local reason = Runtime.pending
    Runtime.pending = nil
    for i = 1, Model.MAX_ROWS do
        updateEnemy(model.slots[i], reason)
    end
    -- A death can open a vacancy during this pass. Check for replacements
    -- without reading the surviving visible enemies again.
    if model.dirty then refreshExposed(true) end
    finishRefresh(false)
end

local function updateLive(_, elapsed)
    Runtime.elapsed = Runtime.elapsed + elapsed
    -- Partial updates never postpone recovery. A due poll absorbs pending work.
    if Runtime.elapsed >= RECOVERY_INTERVAL then
        Runtime.Refresh()
    elseif Runtime.pending then
        refreshPending()
    end
    if Runtime.stripsPending then
        Runtime.stripsPending = nil
        for _, row in ipairs(View.rows) do
            if row.stripPending then refreshStrip(row) end
        end
    end
end

local function updateDemo(_, elapsed)
    Runtime.demoTime = Runtime.demoTime + elapsed
    Runtime.elapsed = Runtime.elapsed + elapsed
    if Runtime.elapsed >= DEMO_INTERVAL then
        Runtime.elapsed = 0
        View.PaintDemo(Runtime.demoTime)
    end
end

function Runtime.ApplyEnabled()
    Runtime.Reset()
    View.Place()
    View.title:SetText(Runtime.demo and "DEMO - drag to move" or "Threat")
    if Runtime.demo and not Runtime.suspended then
        Runtime.demoTime = 0
        View.root:Show()
        View.PaintDemo(0)
        Runtime.frame:SetScript("OnUpdate", updateDemo)
        return
    end

    local enabled = isLive()
    View.root:SetShown(enabled)
    Runtime.frame:SetScript("OnUpdate", enabled and updateLive or nil)
    if enabled then
        View.PrepareDebuffs()
        Runtime.Discover()
        Runtime.Refresh()
    end
end

function Runtime.SetDemo(enabled)
    if InCombatLockdown() or Runtime.suspended then return end
    Runtime.demo = enabled == true
    Runtime.ApplyEnabled()
    A.Settings.Refresh()
end

function Runtime.SetEnabled(enabled)
    if A.specPending or InCombatLockdown() then return end
    A.db.threatEnabled = enabled == true
    Runtime.ApplyEnabled()
end

local function onEvent(_, event, unit)
    if event == "PLAYER_LEAVING_WORLD" then
        View.StopMoving(false)
        Runtime.demo = false
        Runtime.suspended = true
        Runtime.ApplyEnabled()
        A.Settings.Refresh()
        return
    elseif event == "PLAYER_ENTERING_WORLD" then
        Runtime.suspended = nil
        Runtime.ApplyEnabled()
        return
    elseif event == "PLAYER_REGEN_DISABLED" then
        View.StopMoving(false)
        if Runtime.demo then
            Runtime.demo = false
            Runtime.ApplyEnabled()
            A.Settings.Refresh()
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if A.db.threatEnabled == true then View.PrepareDebuffs() end
        View.Place()
        A.Settings.Refresh()
    elseif event == "UI_SCALE_CHANGED" or event == "DISPLAY_SIZE_CHANGED" then
        View.Place()
    end

    if not isLive() then return end
    if event == "NAME_PLATE_UNIT_ADDED" and isNameplate(unit) then
        changePlate(unit, true)
    elseif event == "NAME_PLATE_UNIT_REMOVED" and isNameplate(unit) then
        changePlate(unit, false)
    elseif event == "PLAYER_TARGET_CHANGED" then
        updateMarkersAndFooter(true)
    elseif event:match("^UNIT_") then
        queueUnitUpdate(event, unit)
    else
        Runtime.Refresh()
    end
end

function Runtime.Start()
    View.Create()
    for _,row in ipairs(View.rows) do row:SetScript("OnEvent", onStripEvent) end
    Runtime.frame = CreateFrame("Frame")
    for _, event in ipairs({
        "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_TARGET_CHANGED",
        "UNIT_THREAT_LIST_UPDATE", "UNIT_THREAT_SITUATION_UPDATE", "UNIT_FACTION",
        "UNIT_FLAGS", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER",
        "PLAYER_LEAVING_WORLD", "PLAYER_ENTERING_WORLD",
        "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED",
    }) do
        Runtime.frame:RegisterEvent(event)
    end
    Runtime.frame:SetScript("OnEvent", onEvent)
    Runtime.ApplyEnabled()
end
