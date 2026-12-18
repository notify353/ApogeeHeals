local Mock = dofile("tests/mock.lua")
local oldXML, oldUtil = C_XMLUtil, C_AuraContainerUtil
local function fixture(class, unavailable, failStartup, secrecy)
    local m = Mock.New()
    m.units.player.class = class
    Enum.SecrecyLevel = {NeverSecret=0}
    C_Secrets = secrecy and {GetSpellAuraSecrecy=function(id)
        assert(id == 6788)
        return secrecy
    end} or nil
    C_XMLUtil = {GetTemplateInfo = function() return {type="AuraContainer"} end}
    C_AuraContainerUtil = {ProcessCustomAuraButtonDurationBarOptions=function() end}
    if unavailable then C_AuraContainerUtil=nil end
    local create = CreateFrame
    local containers = {}
    CreateFrame = function(kind, name, parent, template)
        local frame = create(kind, name, parent, template)
        if template == "CustomAuraContainerTemplate" then
            function frame:AddAuraSlot() end
            function frame:SetAuraSlotCandidateFilters() end
            function frame:SetUnit(unit) assert(not m.combat); self.unit=unit end
            function frame:SetEnabled(enabled) self.enabled=enabled end
            function frame:UpdateAllAuras() self.refreshes=(self.refreshes or 0)+1 end
            function frame:AddAuraGroup(key, filter, options)
                if key ~= "ownHot" and key ~= "ownDebuff" then return end
                assert(not m.combat)
                self.filter, self.options = filter, options
                containers[#containers+1] = self
                local button = create("AuraButton", nil, self)
                self.button = button
                function button:SetCancelAuraButtons(value) assert(value==nil) end
                function button:SetDurationBar(duration, settings)
                    self.duration, self.settings = duration, settings
                end
                function button:IsShown() error("native visibility must not be read") end
                options.initializeFrame(button)
            end
        end
        return frame
    end
    local a = m.Load()
    if failStartup then a.Threat.Start=function() error("injected post-HoT startup failure") end end
    m.Event("ADDON_LOADED", "ApogeeHeals"); m.Flush()
    assert(a.started == not failStartup)
    return m, a, containers
end
local expectedRanks = {
    PRIEST = {{139,6074,6075,6076,6077,6078,10927,10928,10929,25315}, false},
    DRUID = {{774,1058,1430,2090,2091,3627,8910,9839,9840,9841,25299},
        {8936,8938,8939,8940,8941,9750,9856,9857,9858}, {408120,1238214,1238215}},
    SHAMAN = {{408521,1239242,1239243}},
}
local function assertRefreshes(row, action)
    local before={}
    for lane, c in ipairs(row.hotContainers) do before[lane]=c.refreshes or 0 end
    action()
    for lane, c in ipairs(row.hotContainers) do assert(c.refreshes>before[lane]) end
end
for _, class in ipairs({"PRIEST", "DRUID", "SHAMAN"}) do
    local m, a, containers = fixture(class)
    local lanes=#expectedRanks[class]
    assert(#containers==7*lanes and #a.View.hotContainers==7*lanes)
    local rows = {unpack(a.View.rows)}
    rows[#rows+1], rows[#rows+2] = a.View.target, a.View.targetTarget
    for index, row in ipairs(rows) do
      assert(#row.hotContainers==lanes)
      for lane, expected in ipairs(expectedRanks[class]) do
        local c = containers[(index-1)*lanes+lane]
        assert(row.hotContainers[lane]==c and c.enabled and c.unit==row.unit)
        assert(c.options.maxFrameCount==1)
        local ids = c.options.candidateFilters.includeSpellIDs
        if expected then
            assert(c.filter=="HELPFUL|PLAYER")
            for _, id in ipairs(expected) do assert(ids[id], "missing HoT rank "..id) end
            local count=0
            for _ in pairs(ids) do count=count+1 end
            assert(count==#expected, "unexpected HoT identity")
            -- Exclude shields, NPC spells, rune wrappers and other-client ranks.
            assert(not ids[17] and not ids[22419] and not ids[436937]
                and not ids[409954] and not ids[61295] and not ids[409810] and not ids[48438])
        else
            assert(class=="PRIEST" and lane==2 and c.filter=="HARMFUL|PLAYER")
            assert(ids==nil, "secret friendly debuffs must not be selected by spell ID")
            local excluded=c.options.candidateFilters.excludeDispelTypes
            for _, kind in ipairs({"Magic","Disease","Poison","Curse"}) do assert(excluded[kind]) end
            assert(c.options.candidateFilters.maxDuration == 15, "exclude permanent and long own debuffs")
        end
        assert(c.parent.driver=="[@"..row.unit..",help,nodead] show; hide")
        assert(c.parent.point[2]==row.health and c.parent.point[1]=="BOTTOMLEFT")
        local height=1.5
        assert(c.height==height and c.width==a.Style.width-a.Style.classStripHitWidth)
        assert(c.options.layout.elementHeight==height and c.options.layout.elementWidth==c.width)
        assert(c.parent.height==lanes*height+(lanes-1)*0.5)
        assert(c.parent.height<(a.Style.healthHeight-8)/2, "HoTs overlap centered artwork")
        assert(c.point[1]=="BOTTOMLEFT" and c.point[2]==c.parent and c.point[3]=="BOTTOMLEFT")
        assert(c.point[4]==0 and c.point[5]==(lane-1)*(height+0.5))
        if lane>1 then
            local previous=row.hotContainers[lane-1]
            assert(c.parent==previous.parent and c.point[5]>previous.point[5]+previous.height)
            assert(c.button.duration~=previous.button.duration, "HoTs must have independent timers")
        end
        assert(c.parent.level>row.nameLayer.level and c.parent.mouse==false)
        assert(c.button.mouse==false and c.button.duration.mouse==false)
        assert(c.button.duration.allPoints==c.button)
        assert(c.button.duration.reverseFill==(expected==false), "only debuff progress drains left to right")
        local color=expected==false and {1,0.95,0.2,1} or {1,1,1,1}
        for channel=1,4 do
            assert(c.button.duration.color[channel]==color[channel], "yellow debuff; white HoTs")
        end
        assert(c.button.settings.direction==Enum.StatusBarTimerDirection.RemainingTime)
        assert(c.button.settings.interpolation==Enum.StatusBarInterpolation.Immediate)
        assert(not next(c.button.scripts) and not next(c.button.attributes))
        assert(row.attributes.unit==row.unit and row.template=="SecureActionButtonTemplate")
      end
    end
    a.View.SetUnlocked(true)
    for _, c in ipairs(containers) do assert(not c.enabled) end
    a.View.SetUnlocked(false)
    for _, c in ipairs(containers) do assert(c.enabled) end
    m.combat=true; m.Event("PLAYER_REGEN_DISABLED"); m.Flush()
    for _, c in ipairs(containers) do assert(c.enabled) end
    assertRefreshes(a.View.target, function() m.Event("PLAYER_TARGET_CHANGED"); m.Flush() end)
    assertRefreshes(a.View.targetTarget, function()
        a.View.targetTarget.scripts.OnUpdate(a.View.targetTarget,0.2)
    end)
    local before = {}
    for _, c in ipairs(containers) do before[c] = c.refreshes or 0 end
    m.Event("UNIT_HEALTH", "player")
    for i = 1, 20 do m.Event("GROUP_ROSTER_UPDATE") end
    m.Flush()
    for _, c in ipairs(containers) do
        assert(c.refreshes == before[c] + 1, "one roster pass per aura lane, including target-of-target")
    end
    m.Event("PLAYER_LEAVING_WORLD")
    for _, c in ipairs(containers) do assert(not c.enabled) end
    m.Flush(); a.View.RefreshHotRecipients()
    for _, c in ipairs(containers) do assert(not c.enabled) end
    m.Event("PLAYER_ENTERING_WORLD"); m.Flush()
    for _, c in ipairs(containers) do assert(c.enabled) end
end
for _, class in ipairs({"WARRIOR", "PALADIN", "HUNTER", "ROGUE", "MAGE", "WARLOCK"}) do
    local _, _, unsupported = fixture(class)
    assert(#unsupported==0)
end
for _, secrecy in ipairs({0, 1, 2}) do
    local _, _, priest = fixture("PRIEST", false, false, secrecy)
    for i = 2, #priest, 2 do
        local filters = priest[i].options.candidateFilters
        assert(filters.maxDuration == 15)
        if secrecy == 0 then
            assert(filters.includeSpellIDs[6788] and not filters.includeSpellIDs[11196])
        else
            assert(not filters.includeSpellIDs, "restricted friendly auras reject identity filtering")
        end
    end
end
local _, _, absent = fixture("PRIEST", true)
assert(#absent==0)
for _, class in ipairs({"DRUID","PRIEST"}) do
    local m, a, failed = fixture(class, false, true)
    assert(#failed==7*#expectedRanks[class] and a.startupState=="failed")
    for _, c in ipairs(failed) do assert(not c.enabled) end
    m.Event("PLAYER_ENTERING_WORLD"); m.Flush()
    for _, c in ipairs(failed) do assert(not c.enabled) end
end
C_XMLUtil, C_AuraContainerUtil = oldXML, oldUtil
print("PASS own HoT native configuration, seven fixed recipients, rank families, combat, preview, roster, target aliases, zoning and absent capabilities")
