local _, A = ...

-- Use the player's active talent group, never the tab being previewed.
function A.ReadSpec()
    local read = A.Access.Read
    local getter = C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup
    local count = read(GetNumSpecGroups)
    local dual = type(count) == "number" and count > 1
    local group = read(getter)
    if group == 1 or group == 2 then return group, dual or group == 2 end
    -- A client without talent groups can still use the original single setup.
    if not getter and not dual and not A.specs and not (type(ApogeeHealsDB) == "table" and ApogeeHealsDB.specs) then
        return 1, false
    end
end
function A.CheckClient()
    local version, build, _, interface = GetBuildInfo()
    local forever = (type(WOW_PROJECT_CAMELOT) == "number" and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT)
        or (WOW_PROJECT_ID == 1)
    if not forever then return false, "This client is not identified as WoW Forever." end
    for _, name in ipairs({ "issecretvalue", "canaccessvalue", "canaccesstable", "RegisterStateDriver",
        "InCombatLockdown", "UnitHealth", "UnitHealthMax", "UnitPower", "UnitPowerMax",
        "UnitPowerType", "UnitExists", "UnitName", "UnitIsConnected", "UnitIsDeadOrGhost" }) do
        if type(_G[name]) ~= "function" then return false, "Missing client API: " .. name end
    end
    if not C_Timer or type(C_Timer.After) ~= "function" then return false, "Missing timer API." end
    -- Live Forever 71619 API export is reviewed by central distribution.
    if tostring(build) ~= "70450" and tostring(build) ~= "70790" and tostring(build) ~= "70862" and tostring(build) ~= "70938" and tostring(build) ~= "70959" and tostring(build) ~= "71037" and tostring(build) ~= "71139" and tostring(build) ~= "71309" and tostring(build) ~= "71346" and tostring(build) ~= "71427" and tostring(build) ~= "71542" and tostring(build) ~= "71619" then
        print("Apogee Heals: unreviewed Forever build; in-game validation is required.")
    end
    return true
end
