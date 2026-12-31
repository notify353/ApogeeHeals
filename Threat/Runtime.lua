local _, A = ...
local R, M, V = {}, A.ThreatModel, A.ThreatView
A.Threat = R
local function nameplate(unit)
    return A.Access.Readable(unit) and type(unit) == "string" and unit:match("^nameplate%d+$") ~= nil
end
function R.Reset()
    R.model, R.exposed = M.New(), {}; R.elapsed = 0; R.pending = nil
    R.pendingPlates, R.queued = {}, {}
    V.Clear()
end
function R.Discover()
    local plates = A.Access.Read(C_NamePlate and C_NamePlate.GetNamePlates)
    if type(plates) ~= "table" then return end
    for _, plate in pairs(plates) do
        -- Only bootstrap existing plates; never inspect their unit-frame state.
        local ok, unit = pcall(function()
            if not A.Access.Readable(plate) then return end
            if type(plate) ~= "table" and type(plate) ~= "userdata" then return end
            -- A non-forbidden frame may still enforce native access restrictions.
            -- Catching GetUnit's error happens too late to prevent a blocked call.
            local access = plate.CanBeAccessedInContext
            if not A.Access.Readable(access) then return end
            if type(access) == "function" then
                if A.Access.Read(access, plate) ~= true then return end
            else
                local forbidden = plate.IsForbidden
                if not A.Access.Readable(forbidden) or A.Access.Read(forbidden, plate) ~= false then return end
            end
            return plate:GetUnit()
        end)
        if ok and nameplate(unit) then R.exposed[unit] = true end
    end
end
-- Only a newly occupied slot needs a sample. Never retain opaque readings
-- between calls, even when a plate token is recycled within one frame.
local function settle(checkTarget, incoming, warning, ok, tanking, raw)
    repeat
        M.Fill(R.model)
        for i=1,8 do
            local unit, row = R.model.slots[i], V.rows[i]
            if not unit then
                V.ClearRow(row)
            elseif row.unit ~= unit then
                V.ClearRow(row)
                if unit == incoming then
                    V.Paint(row,unit,warning,ok,tanking,raw)
                else
                    local presence, state, success, held, percent = M.Sample(unit)
                    M.Observe(R.model,unit,presence,state)
                    if R.model.slots[i] then V.Paint(row,unit,state,success,held,percent) end
                end
            end
        end
        -- A waiting unit can die before its turn. Each retry removes a unit.
    until not R.model.dirty
    -- All rows belong to stable nameplate lifetimes. Selection only paints
    -- an outline; it never creates a target placeholder or promotes a row.
    local comparisonsOK = true
    local visible = 0
    for i = 1, 8 do
        local unit, row = R.model.slots[i], V.rows[i]
        if unit then
            visible = visible + 1
            if checkTarget or not row.matchOK then
                local matched, same = pcall(UnitIsUnit,unit,"target")
                if not matched then row.selection:SetAlpha(0) end
                row.matchOK = matched and V.BooleanAlpha(row.selection,same,1,0)
            end
            if not row.matchOK then comparisonsOK = false end
        end
    end
    local extra = R.model.count-visible
    local text = ""
    if not comparisonsOK then text = "Target match unknown"
    elseif visible == 0 then
        text = InCombatLockdown() and "No tracked enemies - show nameplates" or "Idle - no tracked enemies"
    elseif extra > 0 then text = "+" .. extra .. " more" end
    if V.footerText ~= text then
        V.footer:SetText(text)
        V.footerText = text
    end
end
local function sample(unit, threatOnly)
    local presence, warning, ok, tanking, raw = M.Sample(unit)
    -- An API failure does not establish safety or absence. Keep an unknown
    -- row for exposed hostile mobs when their participation is restricted.
    M.Observe(R.model, unit, presence, warning)
    local entry = R.model.entries[unit]
    if entry and entry.slot then V.Paint(V.rows[entry.slot],unit,warning,ok,tanking,raw,threatOnly) end
end
-- Use event order for newly engaged enemies. Flush before a plate changes
-- lifetime so a later add cannot jump ahead of an earlier threat event.
local function drainPlates(retired)
    for i=1,#R.pendingPlates do
        local unit = R.pendingPlates[i]
        R.pendingPlates[i], R.queued[unit] = nil, nil
        if unit ~= retired then sample(unit) end
    end
end
function R.Refresh()
    if R.demo or R.suspended or A.db.threatEnabled ~= true then return end
    R.pending = nil; R.elapsed = 0
    for unit in pairs(R.exposed) do
        if not R.queued[unit] then sample(unit) end
    end
    drainPlates()
    settle(true)
