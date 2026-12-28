local addonName, A = ...
-- Shared preference protocol v2; keep identical in Heals and Keybinds.
-- Only this preference is mirrored. Assignment tables are never read or written.
local function JoinDefaultSpells(registry, getDB, refresh, container)
    local function choice(value)
        if type(value) ~= "table" or type(value.enabled) ~= "boolean"
            or type(value.time) ~= "number" or value.time < 0 or value.time ~= value.time
            or value.time == math.huge or type(value.serial) ~= "number"
            or value.serial < 0 or value.serial ~= value.serial or value.serial == math.huge then
            return {enabled=false, time=0, serial=0}
        end
        return {enabled=value.enabled, time=value.time, serial=value.serial}
    end
    local function newer(a, b)
        return a.time > b.time or (a.time == b.time and (a.serial > b.serial
            or (a.serial == b.serial and not a.enabled and b.enabled)))
    end
    local policy = registry.defaultSpells
    if not policy then
        policy = {values={}, consumers={}}
        registry.defaultSpells = policy
        function policy:Apply()
            -- The two addons can receive the switch in either order. Reconcile
            -- only consumers of the same confirmed spec, including late joins.
            for _, consumer in pairs(self.consumers) do
                local db, group = consumer.getDB()
                if db then
                    local saved = choice(db.defaultSpells)
                    if not self.values[group] or newer(saved, self.values[group]) then self.values[group] = saved end
                end
            end
            for _, consumer in pairs(self.consumers) do
                local db, group = consumer.getDB()
                if db then
                    local old = choice(db.defaultSpells)
                    db.defaultSpells = choice(self.values[group])
                    if old.enabled ~= db.defaultSpells.enabled then consumer.refresh() end
                end
            end
            if self.check then
                local db, group = self.owner()
                local editable = db ~= nil and not InCombatLockdown()
                if db then self.check:SetChecked(self.values[group].enabled) end
                self.check:SetEnabled(editable)
                local color = editable and 1 or 0.5
                self.check.label:SetTextColor(color, color, color)
            end
        end
        function policy:Set(enabled)
            local db, group = self.owner()
            if not db or InCombatLockdown() then self:Apply(); return false end
            local now, value = GetServerTime(), choice(self.values[group])
            self.values[group] = {enabled=enabled == true, time=math.max(now,value.time),
                serial=now > value.time and 0 or value.serial + 1}
            self:Apply()
            return true
        end
    end
    policy.consumers[addonName] = {getDB=getDB, refresh=refresh}
    if container or not policy.owner then policy.owner = getDB end
    local overview = container -- Only Keybinds supplies the feature settings container.
    if overview and not policy.check then
        local check = CreateFrame("CheckButton", nil, overview, "UICheckButtonTemplate")
        policy.check = check
        check:SetPoint("TOPLEFT", 12, -84); check:SetSize(24, 24)
        check.label = overview:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        check.label:SetPoint("LEFT", check, "RIGHT", 4, 0)
        check.label:SetText("Enable default spells")
        check:SetScript("OnClick", function(self) policy:Set(self:GetChecked()) end)
        check:SetScript("OnShow", function() policy:Apply() end)
        check:RegisterEvent("PLAYER_REGEN_DISABLED"); check:RegisterEvent("PLAYER_REGEN_ENABLED")
        check:SetScript("OnEvent", function() policy:Apply() end)
    end
    policy:Apply()
    return policy.check
end
-- End shared preference protocol.

-- Each independent addon joins one family-local native settings parent.
local function RegisterApogeeCategory(panel, label, standaloneTitle)
    local ui = ApogeeUI
    if type(ui) ~= "table" or type(ui.EnsureSettingsParent) ~= "function" or type(ui.RegisterSettings) ~= "function" then return nil end
    local registry = ui.EnsureSettingsParent()
    if not registry then return nil end
    JoinDefaultSpells(registry, function()
        if not A.specPending then return A.db, A.spec or 1 end
    end, function() A.Bindings.Apply() end)
    A.Settings.policy = registry.defaultSpells
    return ui.RegisterSettings("heals", panel, label)
end

local S = {}
A.Settings = S
function S.ResetPositions()
    if A.specPending or InCombatLockdown() then return end
    A.View.Lock(); A.View.pendingPosition = nil
    A.View.ResetPosition(); A.BindingEditor.ResetPosition()
    if A.ThreatView.root then A.ThreatView.ResetPosition() end
    S.Refresh()
