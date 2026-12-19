local m = dofile("tests/mock.lua").New()
m.units.target = {name="Enemy", health=90, maxHealth=100, power=40, maxPower=100, kind=0, auras={}}
m.units.targettarget = m.units.player
local a = m.Start()
local target = a.View.target
assert(not a.View.targetTarget, "Only the selected target should have a row")
assert(not a.Runtime.driver.events.UNIT_TARGET, "No need to track changes to another unit's target")
assert(#a.View.supportRows == 6 and a.View.supportRows[6] == target)
for _, frame in ipairs(m.frames) do
    assert(frame.unit ~= "targettarget" and frame.attributes.unit ~= "targettarget")
    assert(not frame.driver or not frame.driver:find("targettarget", 1, true))
end
for _, combat in ipairs({false, true}) do
    m.combat = combat
    m.Event("PLAYER_TARGET_CHANGED"); m.Flush()
    local pending = #m.timers
    m.units.targettarget = {name="Other", health=20, maxHealth=100, auras={}}
    m.Event("UNIT_TARGET", "target")
    m.Event("UNIT_HEALTH", "targettarget")
    m.Event("UNIT_AURA", "targettarget")
    assert(#m.timers == pending, "Changes to the removed recipient should not queue a refresh")
    assert(target.name.text == "Enemy" and target.health.value == 90 and target.attributes.unit == "target")
end
print("PASS only the selected target has a frame, secure recipient and event updates")
