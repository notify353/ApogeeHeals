local name = os.getenv("APOGEE_HEALS_RUNTIME_NAME") or "ApogeeHeals"
local root = os.getenv("APOGEE_HEALS_RUNTIME_ROOT")
local Mock = dofile("tests/mock.lua")
local group, count = 1, 1
local function talentAPI()
    C_SpecializationInfo = {GetActiveSpecGroup=function() return group end}
    GetNumSpecGroups = function() return count end
    GetServerTime = function() return 100 end
    ApogeeUIDev = ApogeeUI
    ApogeeSettingsRegistry, ApogeeDevSettingsRegistry = nil, nil
end
-- Recreate the SavedVariables boundary with fresh Lua objects.
local function encode(value)
    if type(value) == "string" then return string.format("%q", value) end
    if type(value) ~= "table" then return tostring(value) end
    local fields = {}
    for key, child in pairs(value) do
        fields[#fields+1] = "["..encode(key).."]="..encode(child)
    end
    return "{"..table.concat(fields,",").."}"
end
local function reload()
    return assert(loadstring("return "..encode(_G[name.."DB"])))()
end
local function start(saved)
    local m=Mock.New()
    talentAPI()
    m.units.player.class="PRIEST"
    Enum.SpellBookSpellBank={Player=0}
    C_Spell.GetSpellInfo=function(id) return {name="Spell"..id,iconID=id,spellID=id} end
    C_Spell.IsSpellHelpful=function() return true end
    C_Spell.IsSpellHarmful=function() return false end
    C_Spell.IsSpellPassive=function() return false end
    C_SpellBook={IsSpellKnown=function() return true end,IsSpellInSpellBook=function() return true end}
    local a={__ApogeeFamilyAdmission=function(n) return n==name end}
    local prefix=root and root.."/" or ""
    for line in io.lines(prefix..name..".toc") do
        if line:match("%.lua$") and not line:match("^__Distribution/") then
            assert(loadfile(prefix..line))(name,a)
        end
    end
    _G[name.."DB"]=saved
    m.addon=a; m.Event("ADDON_LOADED",name); m.Flush()
    return m,a
end
local m,a=start({version=3,position={x=10,y=-20},editorPosition={x=105,y=222},
    bindings={["1"]=2050,["2"]={kind="item",id=1251}},smartBuffs={armor="off"}})
assert(a.started and not a.specs and a.Bindings.rangeSpell==2050)
assert(a.Bindings.Put("1",2052))
count=2; m.Event("PLAYER_TALENT_UPDATE")
local first, second=unpack(a.specs)
assert(first.bindings["2"]~=second.bindings["2"] and second.bindings["1"]==2052)
assert(first.smartBuffs~=second.smartBuffs and first.editorPosition~=second.editorPosition)
assert(a.Settings.policy:Set(true))
a.BindingEditor.Open(); a.BindingEditor.source="1"; a.BindingEditor.customPosition=true
m.Event("ACTIVE_TALENT_GROUP_CHANGED",2,1)
assert(a.db==first and a.specPending and not a.Bindings.Put("1",nil))
group=2; m.Flush()
assert(a.db==second and not a.BindingEditor.source and not a.BindingEditor.customPosition)
assert(not second.defaultSpells.enabled and first.defaultSpells.enabled)
assert(a.Bindings.Put("1",2050)); assert(a.Bindings.Put("2",nil))
a.SmartBuffs.Set("armor","manual"); a.Threat.SetEnabled(true)
a.db.position.x=120; a.db.editorPosition.x=200
m.Event("PLAYER_TALENT_UPDATE"); assert(a.db==second)
group=1; m.Event("ACTIVE_TALENT_GROUP_CHANGED",1,2)
assert(a.db==first and a.Bindings.rangeSpell==2052 and a.View.rows[1].attributes.spell1==2052)
assert(a.View.root.point[4]==10 and a.BindingEditor.frame.point[4]==105)
assert(first.smartBuffs.armor=="off" and not a.ThreatView.root.shown and first.bindings["2"].id==1251)
m.combat=true; m.Event("PLAYER_REGEN_DISABLED")
group=2; m.Event("ACTIVE_TALENT_GROUP_CHANGED",2,1); a.View.pendingPosition=true
assert(a.db==first and a.Bindings.rangeSpell==2052)
m.combat=false; m.Event("PLAYER_REGEN_ENABLED"); m.Flush()
assert(a.db==second and a.Bindings.rangeSpell==2050 and a.View.target.attributes.spell1==2050)
assert(a.View.root.point[4]==120 and a.BindingEditor.frame.point[4]==200)
assert(a.ThreatView.root.shown and a.SmartBuffs.Mode("armor")=="manual")
group=nil; m.Event("SPELLS_CHANGED")
assert(a.specPending and not a.Bindings.Put("1",nil) and not a.ResetCharacter())
group=1; m.Flush(); assert(a.db==first and not a.specPending)
a.Settings.ResetPositions(); assert(not first.editorPosition and second.editorPosition.x==200)
group=2; m,a=start(reload())
assert(a.db.bindings["2"]==nil and a.db.bindings["1"]==2050 and a.specs[1].bindings["1"]==2052)
a.Settings.defaults.scripts.OnClick()
local popup=StaticPopupDialogs[m.popup]; assert(popup.text:find("both specs"))
popup.OnAccept(); m,a=start(reload())
for i,slot in ipairs(a.specs) do
    assert(next(slot.bindings)==nil and not slot.editorPosition and not slot.threatEnabled)
    assert(slot.defaultSpells.enabled==(i==1))
end
local old={version=3,bindings={["1"]=2052}}
group=nil; m,a=start(old); assert(not a.started and _G[name.."DB"]==old)
group=2; m.Event("PLAYER_ENTERING_WORLD")
assert(a.started and a.spec==2 and a.specs[1].bindings["1"]==2052)
local future={version=5,specs=a.specs}
m,a=start(future); assert(not a.started and _G[name.."DB"]==future)
print("PASS Heals spec migration, unlock, secure clicks, range, settings, combat, reload and reset")
