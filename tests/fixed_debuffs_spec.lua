local Mock = dofile("tests/mock.lua")
local runtimeRoot = os.getenv("APOGEE_HEALS_RUNTIME_ROOT")
local runtimeName = os.getenv("APOGEE_HEALS_RUNTIME_NAME") or "ApogeeHeals"
local kinds = {"Magic", "Disease", "Poison", "Curse"}
local cases = {
    PALADIN={4987,1152,1152,false}, PRIEST={988,528,false,false},
    SHAMAN={false,2870,526,false}, DRUID={false,false,8946,2782},
    MAGE={false,false,false,475}, WARRIOR={false,false,false,false},
    ROGUE={false,false,false,false}, HUNTER={false,false,false,false},
    WARLOCK={false,false,false,false},
}
local function fixture(class, option)
    option = option or {}
    local m = Mock.New()
    m.units.player.class = class
    m.unknown = option.rankOneOnly and {[988]=true} or {}
    Enum.SpellBookSpellBank = {Player=0}
    C_Spell.GetSpellInfo = function(id) return {spellID=id,name="Spell "..id,iconID=id+100000} end
    C_Spell.IsSpellHelpful = function(id)
        return not (option.dispelNotHelpful and (id==527 or id==988))
    end
    C_Spell.IsSpellHarmful = function(id) return id==988 or id==527 end
    C_Spell.IsSpellPassive = function() return false end
    C_SpellBook = {IsSpellInSpellBook=function(id, bank, overrides)
        assert(bank==0 and overrides==false); return not m.unknown[id]
    end, IsSpellKnown=function(id) return not m.unknown[id] end}
    local globals = {"C_XMLUtil", "C_AuraContainerUtil", "C_StringUtil", "AuraContainerSortMethod", "AuraContainerSortDirection",
        "CustomAuraContainerSharedMixin", "CustomAuraButtonSharedMixin", "AuraButtonSharedMixin"}
    local previous = {}
    for _, key in ipairs(globals) do previous[key]=_G[key] end
    AuraContainerSortMethod = {AuraInstanceIDOnly=8}
    AuraContainerSortDirection = {Reverse=1}
    -- Blizzard_AuraContainer's Lua runs in UseSecureEnvironment. Only inbound
    -- object methods and explicitly copied enums are public, not these mixins.
    CustomAuraContainerSharedMixin, CustomAuraButtonSharedMixin, AuraButtonSharedMixin = nil, nil, nil
    C_XMLUtil = {GetTemplateInfo=function() return {type="AuraContainer"} end}
    C_AuraContainerUtil = not option.noDuration and {ProcessCustomAuraButtonDurationTextOptions=function() end} or nil
    Enum.NumericRuleFormatRounding={Up=1}
    m.formatters={}
    C_StringUtil=not option.noFormatter and {CreateNumericRuleFormatter=function()
        local formatter={SetBreakpoints=function(self,rules) self.rules=rules end}
        m.formatters[#m.formatters+1]=formatter
        return formatter
    end} or nil
    if option.noSort then AuraContainerSortMethod=nil end
    local create = CreateFrame
    CreateFrame = function(kind, name, parent, template)
        local frame = create(kind, name, parent, template)
        if template=="CustomAuraContainerTemplate" then
            frame.slots, frame.refreshes = {}, 0
            function frame:SetUnit(unit) assert(not m.combat); self.unit=unit end
            function frame:UpdateAllAuras() self.refreshes=self.refreshes+1 end
            function frame:AddAuraGroup(_, filter, config) self.group=config end
            function frame:AddAuraSlot(key, filter, config)
                assert(not m.combat and filter=="HARMFUL" and not config.templateNames)
                local visual = create("AuraButton", nil, self, "CustomAuraButtonTemplate")
                function visual:SetCancelAuraButtons(value) assert(value==nil) end
                function visual:SetTooltipAnchorPoint(value) self.tooltipAnchor=value end
                function visual:SetHideTooltipInCombat(value) self.hideTooltipInCombat=value end
                function visual:SetIcon(value) self.nativeIcon=value end
                function visual:SetDurationText(value, options)
                    assert(options and options.textFormatter)
                    self.durationText=value
                    self.durationOptions=options
                    value.GetText=function() error("addon read secret duration text") end
                end
                config.initializeFrame(visual)
                assert(not next(visual.scripts) and not next(visual.attributes))
                visual.IsShown=function() error("addon read native aura visibility") end
                visual.GetAuraInstance=function() error("addon read native aura") end
                self.slots[key]={frame=visual, config=config, filters=config.candidateFilters}
            end
            function frame:SetAuraSlotCandidateFilters(key, filters)
                assert(not m.combat); self.slots[key].filters=filters
            end
            if option.noSlots then frame.AddAuraSlot=nil end
        end
        return frame
    end
    local a
    if runtimeRoot then
        ApogeeUIDev=ApogeeUI
        _G[runtimeName.."DB"]=nil
        a={__ApogeeFamilyAdmission=function(name) return name==runtimeName end}
        for line in io.lines(runtimeRoot.."/"..runtimeName..".toc") do
            line=line:gsub("\r$", "")
            if line:match("%.lua$") and not line:match("^__Distribution/") then
                assert(loadfile(runtimeRoot.."/"..line))(runtimeName,a)
            end
        end
        m.addon=a
    else a=m.Load() end
    if option.fail then a.Threat.Start=function() error("injected startup failure") end end
    m.Event("ADDON_LOADED", runtimeName); m.Flush()
    for _, key in ipairs(globals) do _G[key]=previous[key] end
    assert(a.started==not option.fail)
    return m,a
end
local instances = {}
for class, expected in pairs(cases) do
    local m,a=fixture(class)
    local register, writes = RegisterStateDriver, 0
    RegisterStateDriver=function(...) writes=writes+1; return register(...) end
    local first=a.View.rows[1]
    local action, indicator=first.cleanseButtons[1], first.cleanseIndicator
    local attribute, filter=action.SetAttribute, indicator.SetAuraSlotCandidateFilters
    action.SetAttribute=function(...) writes=writes+1; return attribute(...) end
    indicator.SetAuraSlotCandidateFilters=function(...) writes=writes+1; return filter(...) end
    for i=1,20 do a.Cleansing.pending=true; a.Cleansing.Refresh() end
    assert(writes==0,"unchanged cleanse actions must not reinstall drivers, attributes or aura filters")
    RegisterStateDriver=register
    action.SetAttribute,indicator.SetAuraSlotCandidateFilters=attribute,filter
    instances[#instances+1]={m=m,a=a}
    assert(#a.View.supportRows==6)
    for _,row in ipairs(a.View.supportRows) do
        assert(row.fixedDebuffs and row.cleanseSlotCount==5 and #row.cleanseButtons==4)
        local icons, highlights = row.debuffContainer, row.cleanseIndicator
        assert(not icons.group and icons.unit==row.unit and highlights.unit==row.unit)
        assert(icons.parent==highlights.parent and icons.parent.driver=="[@"..row.unit..",help,nodead] show; hide")
        assert(icons.parent.point[2]==row.health and icons.parent.point[4]==a.Style.sideIconGap)
        assert(icons.width==5*a.Style.sideIconSize+4*a.Style.sideIconGap)
        assert(not icons.slots.Other and not highlights.slots.Other, "Other must not create an aura slot")
        local count=0
        for _ in pairs(icons.slots) do count=count+1 end
        assert(count==4, "only the four cleanse categories get aura icons")
        if row.unit ~= "target" then
            assert(row.drinkIcon.point[1]=="TOPRIGHT" and row.drinkIcon.point[3]=="TOPLEFT")
            assert(row.drinkIcon.point[4]==-(row.leftIndicatorInset or 0)-a.Style.sideIconGap and row.leftSupportSlots==1)
            for i,button in ipairs(row.buffButtons) do
                assert(button.point[4]==-(row.leftIndicatorInset or 0)-a.Style.sideIconGap-i*(a.Style.sideIconSize+a.Style.sideIconGap))
            end
            assert(row.rebirthButton == nil or row.rebirthButton.point[4]==-(row.leftIndicatorInset or 0)-a.Style.sideIconGap-2*(a.Style.sideIconSize+a.Style.sideIconGap))
        else assert(not row.leftSupportSlots) end
        local freedom=assert(row.freedomButton)
        assert(freedom.parent==row.fixedDebuffGate and freedom.point[4]==4*(a.Style.sideIconSize+a.Style.sideIconGap))
        assert(freedom.attributes.unit==row.unit and freedom.attributes.useOnKeyDown==false)
        assert(freedom.clicks[1]=="LeftButtonUp" and not freedom.scripts.OnClick)
        assert(freedom.spell==(class=="PALADIN" and 1044 or nil))
        assert(freedom.driver==(class=="PALADIN" and "show" or "hide"))
        assert(not highlights.slots.Movement and not icons.slots.Movement, "Freedom must not claim aura detection")
        for _,prefix in ipairs({"shift-","ctrl-","ctrl-shift-","alt-","alt-shift-","alt-ctrl-","alt-ctrl-shift-"}) do
            assert(freedom.attributes[prefix.."type1"]=="")
        end
        for index,kind in ipairs(kinds) do
            local slot=assert(icons.slots[kind])
            local visual=slot.frame
            assert(slot.config.sortMethod==8 and slot.config.sortDirection==1)
            assert(visual.mouse==false and visual.mouseMotion==true)
            assert(visual.tooltipAnchor=="ANCHOR_RIGHT" and visual.hideTooltipInCombat==false)
            assert(visual.nativeIcon and not visual.nativeIcon.texture, "native aura icon must supply artwork")
            local remaining=assert(visual.durationText)
            assert(remaining.parent==visual and remaining.drawLayer=="OVERLAY")
            assert(remaining.font[2]==10 and remaining.font[3]=="OUTLINE")
            assert(remaining.point[1]=="CENTER" and remaining.point[5]==0)
            assert(remaining.width==a.Style.sideIconSize-3 and remaining.height==12)
            assert(#m.formatters==1 and visual.durationOptions.textFormatter==m.formatters[1])
            local rules=visual.durationOptions.textFormatter.rules
            -- Model documented numeric-breakpoint semantics using public fixture
            -- values. The live C++ formatter and secret durations stay native.
            local function render(seconds)
                local rule=rules[1]
                for _,candidate in ipairs(rules) do if seconds>=candidate.threshold then rule=candidate end end
                if rule.format=="" then return "" end
                assert(rule.rounding==Enum.NumericRuleFormatRounding.Up and rule.step==1)
                return string.format(rule.format,math.max(rule.min,math.ceil(seconds)))
            end
            for _,case in ipairs({{300,""},{60.1,""},{60,""},{59.9,"60"},{45.2,"46"},{10,"10"},{0.1,"1"}}) do
                assert(render(case[1])==case[2], "numeric countdown threshold/rounding")
            end
            assert(remaining.justify=="CENTER" and remaining.wrap==false)
            for channel=1,4 do assert(remaining.color[channel]==1) end
            assert(visual.point[2]==icons.parent and visual.point[4]==(index-1)*(a.Style.sideIconSize+a.Style.sideIconGap))
            assert(slot.filters.includeDispelTypes[kind])
            local button=row.cleanseButtons[index]
            assert(button.parent==icons.parent and button.parent~=icons)
            assert(button.point[2]==icons.parent and button.point[4]==visual.point[4])
            assert(button.template=="SecureActionButtonTemplate" and not next(button.scripts) and not button.icon)
            assert(button.attributes.unit==row.unit and button.attributes.useOnKeyDown==false)
            assert(button.clicks[1]=="LeftButtonUp" and button.attributes.spell1==(expected[index] or nil))
            assert(button.driver==(expected[index] and "show" or "hide"))
            for _,prefix in ipairs({"shift-","ctrl-","ctrl-shift-","alt-","alt-shift-","alt-ctrl-","alt-ctrl-shift-"}) do
                assert(button.attributes[prefix.."type1"]=="")
            end
            local glow=highlights.slots[kind]
            assert((glow.filters.includeDispelTypes[kind]==true)==(expected[index]~=false))
            assert(glow.config.sortMethod==slot.config.sortMethod and glow.config.sortDirection==slot.config.sortDirection)
            assert(glow.frame.mouse==false and not glow.frame.mouseMotion)
            assert(not glow.frame.durationText, "only the representative icon gets a timer")
            assert(button.level<visual.level and visual.level<glow.frame.level)
            local edges=0
            for _,child in ipairs(m.frames) do
                if child.parent==glow.frame and child.kind=="Texture" then
                    edges=edges+1; assert(child.width==1 or child.height==1, "highlight obscures icon")
                end
            end
            assert(edges==4)
        end
    end
    a.View.SetUnlocked(true)
    for _,row in ipairs(a.View.supportRows) do
        assert(not row.debuffContainer.enabled and not row.cleanseIndicator.enabled)
        assert(row.fixedDebuffGate.driver=="[combat,@"..row.unit..",help,nodead] show; hide")
        for index,button in ipairs(row.cleanseButtons) do
            assert(button.spell==(expected[index] or nil))
        end
    end
    a.View.SetUnlocked(false)
    local reads=m.auraReads
    m.combat=true; m.Event("PLAYER_REGEN_DISABLED"); m.Flush()
    m.Event("UNIT_AURA","party1"); m.Event("GROUP_ROSTER_UPDATE"); m.Flush()
    local before=a.View.target.debuffContainer.refreshes
    m.Event("PLAYER_TARGET_CHANGED"); m.Flush()
    assert(a.View.target.debuffContainer.refreshes>before and m.auraReads==reads)
    for _,id in ipairs(expected) do if id then m.unknown[id]=true end end
    m.Event("SPELLS_CHANGED"); m.Flush()
    for i,id in ipairs(expected) do assert(a.View.target.cleanseButtons[i].spell==(id or nil)) end
    m.combat=false; m.Event("PLAYER_REGEN_ENABLED"); m.Flush()
    local fallback={PRIEST={527,552,false,false},DRUID={false,false,2893,false}}
    for i,id in ipairs(fallback[class] or {false,false,false,false}) do
        assert(a.View.target.cleanseButtons[i].spell==(id or nil))
    end
    m.Event("PLAYER_LEAVING_WORLD"); m.Flush()
    for _,row in ipairs(a.View.supportRows) do
        assert(not row.debuffContainer.enabled and not row.cleanseIndicator.enabled)
        assert(row.fixedDebuffGate.driver=="[combat,@"..row.unit..",help,nodead] show; hide")
        for i,id in ipairs(fallback[class] or {false,false,false,false}) do
            assert(row.cleanseButtons[i].spell==(id or nil))
        end
    end
    m.Event("PLAYER_ENTERING_WORLD"); m.Flush()
    assert(a.View.target.debuffContainer.enabled and a.View.target.cleanseIndicator.enabled)
end
-- Auto-locking preview at combat entry must not leave cleanses unbound until
-- combat ends. Only the native visibility gate changes availability in preview.
local previewMock,previewAddon=fixture("PRIEST")
previewAddon.View.SetUnlocked(true)
previewMock.combat=true; previewMock.Event("PLAYER_REGEN_DISABLED"); previewMock.Flush()
assert(not previewAddon.View.unlocked)
for _,row in ipairs(previewAddon.View.supportRows) do
    assert(row.cleanseButtons[1].spell==988, "combat entry from preview lost cleanse binding")
    assert(row.cleanseButtons[1].driver=="show")
    assert(row.fixedDebuffGate.driver=="[combat,@"..row.unit..",help,nodead] show; hide")
    assert(row.debuffContainer.enabled and row.cleanseIndicator.enabled)
end
previewMock.combat=false; previewMock.Event("PLAYER_REGEN_ENABLED"); previewMock.Flush()
for _,row in ipairs(previewAddon.View.supportRows) do
    assert(row.fixedDebuffGate.driver=="[@"..row.unit..",help,nodead] show; hide")
end
local _,failed=fixture("PRIEST",{fail=true})
for _,row in ipairs(failed.View.supportRows) do
    assert(not row.debuffContainer.enabled and not row.cleanseIndicator.enabled)
    for _,button in ipairs(row.cleanseButtons) do assert(not button.spell) end
end
local zoneMock,zoneAddon=fixture("PRIEST")
zoneMock.Event("PLAYER_LEAVING_WORLD"); zoneMock.Flush()
zoneMock.combat=true; zoneMock.Event("PLAYER_ENTERING_WORLD"); zoneMock.Flush()
for _,row in ipairs(zoneAddon.View.supportRows) do
    assert(row.cleanseButtons[1].spell==988, "combat world entry lost cleanse binding")
    assert(row.fixedDebuffGate.driver=="[combat,@"..row.unit..",help,nodead] show; hide")
    assert(row.debuffContainer.enabled and row.cleanseIndicator.enabled)
end
zoneMock.combat=false; zoneMock.Event("PLAYER_REGEN_ENABLED"); zoneMock.Flush()
assert(zoneAddon.View.target.fixedDebuffGate.driver=="[@target,help,nodead] show; hide")
local _,fallback=fixture("PRIEST",{noSort=true})
assert(not fallback.View.target.fixedDebuffs and #fallback.View.target.cleanseButtons==3)
local _,noDuration=fixture("PRIEST",{noDuration=true})
assert(noDuration.View.target.fixedDebuffs and noDuration.View.target.cleanseButtons[1].spell==988)
for _,slot in pairs(noDuration.View.target.debuffContainer.slots) do assert(not slot.frame.durationText) end
local _,noFormatter=fixture("PRIEST",{noFormatter=true})
assert(noFormatter.View.target.fixedDebuffs and noFormatter.View.target.cleanseButtons[1].spell==988)
for _,slot in pairs(noFormatter.View.target.debuffContainer.slots) do assert(not slot.frame.durationText) end
local _,noSlots=fixture("PRIEST",{noSlots=true})
assert(not noSlots.View.target.fixedDebuffs and noSlots.View.target.debuffContainer.group)
assert(not noSlots.View.target.cleanseIndicator and noSlots.View.target.cleanseButtons[1].spell==988)
print("PASS four fixed debuff types, no Other slot, Freedom position, hover/click separation, learned ranks, lifecycle, combat deferral and capability fallback")

-- Owner's live Forever report: rank 1 known, rank 2 unknown, neither helpful.
-- Keep both ranks in the native dispatch checks below, not only the mock filter.
for _,rankOneOnly in ipairs({true,false}) do
    local dm,da=fixture("PRIEST",{dispelNotHelpful=true,rankOneOnly=rankOneOnly})
    local expected=rankOneOnly and 527 or 988
    assert(not da.Bindings.Resolve(527) and not da.Bindings.Resolve(988))
    for _,row in ipairs(da.View.supportRows) do
        assert(row.cleanseButtons[1].spell==expected, "learned Dispel rejected for helpful=false")
        assert(row.cleanseIndicator.slots.Magic.filters.includeDispelTypes.Magic==true)
        assert(row.cleanseButtons[2].spell==528 and not row.cleanseButtons[3].spell
            and not row.cleanseButtons[4].spell)
        assert(row.fixedDebuffGate.driver=="[@"..row.unit..",help,nodead] show; hide")
    end
    instances[#instances+1]={m=dm,a=da}
    if rankOneOnly then
        dm.combat=true; dm.Event("PLAYER_REGEN_DISABLED"); dm.Flush()
        dm.unknown[988]=nil; dm.Event("SPELLS_CHANGED"); dm.Flush()
        assert(da.View.rows[1].cleanseButtons[1].spell==527)
        dm.combat=false; dm.Event("PLAYER_REGEN_ENABLED"); dm.Flush()
        assert(da.View.rows[1].cleanseButtons[1].spell==988)
        dm.unknown[988]=true; dm.Event("SPELLS_CHANGED"); dm.Flush()
        assert(da.View.rows[1].cleanseButtons[1].spell==527)
    end
end
print("PASS learned priest Dispel with helpful=false, rank selection, ordinary binding isolation and combat deferral")

-- Freedom remains prebound through preview and zoning into combat; learning
-- changes wait for combat exit. No harmful aura reads drive the action.
local fm,fa=fixture("PALADIN")
for _,row in ipairs(fa.View.supportRows) do
    fa.Buffs.PaintBlessings(row, {{id=19740,icon=135906}}, 0)
    local offset=row.unit=="target" and 0 or 1
    assert(row.blessingButtons[1].point[4]==-(row.leftIndicatorInset or 0)-fa.Style.sideIconGap-offset*(fa.Style.sideIconSize+fa.Style.sideIconGap))
    fa.Buffs.PaintBlessings(row, {{id=19740,icon=135906}}, 2)
    assert(row.blessingButtons[1].point[4]==-(row.leftIndicatorInset or 0)-fa.Style.sideIconGap-(offset+2)*(fa.Style.sideIconSize+fa.Style.sideIconGap))
end
local function freedomBound(id)
    for _,row in ipairs(fa.View.supportRows) do
        assert(row.freedomButton.spell==id and row.freedomButton.attributes.spell1==id)
        assert(row.freedomButton.driver==(id and "show" or "hide"))
    end
end
freedomBound(1044)
local tip=fa.View.rows[2].freedomButton
GameTooltip.SetSpellByID=function(_,id) assert(id==1044); return true end
tip.scripts.OnEnter(); assert(fa.Cleansing.tooltip==tip)
tip.scripts.OnHide(); assert(not fa.Cleansing.tooltip)
fa.View.SetUnlocked(true); freedomBound(1044)
tip.scripts.OnEnter(); assert(not fa.Cleansing.tooltip, "preview reopened Freedom tooltip")
fm.combat=true; fm.Event("PLAYER_REGEN_DISABLED"); fm.Flush(); freedomBound(1044)
tip.scripts.OnEnter(); assert(fa.Cleansing.tooltip==tip and GameTooltip.shown)
fm.Event("UNIT_HEALTH","party1"); fm.Flush()
assert(fa.Cleansing.tooltip==tip and GameTooltip.shown, "combat health refresh closed Freedom tooltip")
local reads=fm.auraReads
fm.Event("UNIT_AURA","party1"); fm.Flush(); assert(fm.auraReads==reads)
assert(fa.Cleansing.tooltip==tip and GameTooltip.shown, "combat aura refresh closed Freedom tooltip")
fm.Event("PLAYER_LEAVING_WORLD"); fm.Flush()
assert(not fa.Cleansing.tooltip and not GameTooltip.shown, "loading retained Freedom tooltip")
tip.scripts.OnEnter(); assert(not fa.Cleansing.tooltip, "loading reopened Freedom tooltip")
fm.Event("PLAYER_ENTERING_WORLD"); fm.Flush()
tip.scripts.OnEnter(); assert(fa.Cleansing.tooltip==tip and GameTooltip.shown)
fm.Event("PLAYER_TARGET_CHANGED"); fm.Flush()
assert(not fa.Cleansing.tooltip and not GameTooltip.shown, "target change retained Freedom tooltip")
fm.unknown[1044]=true; fm.Event("SPELLS_CHANGED"); fm.Flush(); freedomBound(1044)
fm.combat=false; fm.Event("PLAYER_REGEN_ENABLED"); fm.Flush(); freedomBound(nil)
fm.unknown[1044]=nil; fm.Event("SPELLS_CHANGED"); fm.Flush(); freedomBound(1044)
tip.scripts.OnEnter(); assert(fa.Cleansing.tooltip==tip)
fm.combat=true; fm.Event("PLAYER_REGEN_DISABLED"); fm.Flush()
assert(not fa.Cleansing.tooltip and not GameTooltip.shown, "combat entry retained old tooltip")
fm.combat=false; fm.Event("PLAYER_REGEN_ENABLED"); fm.Flush()
fm.Event("PLAYER_LEAVING_WORLD"); fm.Flush(); freedomBound(1044)
fm.combat=true; fm.Event("PLAYER_ENTERING_WORLD"); fm.Flush(); freedomBound(1044)
for _,row in ipairs(fa.View.supportRows) do
    assert(row.freedomButton.parent.driver=="[combat,@"..row.unit..",help,nodead] show; hide")
end
local _,failedFreedom=fixture("PALADIN",{fail=true})
for _,row in ipairs(failedFreedom.View.supportRows) do
    assert(not row.freedomButton.spell and row.freedomButton.driver=="hide")
end
instances[#instances+1]={m=fm,a=fa}
print("PASS Freedom learned action, no aura claims, tooltip, learning/combat/preview/loading/failure lifecycle")

-- Exercise exact native release dispatch for the new transparent secure buttons.
local root=os.getenv("APOGEE_FOREVER_EXPORT")
if not root or root=="" then print("SKIP native fixed-slot dispatch (no export)"); return end
local file=assert(io.open(root.."/Blizzard_FrameXML/SecureTemplates.lua","rb"))
local source=file:read("*a"):gsub("\r\n","\n"); file:close()
local function definition(name)
    local start=assert(source:find("function "..name,1,true))
    return source:sub(start,assert(source:find("\nend",start,true))+3)
end
local env=setmetatable({}, {__index=_G})
local function execute(code) local f=assert(loadstring(code)); setfenv(f,env); return f() end
local casts,lastID,lastUnit=0
env.SecureButton_GetAttribute=function(frame,key) return frame.attributes[key] end
env.SecureButton_GetModifiedAttribute=function(frame,key) return frame.attributes[key.."1"] end
env.CastSpellByID=function(id,unit) casts,lastID,lastUnit=casts+1,id,unit end
env.CastSpellByName=function() error("lost exact ID") end
env.GetCVarBool=function() return true end
env.OnActionButtonPressAndHoldRelease=function() error("unexpected held action") end
local cast=execute("return "..assert(source:match("SECURE_ACTIONS%.spell%s*=%s*(function.-\n    end);")))
env.OnActionButtonClick=function(frame,button)
    if frame.attributes.type1=="spell" then cast(frame,frame.attributes.unit,button) end
end
execute(definition("SecureActionButton_ShouldUseOnKeyDown").."\n"..definition("SecureActionButton_OnClick"))
for _,instance in ipairs(instances) do
    for _,row in ipairs(instance.a.View.supportRows) do
        local buttons={unpack(row.cleanseButtons)}; buttons[#buttons+1]=row.freedomButton
        for _,button in ipairs(buttons) do
            local before=casts
            env.SecureActionButton_OnClick(button,"LeftButton",true); assert(casts==before)
            env.SecureActionButton_OnClick(button,"LeftButton",false)
            assert(casts==before+(button.spell and 1 or 0))
            if button.spell then assert(lastID==button.spell and lastUnit==row.unit) end
        end
    end
end
print("PASS retained-export fixed type action exact-recipient/rank release dispatch")

-- The engine parses conditions; execute its real visibility resolver with a
-- small condition fixture to verify preview/combat, hostile and dead gating.
file=assert(io.open(root.."/Blizzard_RestrictedAddOnEnvironment/SecureStateDriver.lua","rb"))
source=file:read("*a"):gsub("\r\n","\n"); file:close()
local combat,helpful,dead=false,true,false
env.SecureCmdOptionParse=function(expression)
    local preview,unit=expression:match("^%[(combat,)@(%w+),help,nodead%] show; hide$")
    if not unit then unit=expression:match("^%[@(%w+),help,nodead%] show; hide$") end
    assert(unit)
    return (not preview or combat) and helpful and not dead and "show" or "hide"
end
local resolver=execute(definition("resolveDriver").."\nreturn resolveDriver")
local visibility={Show=function(self) self.shown=true end,Hide=function(self) self.shown=false end,
    SetAttribute=function() end}
for _,row in ipairs(previewAddon.View.supportRows) do
    local driver="[combat,@"..row.unit..",help,nodead] show; hide"
    combat,helpful,dead=false,true,false
    resolver(visibility,"state-visibility",driver); assert(not visibility.shown)
    combat=true; resolver(visibility,"state-visibility",driver); assert(visibility.shown)
    helpful=false; resolver(visibility,"state-visibility",driver); assert(not visibility.shown)
    helpful,dead=true,true; resolver(visibility,"state-visibility",driver); assert(not visibility.shown)
    combat,dead=false,false
    resolver(visibility,"state-visibility",row.fixedDebuffGate.driver); assert(visibility.shown)
end
print("PASS retained-export preview/combat visibility resolver with friendly/living conditions")
