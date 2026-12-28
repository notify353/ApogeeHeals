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
-- Spellbook events often arrive between the group event and its getter.
-- Keep one bounded retry chain until the getter agrees, even across events.
local expected, retry
local delays = {0, 0.05, 0.15, 0.4, 1, 2}
function A.CancelSpecRetry()
    expected, retry = nil, nil
end
function A.ConfirmSpec(event, value, resume)
    if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_ENABLED" then
        A.CancelSpecRetry()
    elseif event == "ACTIVE_TALENT_GROUP_CHANGED" and A.Access.Readable(value)
        and (value == 1 or value == 2) and value ~= expected then
        expected, retry = value, nil
    end
    local group, dual = A.ReadSpec()
    if group and (not expected or group == expected) then
        A.CancelSpecRetry()
        return group, dual
    end
    if retry or InCombatLockdown() or not C_Timer or not C_Timer.After then return end
    local index = 1
    local function check()
        if retry ~= check then return end
        if InCombatLockdown() then A.CancelSpecRetry(); return end
        -- A superseded event must not pin the player indefinitely. Only a
        -- readable live group can resume editing, even on the final attempt.
        if index == #delays then expected = nil end
        resume()
        if retry ~= check then return end
        index = index + 1
        if delays[index] then C_Timer.After(delays[index], check) else retry = nil end
    end
    retry = check
    C_Timer.After(delays[index], check)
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
