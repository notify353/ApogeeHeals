local _, A = ...
local R = {}
A.Runtime = R
-- Queue only public, fixed unit tokens. A roster or lifecycle event always
-- upgrades the pending pass, regardless of which event arrived first.
local dirty, full, generation = nil, false, 0
local function schedule()
    if R.pending then return end
    R.pending = true
    local world = generation
    C_Timer.After(0, function()
        if world ~= generation then return end
        local units, all, roster = dirty, full, R.rosterPending
        dirty, full, R.pending, R.rosterPending = nil, false, false, nil
        if R.suspended then return end
        -- The Era renderer reconciles its public debuffs inside Cleansing.Refresh.
        if all or (units and (A.EraPartyAuras or not InCombatLockdown())) then
            A.View.Refresh(roster and "roster" or nil)
            A.Buffs.Refresh(); A.Cleansing.Refresh()
        elseif units then
            A.View.RefreshCombatUnits(units)
        else
            A.View.RefreshPartyThreat()
        end
    end)
end
function R.Request(unit)
    if R.suspended then return end
    if not unit then full = true
    elseif not full then
        dirty = dirty or {}
        dirty[unit] = true
    end
    schedule()
end
function R.RequestPartyThreat()
    if not R.suspended and not A.View.unlocked then schedule() end
end
function R.RangePolling()
    if not R.driver then return end
    R.driver:SetScript("OnUpdate", nil)
    R.rangeElapsed = 0
    if not R.suspended and not A.View.unlocked and (type(UnitDistanceSquared) == "function"
        or A.Bindings.rangeSpell or type(CheckInteractDistance) == "function") then
        -- Establish future updates before the first paint, which may fail independently.
        R.driver:SetScript("OnUpdate", function(_, elapsed)
            -- Optional presentation can fail before lifecycle teardown reaches
            -- this driver. Recheck lifecycle state before any live unit/range reads.
            if R.suspended or A.View.unlocked then return end
            R.rangeElapsed = R.rangeElapsed + elapsed
            if R.rangeElapsed < 0.2 then return end
            R.rangeElapsed = 0
            A.View.RefreshRange()
        end)
    end
    A.View.RefreshRange()
