local m, a = dofile("tests/runtime_fixture.lua").Start()
local deniedCalls, readableCalls = 0, 0
local function denied()
    deniedCalls = deniedCalls + 1
    error("native context denied before Lua error handler")
end
local blocked = {
    IsForbidden = function() return false end,
    CanBeAccessedInContext = function() return false end,
    GetUnit = denied,
}
local allowed = {
    CanBeAccessedInContext = function() return true end,
    GetUnit = function() readableCalls = readableCalls + 1; return "nameplate1" end,
}
local forbidden = {IsForbidden = function() return true end, GetUnit = denied}
local legacy = {IsForbidden = function() return false end,
    GetUnit = function() return "nameplate2" end}
local secretResult = {CanBeAccessedInContext = function() return m.Secret() end, GetUnit = denied}
local unknown = {CanBeAccessedInContext = function() error("unavailable") end,
    IsForbidden = function() return false end, GetUnit = denied}
C_NamePlate = {GetNamePlates = function()
    return {blocked, allowed, forbidden, legacy, secretResult, unknown, m.Secret(), m.InaccessibleTable()}
end}
m.combat = true
for i = 1, 20 do a.Threat.Discover() end
assert(deniedCalls == 0, "nameplate discovery called a context-denied frame API")
assert(readableCalls == 20 and a.Threat.exposed.nameplate1 and a.Threat.exposed.nameplate2)
-- The native access decision remains authoritative even when IsForbidden is false.
blocked.CanBeAccessedInContext = function() return true end
blocked.GetUnit = function() return "nameplate3" end
a.Threat.Discover()
assert(a.Threat.exposed.nameplate3, "accessible nameplate did not recover")
C_NamePlate.GetNamePlates = function() return m.InaccessibleTable() end
a.Threat.Discover()
C_NamePlate.GetNamePlates = function() error("unavailable") end
a.Threat.Discover()
assert(deniedCalls == 0)
print("PASS nameplate discovery skips denied/secret objects before native access and preserves allowed/legacy recovery")

-- Exercise both generated families. Zoning drops a pending retry and the
-- same token is classified again for its new occupant.
m.combat = false
local id, checks, samples = nil, 0, 0
C_NamePlate.GetNamePlates = function() return {allowed} end
m.units.nameplate1 = {hostile=true, health=78, maxHealth=100}
local timer = m.Secret()
UnitCastingInfo = function(unit) if unit == "nameplate1" and timer then return "Cast" end end
UnitCastingDuration = function() return timer end
UnitCreatureType = function() checks = checks + 1; return m.Secret(), id end
UnitDetailedThreatSituation = function() samples = samples + 1; return true, 3 end
UnitThreatLeadSituation = function() return 0 end
UnitThreatPercentageOfLead = function() return 150 end
a.Threat.SetEnabled(true)
assert(checks == 1 and samples > 0 and a.Threat.model.count == 1)
local row = a.ThreatView.rows[1]
assert(row.cast.alpha == 1 and rawequal(row.cast.duration, timer) and row.health.alpha == 0)
m.Event("UNIT_SPELLCAST_STOP", "nameplate1")
samples = 0
m.Event("PLAYER_LEAVING_WORLD")
assert(row.cast.alpha == 0 and row.health.alpha == 0 and not next(row.events))
timer = nil
id = 11
m.Event("PLAYER_ENTERING_WORLD")
assert(checks == 2 and samples == 0 and a.Threat.model.count == 0)
id = 7
m.Event("NAME_PLATE_UNIT_ADDED", "nameplate1")
a.Threat.frame.scripts.OnUpdate(a.Threat.frame, 0.11)
assert(checks == 3 and samples == 2 and a.Threat.model.count == 1)
assert(row.cast.alpha == 0 and row.health.alpha == 1 and row.health.value == 78)
print("PASS totem filtering and active cast cleanup survive zoning and nameplate reuse")
