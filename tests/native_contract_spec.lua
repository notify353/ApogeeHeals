local root = os.getenv("APOGEE_FOREVER_EXPORT")
if not root or root == "" then print("SKIP native export contracts (set APOGEE_FOREVER_EXPORT)"); return end
local function read(path)
    local file = assert(io.open(root .. "/" .. path, "rb"))
    local text = file:read("*a"):gsub("\r\n", "\n"); file:close(); return text
end
local function definition(text, name)
    local start = assert(text:find("function " .. name, 1, true))
    local finish = assert(text:find("\nend", start, true))
    return text:sub(start, finish + 3)
end
local source = read("Blizzard_FrameXML/SecureTemplates.lua")
local m = dofile("tests/mock.lua").New(); local a = m.Start()
local recipients = {unpack(a.View.rows)}
recipients[#recipients+1]=a.View.target; recipients[#recipients+1]=a.View.targetTarget
local env = setmetatable({}, {__index = _G})
local invoked, targeted = 0, nil
env.SecureButton_GetAttribute = function(frame, key) return frame.attributes[key] end
env.GetCVarBool = function() return true end -- Key-down global must not disable our release click.
env.OnActionButtonClick = function(frame, button)
    invoked = invoked + 1; assert(button == "LeftButton")
    assert(frame.attributes.type1 == "target")
end
env.OnActionButtonPressAndHoldRelease = function() error("unexpected press-and-hold") end
local code = definition(source, "SecureActionButton_ShouldUseOnKeyDown") .. "\n"
    .. definition(source, "SecureActionButton_OnClick")
local chunk = assert(loadstring(code)); setfenv(chunk, env); chunk()
for _, row in ipairs(recipients) do
    assert(env.SecureActionButton_OnClick(row, "LeftButton", false) == true)
end
assert(invoked == 7)
local action = assert(source:match("SECURE_ACTIONS%.target%s*=%s*(function.-\n    end);"))
env.SpellIsTargeting = function() return false end
env.CursorHasItem = function() return false end
env.TargetUnit = function(unit) targeted = unit end
chunk = assert(loadstring("return " .. action)); setfenv(chunk, env)
local target = chunk()
for _, row in ipairs(recipients) do target(row, row.unit, "LeftButton"); assert(targeted == row.unit) end

-- Execute the matching client's actual spell action and release dispatcher.
-- This proves the source contract, not secure provenance or physical input routing.
local spellAction = assert(source:match("SECURE_ACTIONS%.spell%s*=%s*(function.-\n    end);"))
local castID, castUnit, castCount = nil, nil, 0
env.SecureButton_GetModifiedAttribute = function(frame, field, button)
    assert(button == "RightButton")
    return frame.attributes[field .. "2"]
end
env.CastSpellByID = function(id, unit) castID, castUnit, castCount = id, unit, castCount + 1 end
env.CastSpellByName = function() error("spell rank identity was lost") end
chunk = assert(loadstring("return " .. spellAction)); setfenv(chunk, env)
local cast = chunk()
env.OnActionButtonClick = function(frame, button) cast(frame, frame.unit, button) end
for _, row in ipairs(recipients) do
    row.attributes.spell2 = 2050
    for _, keyDown in ipairs({false, true}) do
        env.GetCVarBool = function() return keyDown end
        local before = castCount
        env.SecureActionButton_OnClick(row, "RightButton", true)
        assert(castCount == before)
        env.SecureActionButton_OnClick(row, "RightButton", false)
        assert(castCount == before + 1 and castID == 2050 and castUnit == row.unit)
    end
end
print("PASS matching-export spell-ID/fixed-unit action and one release per gesture")
env.SecureButton_GetModifiedAttribute = function(frame, field, button)
    assert(button == "LeftButton"); return frame.attributes[field .. "1"]
end
env.OnActionButtonClick = function(frame, button) cast(frame, frame.attributes.unit, button) end
C_Spell.GetSpellInfo = function(id) return {name="Fortitude",iconID=1,spellID=id} end
local macroAction = assert(source:match("SECURE_ACTIONS%.macro%s*=%s*(function.-\n    end);"))
env.C_Macro = {RunMacroText=function(text)
    local unit = assert(text:match("^/cast %[@(%w+),exists,help%] Fortitude\n/stopspelltarget$"))
    castID, castUnit, castCount = 1243, unit, castCount + 1
end}
chunk = assert(loadstring("return " .. macroAction)); setfenv(chunk, env)
local macro = chunk()
env.OnActionButtonClick = function(frame, button)
    if frame.attributes.type1 == "macro" then macro(frame, frame.attributes.unit, button)
    else cast(frame, frame.attributes.unit, button) end
end
for _, row in ipairs(a.View.rows) do
    a.Buffs.Paint(row, {{id=1243,icon=1}})
    local reminder = row.buffButtons[1]
    assert(reminder.driver == "[combat] hide; show")
    for _, keyDown in ipairs({false, true}) do
        env.GetCVarBool = function() return keyDown end
        local before = castCount
        env.SecureActionButton_OnClick(reminder, "LeftButton", true)
        assert(castCount == before)
        env.SecureActionButton_OnClick(reminder, "LeftButton", false)
        assert(castCount == before + 1 and castID == 1243 and castUnit == row.unit)
    end
end
print("PASS matching-export buff reminder casts once on its fixed row unit")

local stateSource = read("Blizzard_RestrictedAddOnEnvironment/SecureStateDriver.lua")
local stateEnv = setmetatable({}, {__index = _G})
local raid, present = false, {player=true}
stateEnv.SecureCmdOptionParse = function(expression)
    local condition, partyOnly = expression:gsub("^%[group:raid%] hide; ", "")
    local unit = assert(condition:match("^%[@(%w+),exists%] show; hide$"))
    if raid and partyOnly == 1 then return "hide" end
    return present[unit] and "show" or "hide"
end
chunk = assert(loadstring(definition(stateSource, "resolveDriver") .. "\nreturn resolveDriver"))
setfenv(chunk, stateEnv); local resolve = chunk()
-- The engine supplies secure execution and condition parsing, modeled here.
local frame = {Show=function(self) self.shown=true end, Hide=function(self) self.shown=false end,
    SetAttribute=function() end}
for i, row in ipairs(a.View.rows) do
    resolve(frame, "state-visibility", row.driver); assert(frame.shown == (i == 1))
end
present.party1=true; resolve(frame, "state-visibility", a.View.rows[2].driver); assert(frame.shown)
present.party1=nil; resolve(frame, "state-visibility", a.View.rows[2].driver); assert(not frame.shown)
-- The subgroup tokens may still exist in a raid or battleground.
for i = 1, 4 do present["party"..i] = true end
present.target, present.targettarget = true, true
for _, inRaid in ipairs({false, true, false}) do
    raid = inRaid
    for _, row in ipairs(recipients) do
        resolve(frame, "state-visibility", row.driver)
        assert(frame.shown == (not raid or not row.unit:match("^party")), row.unit)
    end
end
print("PASS matching-export click dispatch, target action and visibility resolver contracts")

-- Execute the matching native item path without simulating a cast in addon code.
local itemAction = assert(source:match("SECURE_ACTIONS%.item%s*=%s*(function.-\n    end);"))
local used, uses
uses = 0
local itemEnv = setmetatable({
    SecureButton_GetModifiedAttribute=function(frame, field) return frame.attributes[field .. "2"] end,
    SecureCmdItemParse=function(item) assert(item == "item:1251"); return item end,
    C_Item={IsEquippableItem=function() return false end},
    SecureCmdUseItem=function(name, bag, slot, unit) used=unit; uses=uses+1 end,
}, {__index=env})
chunk = assert(loadstring("return " .. itemAction)); setfenv(chunk, itemEnv)
local useItem = chunk()
env.OnActionButtonClick = function(frame, button) useItem(frame, frame.attributes.unit, button) end
for _, row in ipairs(recipients) do
    row.attributes.type2 = "item"; row.attributes.item2 = "item:1251"
    for _, down in ipairs({false, true}) do
        env.GetCVarBool = function() return down end
        local before = uses
        env.SecureActionButton_OnClick(row, "RightButton", true); assert(uses == before)
        env.SecureActionButton_OnClick(row, "RightButton", false)
        assert(uses == before + 1 and used == row.unit)
    end
end
print("PASS matching-export item action, fixed recipient and release dispatch")