end
function S.Refresh()
    if A.startupState == "failed" or A.specPending then
        for _, control in pairs({S.defaults,S.buffs,S.threat,S.threatDiagnostics,S.threatDemo}) do
            pcall(control.SetEnabled,control,false)
        end
        return
    end
    A.Minimap.Refresh()
    if not S.defaults then return end
    S.defaults:SetEnabled(not InCombatLockdown())
    S.buffs:SetEnabled(not InCombatLockdown())
    if S.threat then
        S.threat:SetEnabled(not InCombatLockdown())
        local color = InCombatLockdown() and 0.5 or 1
        S.threat.label:SetTextColor(color, color, color)
        S.threat:SetChecked(A.db.threatEnabled == true)
    end
    S.cleanseStatus:SetText(A.Cleansing.status or "Purify configuration is pending.")
    if S.threatDiagnostics then
        S.threatDiagnostics:SetEnabled(not InCombatLockdown())
        local color = InCombatLockdown() and 0.5 or 1
        S.threatDiagnostics.label:SetTextColor(color, color, color)
        S.threatDiagnostics:SetChecked(A.ThreatDiagnostics.enabled)
    end
    if S.threatDemo then
        S.threatDemo:SetEnabled(not InCombatLockdown())
        local color = InCombatLockdown() and 0.5 or 1
        S.threatDemo.label:SetTextColor(color, color, color)
        S.threatDemo:SetChecked(A.Threat.demo == true)
    end
end
function S.Create()
    if not Settings or not Settings.RegisterCanvasLayoutCategory then return end
    local panel = CreateFrame("Frame")
    local background = panel:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(panel)
    background:SetColorTexture(0.035, 0.035, 0.045, 0.96)
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16); title:SetText("Apogee Heals")
    S.buffs = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    S.buffs:SetPoint("TOPLEFT", 16, -48); S.buffs:SetSize(180, 24)
    S.buffs:SetText("Smart buffs")
    S.buffs:SetScript("OnClick", function() A.Buffs.OpenPicker() end)
    S.cleanseStatus = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    S.cleanseStatus:SetTextColor(0.8, 0.8, 0.8)
    S.cleanseStatus:SetPoint("TOPLEFT", 16, -88)
    S.threat = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    S.threat:SetPoint("TOPLEFT", 12, -114); S.threat:SetSize(24, 24)
    local threatLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    S.threat.label = threatLabel
    threatLabel:SetPoint("LEFT", S.threat, "RIGHT", 4, 0); threatLabel:SetText("Tank threat stack")
    S.threat:SetScript("OnClick", function(button) A.Threat.SetEnabled(button:GetChecked()); S.Refresh() end)
    S.threatDiagnostics = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    S.threatDiagnostics:SetPoint("TOPLEFT", 12, -146); S.threatDiagnostics:SetSize(24, 24)
    local diagnosticLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    S.threatDiagnostics.label = diagnosticLabel
    diagnosticLabel:SetPoint("LEFT", S.threatDiagnostics, "RIGHT", 4, 0)
    diagnosticLabel:SetText("Threat checks (freeze after combat; until reload)")
    S.threatDiagnostics:SetScript("OnClick", function(button)
        A.ThreatDiagnostics.SetEnabled(button:GetChecked()); S.Refresh()
    end)
    S.threatDemo = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    S.threatDemo:SetPoint("TOPLEFT", 12, -178); S.threatDemo:SetSize(24, 24)
    local demoLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    S.threatDemo.label = demoLabel
    demoLabel:SetPoint("LEFT", S.threatDemo, "RIGHT", 4, 0)
    demoLabel:SetText("Threat demo (solo preview; ends in combat)")
    S.threatDemo:SetScript("OnClick", function(button) A.Threat.SetDemo(button:GetChecked()) end)
    StaticPopupDialogs.APOGEE_HEALS_RESET_CHARACTER = {
        text = "Restore Apogee Heals defaults for both specs on this character?\n\nClears healing assignments, Smart buffs preferences and positions and restores defaults. This cannot be undone.\n\nOther characters, other addons and WoW keybindings are unchanged.",
        button1 = "Defaults", button2 = CANCEL or "Cancel",
        timeout = 0, whileDead = true, hideOnEscape = true,
        OnAccept = function() A.ResetCharacter() end,
    }
    S.defaults = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    S.defaults:SetPoint("TOPRIGHT", -16, -12); S.defaults:SetSize(100, 24)
    S.defaults:SetText("Defaults")
    local function confirmReset()
        if not A.specPending and not InCombatLockdown() then StaticPopup_Show("APOGEE_HEALS_RESET_CHARACTER") end
    end
    S.defaults:SetScript("OnClick", confirmReset)
    panel.OnDefault = confirmReset
    panel:SetScript("OnShow", S.Refresh)
    S.category = RegisterApogeeCategory(panel, "Heals", "Apogee Heals")
    if not S.category then return end
    Settings.RegisterAddOnCategory(S.category); S.Refresh()
end
