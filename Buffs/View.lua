local _, A = ...
local B = A.Buffs
local function configureAction(button, id, unit, resurrection)
    if InCombatLockdown() then return end
    local revision = B.actionRevision or 0
    local suspended = button.rebirth and (B.suspended or A.View.unlocked) or false
    if button.configured and button.configuredSpell == id
        and button.configuredRevision == revision
        and button.configuredResurrection == resurrection
        and button.configuredSuspended == suspended then return end
    local text
    if id and unit ~= "player" then
        local info = B.Info(id)
        local rank = A.Access.Read(C_Spell and C_Spell.GetSpellSubtext, id)
        -- Same explicit recipient/rank program as the accepted healing fix.
        -- Missing text fails closed and retries on the next out-of-combat refresh.
        if info and type(rank) == "string" and not info.name:find("[\r\n;%[%]]")
            and not rank:find("[\r\n;%[%]]") then
            local name = info.name .. (rank ~= "" and "(" .. rank .. ")" or "")
            text = "/cast [@" .. unit .. ",exists,help" .. (resurrection and ",dead" or "")
                .. "] " .. name .. "\n/stopspelltarget"
        end
    end
    local active = id and (unit == "player" or text ~= nil)
    button:SetAttribute("type1", active and (unit == "player" and "spell" or "macro") or "")
    button:SetAttribute("spell1", id)
    button:SetAttribute("macrotext1", text)
    local visibility = "[combat] hide; show"
    if button.rebirth then
        local condition = suspended and "[combat,@" or "[@"
        visibility = "[@player,dead] hide; " .. condition .. unit .. ",exists,help,dead] show; hide"
    elseif resurrection then
        visibility = "[combat][@player,dead] hide; [@" .. unit .. ",exists,help,dead] show; hide"
    elseif button.deadRecipientSlot then
        visibility = "[combat] hide; [@target,help,nodead] show; hide"
    end
    RegisterStateDriver(button, "visibility", active and visibility or "hide")
    button.configured, button.configuredSpell, button.configuredRevision = not id or active, id, revision
    button.configuredResurrection = resurrection
    button.configuredSuspended = suspended
end
local function createTimer(button)
    button.buffTimer = A.Style.CleanText(button, 10)
    local font = button.buffTimer:GetFont()
    button.buffTimer:SetFont(font, 10, "OUTLINE")
    button.buffTimer:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.buffTimer:SetSize(A.Style.sideIconSize - 3, 12)
    button.buffTimer:SetJustifyH("CENTER")
    button.buffTimer:SetTextColor(1, 1, 1, 1)
    button.buffTimer:SetShadowColor(0, 0, 0, 1); button.buffTimer:SetShadowOffset(0.5, -0.5)
end
local function paintTimer(button, entry)
    local remaining = entry and entry.remaining
    local text = ""
    -- Only public timing from the out-of-combat scan is formatted here. Manual
    -- expansion can include long-lived buffs; those keep their timer blank.
    if A.Access.Readable(remaining) and type(remaining) == "number"
        and remaining > 0 and remaining < B.reminderWindow then
        text = string.format("%.0f", math.ceil(remaining))
    end
    button.buffTimer:SetText(text)
end
function B.HideTooltip(button)
    if not button or B.tooltipButton ~= button then return end
    if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
    B.tooltipButton = nil
