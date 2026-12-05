local m, a = dofile("tests/runtime_fixture.lua").Start()
local rows, view = a.View.rows, a.View
local function threatEvent(event, unit)
    m.Event(event, unit); m.Flush()
end
for i = 1, 4 do
    m.units["party" .. i] = {name="Ally" .. i, health=80, maxHealth=100, power=40,
        maxPower=100, kind=0, connected=true, dead=false, auras={}}
end
local statuses, reads = {player=0, party1=1, party2=2, party3=3}, 0
local function query(unit, ...)
    assert(select("#", ...) == 0, "healer indicators must not depend on a selected enemy")
    assert(unit == "player" or unit:match("^party[1-4]$"), "only fixed friendly recipients")
    reads = reads + 1
    return statuses[unit]
end
UnitThreatSituation = query
m.Event("GROUP_ROSTER_UPDATE"); m.Flush()
-- Model only the documented native range clamp to inspect the visible layers.
-- This is not engine rendering or current-client API acceptance.
local function color(row)
    local result
    for _, rail in ipairs(row.partyThreat) do
        if rail.alpha ~= 0 and rail.value > rail.min then result = rail.color end
    end
    return result and table.concat(result, ",")
end
local amber, red = "1,0.67,0.14,1", "0.96,0.22,0.25,1"
assert(not color(rows[1]) and not color(rows[5]), "zero/missing threat is blank")
assert(color(rows[2]) == amber and color(rows[3]) == red and color(rows[4]) == red,
    "elevated threat is amber; both tanking states are red")
assert(not view.target.partyThreat and not view.targetTarget.partyThreat, "party-only feature")
assert(a.db.threatEnabled ~= true, "party indicator is independent of disabled tank display")
local row = rows[2]
local anchor, recipient, hit = row.point, row.attributes.unit, row.hitRectInsets
for _, rail in ipairs(row.partyThreat) do
    assert(rail.parent == row and rail.mouse == false, "not faded by health range or interactive")
    assert(rail.height == row.height and rail.point[1] == "TOPRIGHT"
        and rail.point[2] == row and rail.point[3] == "TOPLEFT" and rail.point[5] == 0,
        "rail shares the full health/power row height, top edge and inherited scale")
    assert(rail.width >= 5, "colored rail is at least ten screen pixels at default scale")
end
local leftEdge = -2 - row.partyThreat[1].width
if row.drinkIcon.point[1] == "TOPRIGHT" then
    assert(row.drinkIcon.point[4] <= leftEdge - a.Style.sideIconGap, "drink icon clears wider rail")
end
for _, button in ipairs(row.buffButtons) do
    assert(button.point[4] <= leftEdge - a.Style.sideIconGap, "buff/resurrection buttons clear rail")
end
assert(not view.target.leftIndicatorInset, "target icon layout remains independent")
-- Threat can appear before the healer enters combat; events must also work in combat.
m.combat = true; m.Event("PLAYER_REGEN_DISABLED"); m.Flush()
statuses.party1 = 3
local timers = #m.timers
threatEvent("UNIT_THREAT_SITUATION_UPDATE", "party1")
assert(color(row) == red and #m.timers == timers, "coalesced display-only event, no aura rebuild")
statuses.party1 = 1
threatEvent("UNIT_THREAT_LIST_UPDATE", "nameplate1")
assert(color(row) == amber, "enemy threat-list changes refresh fixed party recipients")
assert(row.point == anchor and row.attributes.unit == recipient and row.hitRectInsets == hit,
    "combat updates preserve geometry and healing recipient")
-- Restricted event identities are never inspected; restricted results reach native sinks directly.
local secret = m.Secret()
statuses.party1 = secret
threatEvent("UNIT_THREAT_SITUATION_UPDATE", secret)
for _, rail in ipairs(row.partyThreat) do assert(rail.value == secret, "opaque value reaches native sink") end
statuses.party1 = nil; threatEvent("UNIT_THREAT_LIST_UPDATE", "target")
assert(not color(row), "missing data clears stale aggro")
for _, invalid in ipairs({-1, 4, 1.5, "3", false, {}, 0/0}) do
    statuses.party1 = invalid; threatEvent("UNIT_THREAT_SITUATION_UPDATE", "party1")
    assert(not color(row), "malformed public data must not imply aggro")
end
statuses.party1 = 3
UnitThreatSituation = function(unit) if unit == "party1" then error("unavailable") end return query(unit) end
threatEvent("UNIT_THREAT_SITUATION_UPDATE", "party1")
assert(not color(row) and color(rows[3]) == red, "one failed query does not break other rows")
UnitThreatSituation = query
local sink = row.partyThreat[3].SetValue
row.partyThreat[3].SetValue = function(self, value)
    if value == 3 then error("sink unavailable") end
    sink(self, value)
end
threatEvent("UNIT_THREAT_SITUATION_UPDATE", "party1")
assert(not color(row), "partially painted failures clear every layer")
row.partyThreat[3].SetValue = function() error("all value writes unavailable") end
threatEvent("UNIT_THREAT_SITUATION_UPDATE", "party1")
assert(not color(row) and row.partyThreat[3].alpha == 0, "failed clear sink hides stale art")
row.partyThreat[3].SetValue = sink
threatEvent("UNIT_THREAT_SITUATION_UPDATE", "party1"); assert(color(row) == red)
for _, key in ipairs({"dead", "connected"}) do
    m.units.party1[key] = key == "dead"
    m.Event("UNIT_FLAGS", "party1"); m.Flush(); assert(not color(row), "dead/offline clears")
    m.units.party1[key] = key ~= "dead"
end
local departing = m.units.party1
m.units.party1 = nil; m.Event("GROUP_ROSTER_UPDATE"); m.Flush()
assert(not color(row), "departed party member clears stale threat")
m.units.party1 = departing
m.Event("PLAYER_LEAVING_WORLD")
for _, item in ipairs(rows) do assert(not color(item), "world exit clears all indicators") end
local before = reads
threatEvent("UNIT_THREAT_LIST_UPDATE", "nameplate1"); m.Flush()
assert(reads == before, "suspended callbacks cannot query threat")
m.Event("PLAYER_ENTERING_WORLD"); m.Flush(); assert(color(row) == red, "world reentry recovers")
m.combat = false; m.Event("PLAYER_REGEN_ENABLED"); m.Flush()
view.SetUnlocked(true)
before = reads; threatEvent("UNIT_THREAT_LIST_UPDATE", "target")
assert(reads == before and not color(row), "preview suppresses live threat reads")
a.Preview.root.scripts.OnUpdate(a.Preview.root, 4)
assert(color(a.Preview.rows[2]) == red
    and color(a.Preview.rows[4]) == amber, "isolated synthetic preview")
view.Lock(); m.Flush(); assert(color(row) == red, "leaving preview recovers live data")
UnitThreatSituation = nil; view.RefreshPartyThreat()
assert(not color(row) and a.started, "missing optional threat API never disables healing")
print("PASS healer party threat: native discrete sinks, fixed recipients, combat events, failures, zoning, preview and healing isolation; live acceptance pending")
