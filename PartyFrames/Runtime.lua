local _, A = ...
local R = {}
A.Runtime = R
function R.Request()
    if R.suspended or R.pending then return end
    R.pending = true
    C_Timer.After(0, function()
        R.pending = false
        if R.suspended then return end
        local roster = R.rosterPending
        R.rosterPending = nil
        -- A roster pass already includes target-of-target. Rebuild each aura lane once.
        A.View.Refresh(not roster)
        if roster then A.View.RefreshHotRecipients() end
        A.Buffs.Refresh(); A.Cleansing.Refresh()
    end)
end
function R.RequestPartyThreat()
    -- A queued full refresh already reads the five threat recipients.
    if R.suspended or A.View.unlocked or R.pending or R.partyThreatPending then return end
    R.partyThreatPending = true
    C_Timer.After(0, function()
        R.partyThreatPending = false
        -- Read fresh fixed recipients at dispatch, never cache threat values or
        -- event units. The view also checks world/preview state before reading.
        if not R.pending then A.View.RefreshPartyThreat() end
    end)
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
        "UNIT_LEVEL", "PLAYER_TARGET_CHANGED", "UNIT_FACTION", "UNIT_TARGET",
        "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_DELAYED",
        "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_INTERRUPTED",
        "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_CHANNEL_STOP",
        "UNIT_AURA", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST",
        "UNIT_SPELLCAST_SUCCEEDED", "PLAYER_LEAVING_WORLD",
        "UNIT_HEAL_PREDICTION", "UNIT_HEAL_ABSORB_AMOUNT_CHANGED", "UNIT_ABSORB_AMOUNT_CHANGED",
        "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "SPELLS_CHANGED", "SPELL_TEXT_UPDATE", "SPELL_DATA_LOAD_RESULT",
        "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED", "GET_ITEM_INFO_RECEIVED",
        "UPDATE_SHAPESHIFT_FORM", "UPDATE_SHAPESHIFT_FORMS", "PLAYER_ROLES_ASSIGNED" }) do driver:RegisterEvent(event) end
    driver:SetScript("OnEvent", function(_, event, unit, castGUID, spellID)
        if event == "UNIT_THREAT_SITUATION_UPDATE" or event == "UNIT_THREAT_LIST_UPDATE" then
            -- Enemy or opaque event identities never become recipients. Coalesce
            -- bursts without scheduling unrelated health, aura or buff work.
            R.RequestPartyThreat()
            return
        end
        if event:match("^UNIT_") then
            if not A.Access.Readable(unit) then return end
            if unit ~= "player" and unit ~= "party1" and unit ~= "party2"
                and unit ~= "party3" and unit ~= "party4" and unit ~= "target"
                and unit ~= "targettarget" then return end
            -- Native aura containers handle the event. The queued pass updates
            -- the current recipients once, even if both target aliases fired.
            if event == "UNIT_AURA" and InCombatLockdown() then R.Request(); return end
            if unit == "targettarget" then
                A.View.RefreshTargetTarget(event == "UNIT_TARGET")
                if event == "UNIT_AURA" then R.Request() end
                return
            end
            if unit == "target" then
                if not R.suspended then
                    -- Value changes need an immediate target paint, but do not
                    -- change the target-of-target alias or out-of-combat controls.
                    if (targetValues[event] or event:match("^UNIT_SPELLCAST_")) and InCombatLockdown() then
                        A.View.RefreshTargetValues()
                        return
                    end
                    A.View.RefreshTarget(event == "UNIT_TARGET")
                    if event == "UNIT_AURA" or event == "UNIT_FACTION" or event == "UNIT_FLAGS"
                        or event == "UNIT_CONNECTION" then R.Request() end
                end
                return
            end
        end
        if event == "PLAYER_TARGET_CHANGED" then
            if R.suspended then return end
            -- Paint both identities and values now, even with a roster refresh pending.
            -- The queued pass reconciles target-of-target auras.
            A.View.RefreshTarget(false)
            A.Buffs.CloseRecipient()
            A.View.RefreshTargetAuras()
            A.Buffs.HideTooltip(A.Buffs.tooltipButton); A.Cleansing.HideTooltip()
            A.Buffs.Paint(A.View.target, {}); A.Buffs.PaintBlessings(A.View.target, {}, 0)
            A.Buffs.PaintCatalog(A.View.target, {}, 0, 0)
        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            A.Buffs.OnCast(unit, spellID)
        elseif event == "GROUP_ROSTER_UPDATE" then
            if R.suspended then return end
            R.rosterPending = true
            A.Buffs.CloseRecipient()
            A.Buffs.HideTooltip(A.Buffs.tooltipButton)
        elseif event == "PLAYER_LEAVING_WORLD" then
            R.suspended, A.Buffs.suspended = true, true
            R.rosterPending = nil
            A.View.RefreshHotActivity()
            A.View.RefreshPartyActions()
            for _, row in ipairs(A.View.rows) do
                A.View.ClearPartyThreat(row)
                A.Drinking.Clear(row); row.leader:Hide(); row.roleIcon:Hide()
                A.IncomingHeals.Clear(row.incoming)
            end
            A.IncomingHeals.Clear(A.View.target.incoming)
            A.IncomingHeals.Clear(A.View.targetTarget.incoming)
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
            if event == "PLAYER_ENTERING_WORLD" then
                R.suspended, A.Buffs.suspended = nil, nil
            end
            A.Bindings.Apply()
            A.Drinking.Resolve()
            if event == "PLAYER_ENTERING_WORLD" then
                -- Combat defers binding changes, including Apply's usual range restart.
                if InCombatLockdown() then R.RangePolling() end
                -- Replace pre-zone values before showing auras. The queued refresh
                -- reconciles units that finish loading later in the frame.
                A.View.Refresh(false)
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