end
function B.Create(row)
    if not B.timerDriver then
        B.timerDriver = CreateFrame("Frame")
        local elapsed = 0
        B.timerDriver:SetScript("OnUpdate", function(_, delta)
            elapsed = elapsed + delta
            if elapsed < 1 then return end
            elapsed = 0
            if InCombatLockdown() or B.suspended or A.View.unlocked then B.RefreshRebirthRange()
            else B.Refresh() end
        end)
    end
    -- Parent to the whole row: the health-only name layer excludes the power
    -- section from child hit testing even when the strip artwork extends there.
    local strip = CreateFrame("Button", nil, row)
    row.buffStrip = strip
    strip:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    strip:SetSize(A.Style.classStripHitWidth, A.Style.clusterHeight)
    strip:SetFrameLevel(row.nameLayer:GetFrameLevel() + 2)
    strip:EnableMouse(true)
    strip:SetPropagateMouseClicks(false)
    strip:RegisterForClicks("AnyDown", "AnyUp")
    strip:SetHighlightTexture("Interface/Buttons/ButtonHilight-Square")
    strip:SetScript("OnClick", function(_, button, down)
        if button == "LeftButton" and not down then B.ToggleRecipient(row) end
    end)
    local size, gap = A.Style.sideIconSize, A.Style.sideIconGap
    row.buffReminders, row.buffButtons = {}, {}
    for index = 1, (row.unit == "player" and 4 or 5) do
        -- The first slot hosts regular resurrection; the independent fifth
        -- button is Rebirth. Both bypass the target's living-only support gate.
        local rebirth = index == 5
        local parent = (index == 1 or rebirth) and row or (row.supportFrame or row)
        local button = CreateFrame("Button", nil, parent, "SecureActionButtonTemplate")
        button.rebirth = rebirth
        button.deadRecipientSlot = index == 1 and row.unit == "target"
        if rebirth then row.rebirthButton = button else row.buffButtons[index] = button end
        button:SetSize(size, size)
        button:SetPoint("TOPRIGHT", row.health, "TOPLEFT", -gap - (row.leftIndicatorInset or 0) - ((row.leftSupportSlots or 0) + (rebirth and 1 or index - 1)) * (size + gap), A.Style.sideIconY)
        if rebirth then button:SetFrameLevel(row.buffButtons[2]:GetFrameLevel() + 1) end
        button:SetAttribute("unit", row.unit); button:SetAttribute("useOnKeyDown", false)
        button:RegisterForClicks("LeftButtonUp")
        for _, prefix in ipairs({"shift-", "ctrl-", "ctrl-shift-", "alt-", "alt-shift-", "alt-ctrl-", "alt-ctrl-shift-"}) do
            button:SetAttribute(prefix .. "type1", "")
        end
        button:SetHighlightTexture("Interface/Buttons/ButtonHilight-Square")
        button:SetScript("OnEnter", function()
            if (InCombatLockdown() and not button.rebirth) or not button.reminderSpell then return end
            GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
            B.tooltipButton = button
            -- Native tooltip includes the actual configured rank and client spell text.
            if GameTooltip:SetSpellByID(button.reminderSpell, false, true) then GameTooltip:Show()
            else B.HideTooltip(button) end
        end)
        button:SetScript("OnLeave", function() B.HideTooltip(button) end)
        button:SetScript("OnHide", function() B.HideTooltip(button) end)
        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -1); icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93); icon:Hide()
        if rebirth then button.icon = icon else row.buffReminders[index] = icon end
        createTimer(button)
        if rebirth then configureAction(button, nil, row.unit, true) end
    end
    row.buffOverflow = A.Style.Text(row.supportFrame or row, 8)
    row.buffOverflow:SetPoint("RIGHT", row, "LEFT", -gap - (row.leftIndicatorInset or 0) - (4 + (row.leftSupportSlots or 0)) * (size + gap), 0); row.buffOverflow:Hide()
end
function B.RefreshRebirth()
    if InCombatLockdown() then return end
    local spell = A.startupState ~= "failed" and B.RebirthSpell() or nil
    for _, row in ipairs(A.View.supportRows or A.View.rows or {}) do
        local button = row.rebirthButton
        if button then
            local id = spell and spell.id or nil
            if button.reminderSpell ~= id then B.HideTooltip(button) end
            button.reminderSpell = id
            button.icon:SetTexture(spell and spell.icon)
            button.icon:SetShown(id ~= nil)
            configureAction(button, id, row.unit, true)
        end
    end
end
function B.RefreshRebirthRange(refreshRange)
    local enabled = not B.suspended and not A.View.unlocked and A.startupState ~= "failed"
    for _, row in ipairs(A.View.supportRows or A.View.rows or {}) do
        local button = row.rebirthButton
        if button then
            -- Combat updates touch artwork only. Unknown/secret range is neutral.
            if refreshRange ~= false then
                local outside = enabled and button.reminderSpell
                    and A.Bindings.SpellRange(button.reminderSpell, row.unit) == false or false
                button.icon:SetDesaturated(outside)
                local brightness = outside and 0.45 or 1
                button.icon:SetVertexColor(brightness, brightness, brightness, 1)
            end
            button.icon:SetAlpha(enabled and 1 or 0)
            if not enabled then B.HideTooltip(button) end
        end
    end