end
local function refreshPending()
    -- Vacancies need discovery, even for broad player/target events.
    for i=1,8 do
        if not R.model.slots[i] then R.Refresh(); return end
    end
    local threatOnly = R.pending == "threat"
    R.pending = nil
    for i=1,8 do sample(R.model.slots[i], threatOnly) end

    if R.model.dirty then
        -- A death can open a vacancy during the visible pass itself.
        for unit in pairs(R.exposed) do
            local entry = R.model.entries[unit]
            if not R.queued[unit] and not (entry and entry.slot) then sample(unit) end
        end
    end
    drainPlates()
    settle()
end
function R.ApplyEnabled()
    R.Reset(); V.Place()
    V.title:SetText(R.demo and "DEMO - drag to move" or "Threat")
    if R.demo and not R.suspended then
        R.demoTime = 0; V.root:Show(); V.PaintDemo(0)
        R.frame:SetScript("OnUpdate", function(_, elapsed)
            R.demoTime = R.demoTime + elapsed; R.elapsed = R.elapsed + elapsed
            if R.elapsed >= 0.05 then R.elapsed = 0; V.PaintDemo(R.demoTime) end
        end)
        return
    end
    local enabled = A.db.threatEnabled == true and not R.suspended
    V.root:SetShown(enabled)
    R.frame:SetScript("OnUpdate", enabled and function(_, elapsed)
        R.elapsed = R.elapsed + elapsed
        -- Partial paints never postpone recovery. A due poll absorbs pending work.
        if R.elapsed >= 0.1 then R.Refresh()
        elseif R.pending then refreshPending() end
    end or nil)
    if enabled then V.PrepareDebuffs(); R.Discover(); R.Refresh() end
end
function R.SetDemo(enabled)
    if InCombatLockdown() or R.suspended then return end
    R.demo = enabled == true; R.ApplyEnabled(); A.Settings.Refresh()
end
function R.SetEnabled(enabled)
    if A.specPending or InCombatLockdown() then return end
    A.db.threatEnabled = enabled == true; R.ApplyEnabled()
end
function R.Start()
    V.Create(); R.frame = CreateFrame("Frame")
    for _, event in ipairs({"NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "UNIT_THREAT_LIST_UPDATE",
        "UNIT_THREAT_SITUATION_UPDATE", "PLAYER_TARGET_CHANGED", "UNIT_FACTION",
        "UNIT_FLAGS", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER", "PLAYER_LEAVING_WORLD", "PLAYER_ENTERING_WORLD",
        "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED"}) do
        R.frame:RegisterEvent(event)
    end
    R.frame:SetScript("OnEvent", function(_, event, unit)
        if event == "PLAYER_LEAVING_WORLD" then
            V.StopMoving(false); R.demo = false; R.suspended = true; R.ApplyEnabled(); A.Settings.Refresh(); return
        elseif event == "PLAYER_ENTERING_WORLD" then
            R.suspended = nil; R.ApplyEnabled(); return
        elseif event == "PLAYER_REGEN_DISABLED" then
            V.StopMoving(false)
            if R.demo then R.demo = false; R.ApplyEnabled(); A.Settings.Refresh() end
        elseif event == "PLAYER_REGEN_ENABLED" then
            if A.db.threatEnabled == true then V.PrepareDebuffs() end
            V.Place(); A.Settings.Refresh()
        elseif event == "UI_SCALE_CHANGED" or event == "DISPLAY_SIZE_CHANGED" then V.Place() end
        if R.demo or R.suspended or A.db.threatEnabled ~= true then return end
        if event == "NAME_PLATE_UNIT_ADDED" and nameplate(unit) then
            -- Each added lifetime is new, even if the engine reuses the token.
            drainPlates(unit)
            local entry = R.model.entries[unit]
            if entry and entry.slot then V.ClearRow(V.rows[entry.slot]) end
            M.Remove(R.model, unit); R.exposed[unit] = true
            local presence, warning, ok, tanking, raw = M.Sample(unit)
            M.Observe(R.model,unit,presence,warning)
            settle(false,unit,warning,ok,tanking,raw)
            return
        elseif event == "NAME_PLATE_UNIT_REMOVED" and nameplate(unit) then
            drainPlates(unit)
            R.exposed[unit] = nil; M.Remove(R.model, unit)
            settle(); return
        elseif event == "PLAYER_TARGET_CHANGED" then
            settle(true); return
        elseif event:match("^UNIT_") then
            -- Coalesce combat bursts to the next frame. Native aura containers
            -- own their own events; unrelated units must not repaint this stack.
            if A.Access.Readable(unit) and (unit == "player" or unit == "target"
                or (nameplate(unit) and R.exposed[unit])) then
                local entry = R.model.entries[unit]
                if R.exposed[unit] and not (entry and entry.slot) and not R.queued[unit] then
                    R.pendingPlates[#R.pendingPlates+1] = unit
                    R.queued[unit] = true
                end
                if event == "UNIT_MAXPOWER" or event == "UNIT_DISPLAYPOWER" then
                    R.pending = "power"
                else
                    R.pending = R.pending or "threat"
                end
            end
            return
        end
        R.Refresh()
    end)
    R.ApplyEnabled()
end
