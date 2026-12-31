local name, A = ...
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
A.startupState = "pending"
local function stopFrame(frame)
    if not frame then return end
    pcall(frame.UnregisterAllEvents, frame)
    pcall(frame.SetScript, frame, "OnUpdate", nil)
    if not InCombatLockdown() then
        if type(UnregisterStateDriver) == "function" then pcall(UnregisterStateDriver,frame,"visibility") end
        pcall(frame.Hide, frame)
    end
end
local function fail(reason)
    A.started, A.startupState = false, "failed"
    A.Runtime.suspended, A.Buffs.suspended = true, true
    pcall(A.View.RefreshHotActivity)
    A.Runtime.pending, A.Bindings.pending, A.Cleansing.pending = nil, nil, nil
    loader:UnregisterAllEvents()
    pcall(A.Minimap.Unregister)
    local registry = ApogeeSettingsRegistry
    if registry and registry.defaultSpells and registry.defaultSpells.consumers then
        registry.defaultSpells.consumers[name] = nil
    end
    -- Each owned driver/root is independent: a broken cleanup cannot skip others.
    for _, frame in pairs({A.Runtime.driver,A.Threat.frame,A.ThreatDiagnostics.frame,
        A.View.root,A.View.handle,A.Preview.root,A.BindingEditor.frame,
        A.ThreatView.root,A.ThreatDiagnostics.root,A.Buffs.timerDriver,
        A.EraPartyAuras and A.EraPartyAuras.driver}) do stopFrame(frame) end
    for _, row in pairs(A.View.rows or {}) do stopFrame(row) end
    for _, row in pairs(A.ThreatView.rows or {}) do stopFrame(row) end
    stopFrame(A.View.target)
    pcall(A.Buffs.Stop)
    pcall(A.Settings.Refresh)
    print("Apogee Heals: initialization failed; reload to recover. " .. tostring(reason))
end
local function finishEditing()
    A.BindingEditor.Close()
    A.BindingEditor.customPosition, A.BindingEditor.suppressClick = nil, nil
    A.View.Lock()
    A.View.pendingPosition = nil
    A.Buffs.Stop()
end

function A.ReconcileSpec(event, value)
    local group, dual = A.ConfirmSpec(event, value, A.ReconcileSpec)
    if not group or (InCombatLockdown() and (group ~= A.spec or A.specPending)) then
        if A.specPending then return false end
        A.specPending = true
        if not InCombatLockdown() then finishEditing() end
        if A.Settings.policy then A.Settings.policy:Apply() end
        A.Settings.Refresh()
        return false
    end
    local pending = A.specPending
    if group == A.spec and not pending then
        if dual and not A.specs then A.Storage.Select(group, true) end
        return true
    end
    -- Closing an in-progress drag must not save a half-moved window.
    A.specPending = true
    finishEditing()
    A.Storage.Select(group, dual)
    A.specPending = nil
    if A.Settings.policy then A.Settings.policy:Apply() end
    A.View.ApplyPosition()
    A.BindingEditor.Place()
    A.BuffDefaults.pending, A.Cleansing.pending = true, true
    A.Buffs.actionRevision = (A.Buffs.actionRevision or 0) + 1
    A.Buffs.spellNames, A.Buffs.nameGroups = nil, nil
    A.Threat.demo = false
    A.Threat.ApplyEnabled()
    A.Bindings.Apply()
    A.Buffs.Refresh()
    A.Cleansing.Refresh()
    A.Settings.Refresh()
    return true, true
end

function A.ResetCharacter()
    if not A.started or not A.db or A.specPending or InCombatLockdown() then return false end
    finishEditing()
    A.Storage.Reset()
    A.BuffDefaults.pending = true
    A.Settings.ResetPositions()
    A.Threat.demo = false; A.Threat.ApplyEnabled()
    A.ThreatDiagnostics.SetEnabled(false)
    A.Bindings.Apply(); A.Buffs.Refresh(); A.Settings.Refresh()
    return true
end
local function start(event, value)
    if A.startupState ~= "pending" then return end
    if InCombatLockdown() then
        loader:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    local group, dual = A.ConfirmSpec(event, value, start)
    if not group then
        -- Login can precede the talent data. Never guess a saved slot.
        loader:RegisterEvent("PLAYER_ENTERING_WORLD")
        loader:RegisterEvent("PLAYER_LEAVING_WORLD")
        loader:RegisterEvent("PLAYER_REGEN_ENABLED")
        loader:RegisterEvent("PLAYER_TALENT_UPDATE")
        loader:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
        loader:RegisterEvent("SPELLS_CHANGED")
        return
    end
    local ready, reason = A.Storage.Initialize(group, dual)
    if not ready then loader:UnregisterAllEvents(); print("Apogee Heals: " .. reason); return end
    A.startupState = "initializing"
    local ok, err = pcall(function()
        A.View.Create(); A.Bindings.Apply(); A.Drinking.Resolve(); A.Settings.Create(); A.Runtime.Start()
        A.Threat.Start(); A.ThreatDiagnostics.Start()
    end)
    if not ok then fail(err); return end
    A.started, A.startupState = true, "active"
    -- Presentation failures must not tear down healthy healing behavior.
    pcall(A.Minimap.Create)
    loader:UnregisterAllEvents()
end
loader:SetScript("OnEvent", function(_, event, loaded)
    if event == "PLAYER_LEAVING_WORLD" then
        A.CancelSpecRetry()
        loader:UnregisterAllEvents()
        loader:RegisterEvent("PLAYER_ENTERING_WORLD")
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        start(event)
        return
    end
    if event == "ADDON_LOADED" then
        if loaded ~= name then return end
        loader:UnregisterEvent("ADDON_LOADED")
        -- Before login Blizzard queues a world-entry callback for each aura button.
        -- An addon loaded later in the session has already missed PLAYER_LOGIN.
        if not (type(IsLoggedIn) == "function" and IsLoggedIn()) then
            loader:RegisterEvent("PLAYER_LOGIN")
            return
        end
    elseif event == "PLAYER_LOGIN" then
        loader:UnregisterEvent("PLAYER_LOGIN")
    end
    local ok, reason = A.CheckClient()
    if not ok then print("Apogee Heals: " .. reason); return end
    start(event, loaded)
end)