end
function B.Paint(row, missing)
    for index, icon in ipairs(row.buffReminders) do
        local entry = missing[index]
        local button = row.buffButtons[index]
        local id = entry and entry.id or nil
        if button.reminderSpell ~= id then B.HideTooltip(button) end
        button.reminderSpell = id -- Public display identity only; never a protected combat attribute.
        icon:SetTexture(entry and entry.icon); icon:SetShown(entry ~= nil)
        -- Range is artwork only: never hide/disable a released recipient's rez.
        local outside = entry and entry.resurrection and not InCombatLockdown()
            and A.Bindings.SpellRange(id, row.unit) == false or false
        icon:SetDesaturated(outside)
        local brightness = outside and 0.45 or 1
        icon:SetVertexColor(brightness, brightness, brightness, 1)
        paintTimer(button, entry)
        if not InCombatLockdown() then
            -- Cache only our public configured spell identity, never aura data.
            -- Combat painting leaves this untouched so deferred changes still apply.
            configureAction(button, id, row.unit, entry and entry.resurrection)
        end
    end
    row.buffOverflow:SetText(#missing > 4 and "+" .. (#missing - 4) or "")
    row.buffOverflow:SetShown(#missing > 4)

end
local function paintChoices(row, key, choices, offset, recommendedID, recommendation)
    row[key] = row[key] or {}
    local buttons = row[key]
    local size, gap = A.Style.sideIconSize, A.Style.sideIconGap
    for index = 1, math.max(#choices, #buttons) do
        local entry, button = choices[index], buttons[index]
        if not button and not InCombatLockdown() then
            button = CreateFrame("Button", nil, row.supportFrame or row, "SecureActionButtonTemplate")
            buttons[index] = button
            button:SetSize(size, size)
            button:SetAttribute("unit", row.unit); button:SetAttribute("useOnKeyDown", false)
            button:RegisterForClicks("LeftButtonUp")
            for _, prefix in ipairs({"shift-", "ctrl-", "ctrl-shift-", "alt-", "alt-shift-", "alt-ctrl-", "alt-ctrl-shift-"}) do
                button:SetAttribute(prefix .. "type1", "")
            end
            button:SetHighlightTexture("Interface/Buttons/ButtonHilight-Square")
            button:SetScript("OnEnter", function(self)
                if InCombatLockdown() or not self.reminderSpell then return end
                GameTooltip:SetOwner(self, "ANCHOR_LEFT"); B.tooltipButton = self
                if GameTooltip:SetSpellByID(self.reminderSpell, false, true) then
                    if self.recommendation then GameTooltip:AddLine(self.recommendation, 1, 0.8, 0.2, true) end
                    GameTooltip:Show()
                else B.HideTooltip(self) end
            end)
            button:SetScript("OnLeave", function(self) B.HideTooltip(self) end)
            button:SetScript("OnHide", function(self) B.HideTooltip(self) end)
            if key == "blessingButtons" or key == "upkeepButtons" or key == "auraButtons" then
                button.suggestion = button:CreateTexture(nil, "BACKGROUND")
                button.suggestion:SetAllPoints(button)
                button.suggestion:SetColorTexture(1, 0.75, 0.1, 1)
                button.suggestion:Hide()
            end
            button.icon = button:CreateTexture(nil, "ARTWORK")
            button.icon:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -1); button.icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1); button.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            createTimer(button)
        end
        if button then
            local id = entry and entry.id
            local reason = id and id == recommendedID and recommendation or nil
            if button.reminderSpell ~= id or button.recommendation ~= reason then B.HideTooltip(button) end
            button.reminderSpell, button.recommendation = id, reason
            if button.suggestion then button.suggestion:SetShown(reason ~= nil) end
            button.icon:SetTexture(entry and entry.icon); button.icon:SetShown(entry ~= nil)
            paintTimer(button, entry)
            if not InCombatLockdown() then
                local position = (row.leftSupportSlots or 0) + offset + index - 1
                if button.configuredPosition ~= position then
                    button:ClearAllPoints()
                    button:SetPoint("TOPRIGHT", row.health, "TOPLEFT", -gap - (row.leftIndicatorInset or 0) - position * (size + gap), A.Style.sideIconY)
                    button.configuredPosition = position
                end
                configureAction(button, id, row.unit)
            end
        end
    end

end
-- The strip expands the existing left-hand buff choices for one recipient.
function B.CloseRecipient()
    B.HideTooltip(B.tooltipButton)
    B.recipientRow = nil
end
function B.ToggleRecipient(row)
    if InCombatLockdown() or B.suspended or A.View.unlocked then return end
    local previous = B.recipientRow
    B.CloseRecipient()
    if previous ~= row and B.Scan(row.unit) then B.recipientRow = row end
    B.Refresh()
end
function B.PaintBlessings(row, choices, missingCount)
    local offset = math.min(missingCount, 4) + (missingCount > 4 and 1 or 0)
    local id, reason = A.BuffDefaults.Recommend(row.unit, choices)
    paintChoices(row, "blessingButtons", choices, offset, id, reason)
end
function B.PaintCatalog(row, choices, missingCount, blessingCount)
    local offset = math.min(missingCount, 4) + (missingCount > 4 and 1 or 0) + (blessingCount or 0)
    local id, reason
    if A.BuffCatalog then id, reason = A.BuffCatalog.Recommend(row.unit, choices) end
    paintChoices(row, "upkeepButtons", choices, offset, id, reason)
end
function B.PaintAuras(row, choices, missingCount, blessingCount)
    local offset = math.min(missingCount, 4) + (missingCount > 4 and 1 or 0) + (blessingCount or 0)
    -- A cautious ranged-play hint, not a claim about the Hunter's specialization.
    local id, reason
    local ok, _, class = pcall(UnitClass, "player")
    if ok and A.Access.Readable(class) and class == "HUNTER" then
        local role = A.Access.Read(UnitGroupRolesAssigned, "player")
        local hawk = {[13165]=true,[14318]=true,[14319]=true,[14320]=true,[14321]=true,[14322]=true,[25296]=true}
        for _, entry in ipairs(choices) do
            if role == "TANK" and entry.id == 13163 then
                id, reason = entry.id, "Suggested: personal dodge (assigned tank)."
                break
            elseif role ~= "TANK" and role ~= "HEALER" and hawk[entry.id] then
                id, reason = entry.id, "Suggested for ranged attacks (Hunter class fallback; combat style unknown)."
                break
            end
        end
    end
    paintChoices(row, "auraButtons", choices, offset, id, reason)
end
function B.RefreshPicker()
    if not B.picker then return end
    local entries = A.SmartBuffs.Entries()
    B.empty:SetShown(#entries == 0)
    for index = 1, math.max(#entries, #B.preferenceRows) do
        local row, entry = B.preferenceRows[index], entries[index]
        if entry and not row then
            row = CreateFrame("Frame", nil, B.content)
            B.preferenceRows[index] = row
            row:SetSize(476, 30); row:SetPoint("TOPLEFT", 4, -(index - 1) * 32)
            row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.label:SetPoint("LEFT", row, "LEFT", 0, 0)
            row.label:SetSize(258, 28); row.label:SetJustifyH("LEFT")
            row.buttons = {}
            for position, mode in ipairs({"smart", "manual", "off"}) do
                local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
                row.buttons[mode] = button
                button:SetSize(68, 24); button:SetPoint("LEFT", row, "LEFT", 264 + (position - 1) * 70, 0)
                button:SetScript("OnClick", function() A.SmartBuffs.Set(row.entry.key, mode) end)
            end
        end
        if row then
            row:SetShown(entry ~= nil); row.entry = entry
            if entry then
                row.label:SetText(entry.label)
                local current = A.SmartBuffs.Mode(entry.key, entry.fallback)
                for mode, button in pairs(row.buttons) do
                    local label = mode:sub(1, 1):upper() .. mode:sub(2)
                    button:SetText(mode == current and ("|cffffd100" .. label .. "|r") or label)
                    button:SetEnabled(not InCombatLockdown())
                end
            end
        end
    end
    B.content:SetHeight(math.max(32, #entries * 32))
end
function B.OpenPicker()
    if InCombatLockdown() then return end
    if not B.picker then
        local frame = CreateFrame("Frame", "ApogeeHealsBuffPicker", UIParent)
        B.picker = frame; frame:SetSize(530, 350); frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        frame:SetFrameStrata("DIALOG"); frame:EnableMouse(true); A.Style.Background(frame)
        local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        title:SetPoint("TOPLEFT", 12, -12); title:SetText("Smart buffs")
        local help = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        help:SetPoint("TOPLEFT", 12, -38); help:SetSize(500, 54); help:SetJustifyH("LEFT")
        help:SetText("Smart: useful missing buffs. Manual: expanded choices only. Off: hidden.\nClick a player's class strip to expand choices; click a buff to cast.\nYellow marks a suggestion. Your choices are saved for this character.")
        local scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", 8, -102); scroll:SetPoint("BOTTOMRIGHT", -30, 36)
        B.content = CreateFrame("Frame", nil, scroll); B.content:SetSize(488, 32)
        scroll:SetScrollChild(B.content); B.preferenceRows = {}
        B.empty = B.content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        B.empty:SetPoint("TOPLEFT", 4, -4); B.empty:SetText("No supported buffs learned yet.")
        local close = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        close:SetSize(70, 22); close:SetPoint("BOTTOMRIGHT", -12, 8); close:SetText("Close")
        close:SetScript("OnClick", function() frame:Hide() end)
        UISpecialFrames[#UISpecialFrames + 1] = "ApogeeHealsBuffPicker"
    end
    B.RefreshPicker(); B.picker:Show()
end