end
local targetValues = {
    UNIT_HEALTH=true, UNIT_MAXHEALTH=true, UNIT_POWER_UPDATE=true, UNIT_MAXPOWER=true,
    UNIT_DISPLAYPOWER=true, UNIT_HEAL_PREDICTION=true, UNIT_HEAL_ABSORB_AMOUNT_CHANGED=true,
    UNIT_ABSORB_AMOUNT_CHANGED=true,
}
function R.Start()
    local driver = CreateFrame("Frame")
    R.driver = driver
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "PARTY_LEADER_CHANGED",
        "ROLE_CHANGED_INFORM", "UNIT_THREAT_SITUATION_UPDATE", "UNIT_THREAT_LIST_UPDATE",
        "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER",
        "UNIT_DISPLAYPOWER", "UNIT_FLAGS", "UNIT_CONNECTION", "UNIT_NAME_UPDATE",
        "UNIT_LEVEL", "PLAYER_TARGET_CHANGED", "UNIT_FACTION",
        "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_DELAYED",
        "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_INTERRUPTED",
        "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_CHANNEL_STOP",
        "UNIT_AURA", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST",
        "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_LEAVING_WORLD",
        "UNIT_HEAL_PREDICTION", "UNIT_HEAL_ABSORB_AMOUNT_CHANGED", "UNIT_ABSORB_AMOUNT_CHANGED",
        "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "SPELLS_CHANGED", "SPELL_TEXT_UPDATE", "SPELL_DATA_LOAD_RESULT",
        "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED", "GET_ITEM_INFO_RECEIVED",
        "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED",
        "UPDATE_SHAPESHIFT_FORM", "UPDATE_SHAPESHIFT_FORMS", "PLAYER_ROLES_ASSIGNED" }) do driver:RegisterEvent(event) end
    local retryWorld
    driver:SetScript("OnEvent", function(_, event, unit, castGUID, spellID)
        local switched
        if event == "PLAYER_ENTERING_WORLD" then R.suspended, A.Buffs.suspended = nil, nil end
        if not R.suspended and (event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_ENABLED"
            or event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "PLAYER_TALENT_UPDATE" or event == "SPELLS_CHANGED") then
            local ready
            local expected = event == "ACTIVE_TALENT_GROUP_CHANGED" and A.Access.Readable(unit) and unit
            ready, switched = A.ReconcileSpec(expected)
            if not ready and not InCombatLockdown() and retryWorld ~= generation then
                local world = generation
                retryWorld = world
                C_Timer.After(0, function()
                    if world ~= generation then return end
                    retryWorld = nil
                    if A.specPending and not R.suspended and not InCombatLockdown() then A.ReconcileSpec() end
                end)
            end
            if event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "PLAYER_TALENT_UPDATE" then return end
        end
        if event == "UNIT_THREAT_SITUATION_UPDATE" or event == "UNIT_THREAT_LIST_UPDATE" then
            -- Enemy or opaque event identities never become recipients. Coalesce
            -- bursts without scheduling unrelated health, aura or buff work.
            R.RequestPartyThreat()
            return
        end
        if event:match("^UNIT_") then
            if not A.Access.Readable(unit) then return end
            if unit ~= "player" and unit ~= "party1" and unit ~= "party2"
                and unit ~= "party3" and unit ~= "party4" and unit ~= "target" then return end
            -- Native aura containers own the scan. Target values and casts
            -- still paint immediately below. Other units share one frame pass.
            if (event == "UNIT_AURA" or (unit ~= "target" and targetValues[event]))
                and InCombatLockdown() then R.Request(unit); return end
            if unit == "target" then
                if not R.suspended then
                    -- Paint values immediately without refreshing out-of-combat controls.
                    if (targetValues[event] or event:match("^UNIT_SPELLCAST_")) and InCombatLockdown() then
                        A.View.RefreshTargetValues()
                        return
                    end
                    A.View.RefreshTarget()
                    if event == "UNIT_AURA" or event == "UNIT_FACTION" or event == "UNIT_FLAGS"
                        or event == "UNIT_CONNECTION" then R.Request() end
                end
                return
            end
        end
        if event == "PLAYER_TARGET_CHANGED" then
            if R.suspended then return end
            -- Paint the new selection even with a roster refresh pending.
            A.View.RefreshTarget()
            A.Buffs.CloseRecipient()
            A.View.RefreshTargetAuras()
            A.Buffs.HideTooltip(A.Buffs.tooltipButton); A.Cleansing.HideTooltip()
            A.Buffs.Paint(A.View.target, {}); A.Buffs.PaintBlessings(A.View.target, {}, 0)
            A.Buffs.PaintCatalog(A.View.target, {}, 0, 0)
            -- Selection and native aura slots are already current. Combat
            -- has no reminder scans to run for the other five recipients.
            if InCombatLockdown() and not A.EraPartyAuras then R.RequestPartyThreat(); return end
        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            A.Buffs.OnCast(unit, spellID)
        elseif event == "GROUP_ROSTER_UPDATE" then
            if R.suspended then return end
            R.rosterPending = true
            A.Buffs.CloseRecipient()
            A.Buffs.HideTooltip(A.Buffs.tooltipButton)
        elseif event == "PLAYER_LEAVING_WORLD" then
            R.suspended, A.Buffs.suspended = true, true
            generation = generation + 1
            dirty, full, R.pending, R.rosterPending = nil, false, false, nil
            A.View.RefreshHotActivity()
            A.View.RefreshPartyActions()
            for _, row in ipairs(A.View.rows) do
                A.View.ClearPartyThreat(row)
                A.Drinking.Clear(row); row.leader:Hide(); row.roleIcon:Hide()
                A.IncomingHeals.Clear(row.incoming)
            end
            A.IncomingHeals.Clear(A.View.target.incoming)
            A.View.ClearTargetCast()
            A.Buffs.Stop()
            R.RangePolling()
            return
        elseif event == "PLAYER_REGEN_DISABLED" then
            A.View.RefreshPartyActions()
            A.Buffs.Stop()
            A.Cleansing.HideTooltip()
            A.BindingEditor.Close()
            A.View.Lock(); A.Settings.Refresh()
            -- Hide ancillary indicators immediately, before the queued refresh.
            for _, row in ipairs(A.View.rows) do
                A.Drinking.Clear(row)
                row.leader:Hide(); row.roleIcon:Hide()
            end
        elseif event == "PLAYER_REGEN_ENABLED" then
            A.Cleansing.pending = true
            -- Routine combat exits must not discard working actions due to an
            -- unrelated metadata outage. Actual deferred changes still reconcile.
            if A.Bindings.pending or A.Bindings.retryNeeded then A.Bindings.Apply() end
            if A.View.pendingPosition then
                A.View.pendingPosition = nil; A.View.SavePosition()
            end
            A.View.ApplyPosition(); A.Settings.Refresh()
        elseif event == "GET_ITEM_INFO_RECEIVED" then
            if A.Access.Readable(unit) then
                for _, slot in ipairs(A.Bindings.slots) do
                    local assigned = A.Bindings.Effective(slot.id)
                    if type(assigned) == "table" and assigned.kind == "item" and assigned.id == unit then
                        A.Bindings.Apply(); break
                    end
                end
            end
            return
        elseif event == "SPELL_DATA_LOAD_RESULT" then
            if A.Bindings.retryNeeded and A.Access.Readable(unit, castGUID)
                and type(unit) == "number" and castGUID == true then A.Bindings.Apply() end
            return
        elseif event == "SPELL_TEXT_UPDATE" then
            A.Buffs.actionRevision = (A.Buffs.actionRevision or 0) + 1
            A.Bindings.Apply()
        elseif event == "SPELLS_CHANGED" or event == "PLAYER_ENTERING_WORLD" then
            A.Buffs.actionRevision = (A.Buffs.actionRevision or 0) + 1
            A.Cleansing.pending = true
            A.BuffDefaults.pending = true
            A.Buffs.spellNames, A.Buffs.nameGroups = nil, nil
            if not switched then A.Bindings.Apply() end
            A.Drinking.Resolve()
            if event == "PLAYER_ENTERING_WORLD" then
                -- Combat defers binding changes, including Apply's usual range restart.
                if InCombatLockdown() then R.RangePolling() end
                -- Replace pre-zone values before showing auras. The queued refresh
                -- reconciles units that finish loading later in the frame.
                A.View.Refresh("arrival")
                A.View.RefreshHotActivity()
            end
        elseif event == "UI_SCALE_CHANGED" or event == "DISPLAY_SIZE_CHANGED" then
            A.View.ApplyPosition()
        end
        R.Request()
    end)
    R.RangePolling()
    R.Request()
end
