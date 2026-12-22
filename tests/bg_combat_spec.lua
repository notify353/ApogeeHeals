local m, a = dofile("tests/runtime_fixture.lua").Start()
for _, unit in ipairs({"party1","party2","party3","party4","target"}) do
    m.units[unit] = {name=unit, health=80, maxHealth=100, power=40, maxPower=100,
        kind=0, connected=true, dead=false, auras={}}
end
m.combat=true; m.Event("PLAYER_REGEN_DISABLED"); m.Flush()
local paint, total, scans = a.UnitAPI.PaintHealth, 0, m.auraReads
a.UnitAPI.PaintHealth = function(...)
    total=total+1
    return paint(...)
end
for frame=1,100 do
    m.units.player.health=frame
    for i=1,8 do
        m.Event("UNIT_AURA","player")
        m.Event("UNIT_HEALTH","player")
        m.Event("UNIT_POWER_UPDATE","player")
        m.Event("UNIT_AURA","raid"..i)
        m.Event("UNIT_HEALTH","nameplate"..i)
    end
    assert(#m.timers==1)
    m.Flush()
    assert(a.View.rows[1].health.value==frame and m.auraReads==scans)
end
print("100 combat frames, player bursts, health paints: "..total)
assert(total==100,"only the changed unit should repaint")
-- Preserve every affected unit in one frame, even when threat arrives first.
for i=1,40 do
    m.Event("UNIT_THREAT_LIST_UPDATE","nameplate1")
    m.units.party1.health=i
    m.Event("UNIT_HEALTH","party1")
    m.units.party4.dead=i%2==0
    m.Event("UNIT_AURA","party4")
    m.Event("UNIT_AURA",m.Secret())
    assert(#m.timers==1)
    m.Flush()
    assert(a.View.rows[2].health.value==i)
    assert(a.View.rows[5].status.text==(m.units.party4.dead and "DEAD" or ""))
end
-- A real target change remains synchronous, including while a paint is queued.
local before=total
for i=1,50 do
    m.Event("UNIT_AURA","player")
    m.units.target.health=i
    m.Event("PLAYER_TARGET_CHANGED")
    assert(a.View.target.health.value==i)
    m.Flush()
end
assert(total==before+100,"one immediate target paint and one player paint per swap")
local same=UnitIsUnit
UnitIsUnit=function(a,b) if a=="target" and b=="party1" then return true end return same(a,b) end
m.units.target=m.units.party1
m.units.party1.health=63
m.Event("UNIT_HEALTH","party1"); m.Flush()
assert(a.View.target.health.value==63,"a targeted ally shares updates")
UnitIsUnit=same
-- A full refresh supersedes partial work in either order, even across loading.
m.Event("UNIT_HEALTH","player"); m.Event("GROUP_ROSTER_UPDATE")
m.units.party2.health=24; m.Flush()
assert(a.View.rows[3].health.value==24)
m.Event("UNIT_AURA","party1"); m.Event("PLAYER_LEAVING_WORLD")
m.Event("PLAYER_ENTERING_WORLD"); m.Event("UNIT_AURA","player")
local departed=table.remove(m.timers,1)
before=total; departed()
assert(total==before and a.Runtime.pending,"a stale callback must not consume the new world's queue")
m.units.party3.health=35; m.Flush()
assert(a.View.rows[4].health.value==35 and m.auraReads==scans)
print("PASS combat unit bursts, aliases, threat, target swaps, roster and zoning")
