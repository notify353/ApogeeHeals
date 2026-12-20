local m, a = dofile("tests/runtime_fixture.lua").Start()
local target = a.View.target
m.units.target = {name="Enemy", health=90, maxHealth=100, power=40, maxPower=100, kind=0, auras={}}
m.combat = true; m.Event("PLAYER_REGEN_DISABLED"); m.Flush()
local paints, rebuilds = 0, 0
target.hotContainers = {{UpdateAllAuras=function() rebuilds = rebuilds + 1 end}}
local paint = a.UnitAPI.PaintHealth
a.UnitAPI.PaintHealth = function(bar, unit, ...)
    if unit == "target" then paints = paints + 1 end
    return paint(bar, unit, ...)
end
for i = 1, 100 do
    m.units.target.health = 90 - i / 10
    m.Event("UNIT_HEALTH", "target")
    assert(target.health.value == m.units.target.health, "target health must update immediately")
    m.units.target.power = 40 - i / 10
    m.Event("UNIT_POWER_UPDATE", "target")
    assert(target.power.value == m.units.target.power, "target power must update immediately")
end
assert(paints == 200 and rebuilds == 0 and #m.timers == 0, "value changes need no deferred scans")
for i = 1, 100 do m.Event("UNIT_AURA", "target") end
assert(rebuilds == 0 and #m.timers == 1, "target aura bursts share one deferred refresh")
m.Flush()
assert(paints == 201 and rebuilds == 0, "native containers own updates for an unchanged target")
for i = 1, 100 do m.Event("UNIT_HEALTH", "nameplate1"); m.Event("UNIT_AURA", "raid1") end
assert(paints == 201 and #m.timers == 0, "unrelated units must not schedule party or aura work")
m.Event("UNIT_AURA", "target")
m.Event("PLAYER_LEAVING_WORLD")
m.Flush(); m.Event("UNIT_AURA", "target")
assert(paints == 201 and #m.timers == 0, "departed-world callbacks cannot refresh the target")
m.units.player.health = 25
m.units.target = {name="Arriving Enemy", health=65, maxHealth=100, power=15, maxPower=100,
    kind=0, connected=true, dead=false, distanceSquared=2500, auras={}}
m.Event("PLAYER_ENTERING_WORLD")
assert(a.View.rows[1].health.value == 25 and target.name.text == "Arriving Enemy"
    and target.health.value == 65, "arrival must replace old values immediately")
m.Flush()
assert(a.Bindings.pending and target.health.alpha == 0.45)
local tick = assert(a.Runtime.driver.scripts.OnUpdate, "combat reentry must resume range polling")
m.units.target.distanceSquared = 25
tick(a.Runtime.driver, 0.21)
assert(target.health.alpha == 1, "movement alone must restore the target's in-range appearance")
-- Switch from enemy to friendly to no target before the pending roster paint.
local player = a.View.rows[1]
local playerAnchor, targetAnchor = player.point, target.point
local playerClick, targetClick = player.attributes.type1, target.attributes.type1
m.Event("GROUP_ROSTER_UPDATE")
m.units.target = {name="Friendly", health=35, maxHealth=100, power=17, maxPower=100,
    kind=0, connected=true, dead=false, auras={}}
m.Event("PLAYER_TARGET_CHANGED")
assert(rebuilds == 1, "switching targets refreshes the new aura recipient immediately")
assert(target.name.text == "Friendly" and target.health.value == 35 and target.power.value == 17)
m.units.target = nil
m.Event("PLAYER_TARGET_CHANGED")
assert(target.name.text == "" and target.health.value == 0 and target.power.value == 0)
m.Flush()
assert(target.name.text == "")
m.units.player.dead = true
m.Event("PLAYER_DEAD"); m.Flush()
assert(player.status.text == "DEAD" and player.health.value == 0)
m.units.player.dead = false
m.Event("PLAYER_ALIVE"); m.Flush()
assert(player.status.text == "" and player.health.value == m.units.player.health)
assert(player.point == playerAnchor and player.attributes.unit == "player" and player.attributes.type1 == playerClick)
assert(target.point == targetAnchor and target.attributes.unit == "target" and target.attributes.type1 == targetClick)
-- On the return trip, cross the load with the old roster callback still queued.
m.Event("GROUP_ROSTER_UPDATE")
m.Event("PLAYER_LEAVING_WORLD")
m.units.player.health = 75
m.Event("PLAYER_ENTERING_WORLD")
assert(player.health.value == 75 and target.name.text == "")
m.Flush()
assert(a.Runtime.driver.scripts.OnUpdate and a.Bindings.pending)
m.combat = false; m.Event("PLAYER_REGEN_ENABLED"); m.Flush()
assert(not a.Bindings.pending and a.Runtime.driver.scripts.OnUpdate)
print("PASS combat target event bursts: immediate health, coalesced auras, unrelated-unit filtering and zoning")
