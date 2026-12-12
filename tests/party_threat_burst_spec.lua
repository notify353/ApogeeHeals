local m, a = dofile("tests/runtime_fixture.lua").Start()
for i = 1, 4 do
    m.units["party" .. i] = {name="Ally", health=80, maxHealth=100, power=40,
        maxPower=100, kind=0, connected=true, dead=false, auras={}}
end
local reads, status = 0, 1
UnitThreatSituation = function(unit, ...)
    assert(select("#", ...) == 0 and (unit == "player" or unit:match("^party[1-4]$")))
    reads = reads + 1
    return status
end
local unrelated = 0
local buffs, target = a.Buffs.Refresh, a.View.RefreshTarget
a.Buffs.Refresh = function(...) unrelated=unrelated+1; return buffs(...) end
a.View.RefreshTarget = function(...) unrelated=unrelated+1; return target(...) end
for i = 1, 40 do
    m.Event("UNIT_THREAT_SITUATION_UPDATE", "party1")
    m.Event("UNIT_THREAT_LIST_UPDATE", "nameplate1")
end
assert(reads == 0 and #m.timers == 1,
    "same-frame threat bursts must queue one display refresh, observed reads=" .. reads)
status = 3
m.Flush()
assert(reads == 5 and unrelated == 0, "one five-recipient pass without aura or target rebuilding")
for _, row in ipairs(a.View.rows) do
    assert(row.partyThreat[3].value == 3, "callback must sample the latest state")
end
-- Combining events in either order still samples each recipient once.
for _,first in ipairs({"UNIT_HEALTH","UNIT_THREAT_LIST_UPDATE"}) do
    local before = reads
    m.Event(first, "player")
    m.Event(first == "UNIT_HEALTH" and "UNIT_THREAT_LIST_UPDATE" or "UNIT_HEALTH", "player")
    m.Flush()
    assert(reads == before + 5, "Full refresh covers pending party threat")
end
-- No work survives suspension; a subsequent world entry reads current state.
m.Event("UNIT_THREAT_LIST_UPDATE", m.Secret())
m.Event("PLAYER_LEAVING_WORLD")
local before = reads
m.Flush()
assert(reads == before and not a.Runtime.partyThreatPending, "world-exit callback cannot query threat")
status = 1
m.Event("PLAYER_ENTERING_WORLD"); m.Flush()
assert(a.View.rows[2].partyThreat[2].value == 1, "world reentry reconciles current state")
-- Entering preview between queue and dispatch clears real rows without a query.
m.Event("UNIT_THREAT_LIST_UPDATE", "target")
a.View.SetUnlocked(true)
before = reads; m.Flush()
assert(reads == before and a.View.rows[2].partyThreat[2].alpha == 0, "preview blocks a queued read")
a.View.Lock(); m.Flush()
-- A failed API sample cannot leave the next update permanently pending.
UnitThreatSituation = function() error("temporarily unavailable") end
m.Event("UNIT_THREAT_LIST_UPDATE", "target"); m.Flush()
assert(not a.Runtime.partyThreatPending and a.View.rows[2].partyThreat[2].alpha == 0)
UnitThreatSituation = function() return 3 end
m.Event("UNIT_THREAT_LIST_UPDATE", "target"); m.Flush()
assert(a.View.rows[2].partyThreat[3].value == 3 and a.View.rows[2].partyThreat[3].alpha == 1)
print("PASS healer threat event bursts: one fresh party pass, no unrelated rebuilds, suspended/preview callbacks and API recovery")
