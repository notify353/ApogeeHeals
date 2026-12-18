local m, a = dofile("tests/runtime_fixture.lua").Start()
local target, alias = a.View.target, a.View.targetTarget
m.units.target = {name="Enemy", health=90, maxHealth=100, power=40, maxPower=100, kind=0, auras={}}
m.units.targettarget = {name="Ally", health=80, maxHealth=100, power=30, maxPower=100, kind=0, auras={}}
m.combat = true; m.Event("PLAYER_REGEN_DISABLED"); m.Flush()
-- Count full native aura reconciliations, independently of the immediate health sinks.
local rebuilds, identities = 0, {}
alias.hotContainers = {{UpdateAllAuras=function()
    rebuilds = rebuilds + 1
    identities[#identities + 1] = m.units.targettarget and m.units.targettarget.name
end}}
local anchor, recipient = alias.point, alias.attributes.unit
local paints = {target=0, targettarget=0}
local paint = a.UnitAPI.PaintHealth
a.UnitAPI.PaintHealth = function(bar, unit, ...)
    if paints[unit] then paints[unit] = paints[unit] + 1 end
    return paint(bar, unit, ...)
end
for i = 1, 100 do
    m.units.target.health = 90 - i / 10
    m.units.targettarget.health = 80 - i / 10
    m.Event("UNIT_HEALTH", "target")
    m.Event("UNIT_POWER_UPDATE", "targettarget")
    assert(target.health.value == m.units.target.health and alias.health.value == m.units.targettarget.health,
        "health painting must stay immediate during event bursts")
end
assert(paints.target == 100 and paints.targettarget == 100, "Paint only the recipient of each value change")
assert(rebuilds == 0, "health/power bursts must not force full native aura rebuilds: " .. rebuilds)
assert(#m.timers == 0, "ordinary target values do not schedule party-wide scans")
for i = 1, 100 do m.Event("UNIT_AURA", "targettarget") end
assert(rebuilds == 0 and #m.timers == 1, "alias aura event bursts share one existing deferred refresh")
m.units.targettarget.name = "Replacement Ally"
m.Flush()
assert(rebuilds == 1 and identities[1] == "Replacement Ally", "queued refresh resolves the current alias")
assert(alias.name.text == "Replacement Ally")
for i = 1, 100 do m.Event("UNIT_AURA", "target") end
assert(rebuilds == 1 and #m.timers == 1, "target aura bursts do not rebuild synchronously")
m.Flush(); assert(rebuilds == 2, "target aura bursts reconcile once")
assert(paints.target == 102 and paints.targettarget == 102, "Aura bursts each share one health pass")
local before = rebuilds
m.units.targettarget.name = "Immediate Ally"
m.Event("UNIT_TARGET", "target")
assert(rebuilds == before + 1 and alias.name.text == "Immediate Ally", "alias changes reconcile immediately")
before = rebuilds
for i = 1, 100 do m.Event("UNIT_HEALTH", "nameplate1"); m.Event("UNIT_AURA", "raid1") end
assert(rebuilds == before and #m.timers == 0, "unrelated units must not schedule party or aura work")
alias.scripts.OnUpdate(alias, 0.2)
assert(rebuilds == before + 1, "existing alias polling still catches missed identity notifications")
m.Event("UNIT_AURA", "targettarget")
m.Event("PLAYER_LEAVING_WORLD")
before = rebuilds
m.Flush(); m.Event("UNIT_AURA", "targettarget"); alias.scripts.OnUpdate(alias, 0.2)
assert(rebuilds == before and #m.timers == 0, "departed-world callbacks cannot refresh auras")
m.units.targettarget.name = "Arriving Ally"
m.units.player.health = 25
m.units.target = {name="Arriving Enemy", health=65, maxHealth=100, power=15, maxPower=100,
    kind=0, connected=true, dead=false, distanceSquared=2500, auras={}}
m.Event("PLAYER_ENTERING_WORLD")
assert(a.View.rows[1].health.value == 25 and target.name.text == "Arriving Enemy"
    and target.health.value == 65 and alias.name.text == "Arriving Ally", "arrival must replace old values immediately")
m.Flush()
assert(a.Bindings.pending and target.health.alpha == 0.45)
local tick = assert(a.Runtime.driver.scripts.OnUpdate, "combat reentry must resume range polling")
m.units.target.distanceSquared = 25
tick(a.Runtime.driver, 0.21)
assert(target.health.alpha == 1, "movement alone must restore the target's in-range appearance")
assert(rebuilds > before and alias.name.text == "Arriving Ally", "world entry reconciles current aliases")
assert(alias.point == anchor and alias.attributes.unit == recipient, "combat refreshes preserve protected layout and recipient")
-- Switch from enemy to friendly to no target before the pending roster paint.
local player = a.View.rows[1]
local playerAnchor, targetAnchor = player.point, target.point
local playerClick, targetClick = player.attributes.type1, target.attributes.type1
m.Event("GROUP_ROSTER_UPDATE")
m.units.target = {name="Friendly", health=35, maxHealth=100, power=17, maxPower=100,
    kind=0, connected=true, dead=false, auras={}}
m.units.targettarget = nil
m.Event("PLAYER_TARGET_CHANGED")
assert(target.name.text == "Friendly" and target.health.value == 35 and target.power.value == 17)
assert(alias.name.text == "" and alias.health.value == 0)
m.units.target = nil
m.Event("PLAYER_TARGET_CHANGED")
assert(target.name.text == "" and target.health.value == 0 and target.power.value == 0)
m.Flush()
assert(target.name.text == "" and alias.name.text == "")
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
m.units.targettarget = nil
m.Event("PLAYER_ENTERING_WORLD")
assert(player.health.value == 75 and target.name.text == "" and alias.name.text == "")
m.Flush()
assert(a.Runtime.driver.scripts.OnUpdate and a.Bindings.pending)
m.combat = false; m.Event("PLAYER_REGEN_ENABLED"); m.Flush()
assert(not a.Bindings.pending and a.Runtime.driver.scripts.OnUpdate)
print("PASS combat target event bursts: immediate health, coalesced auras, current aliases, unrelated-unit filtering and zoning")
