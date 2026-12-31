local _, A = ...
local U, R = {}, A.Access.Read
A.UnitAPI = U
function U.Clear(bar)
    bar:SetMinMaxValues(0, 1); bar:SetValue(0)
    bar:SetStatusBarColor(0.7, 0.7, 0.7, 1)
end
function U.CreateHealthCurve()
    if not C_CurveUtil or not C_CurveUtil.CreateColorCurve or not Enum
        or not Enum.LuaCurveType or not CreateColor then return nil end
    local ok, curve = pcall(function()
        local result = C_CurveUtil.CreateColorCurve()
        result:SetType(Enum.LuaCurveType.Step)
        for _, point in ipairs({ 0, 0.150001, 0.350001, 0.600001, 1 }) do
            result:AddPoint(point, CreateColor(A.Style.HealthColor(point)))
        end
        return result
    end)
    if ok then return curve end
end
function U.PaintHealth(bar, unit, curve)
    -- Native display sinks accept secrets. Do not read these values back into Lua.
    local ok = pcall(function()
        bar:SetMinMaxValues(0, UnitHealthMax(unit)); bar:SetValue(UnitHealth(unit))
    end)
    if not ok then U.Clear(bar); return false end
    local colored = curve and pcall(function()
        bar:SetStatusBarColor(UnitHealthPercent(unit, true, curve):GetRGBA())
    end)
    if not colored then bar:SetStatusBarColor(0.7, 0.7, 0.7, 1) end
    return true
end
function U.PaintPower(bar, unit, kind)
    if kind == nil then kind = R(UnitPowerType, unit) end
    if type(kind) ~= "number" then U.Clear(bar); return end
    local maximum = R(UnitPowerMax, unit, kind)
    if type(maximum) == "number" and maximum <= 0 then U.Clear(bar); return end
    local ok = pcall(function()
        bar:SetMinMaxValues(0, UnitPowerMax(unit, kind)); bar:SetValue(UnitPower(unit, kind))
        bar:SetStatusBarColor(A.Style.PowerColor(kind))
    end)
    if not ok then U.Clear(bar) end
end
function U.ClearRowPower(row)
    U.Clear(row.power)
    U.Clear(row.manaPower); U.Clear(row.formPower)
    row.power:SetAlpha(1)
    row.manaPower:SetAlpha(0); row.formPower:SetAlpha(0)
end
function U.PaintRowPower(row, hidden)
    local ok, _, class = pcall(UnitClass, row.unit)
    local kind = R(UnitPowerType, row.unit)
    local split = row.unit == "player" and ok and A.Access.Readable(class) and class == "DRUID"
        and (kind == 1 or kind == 3)
    -- Geometry is fixed at creation. Only native display values/alpha change
    -- during combat; restricted resource quantities never control the layout.
    row.power:SetAlpha((hidden or split) and 0 or 1)
    row.manaPower:SetAlpha(split and not hidden and 1 or 0)
    row.formPower:SetAlpha(split and not hidden and 1 or 0)
    if split then
        U.PaintPower(row.manaPower, row.unit, 0)
        U.PaintPower(row.formPower, row.unit, kind)
    else
        U.Clear(row.manaPower); U.Clear(row.formPower)
        U.PaintPower(row.power, row.unit)
    end
end
function U.PaintClassColor(label, classToken)
    -- Always reset first so reused party slots cannot retain the previous class.
    label:SetTextColor(1, 1, 1, 1)
    if not A.Access.Readable(classToken) or type(classToken) ~= "string" then return end
    pcall(function()
        local color = C_ClassColor.GetClassColor(classToken)
        if A.Access.Readable(color) and color then label:SetTextColor(color:GetRGB()) end
    end)
end
local function activeCast(idIndex, ok, ...)
    if not ok or select("#", ...) == 0 then return false end
    -- Both info APIs return a public isTradeskill boolean, even when the
    -- name is restricted and castBarID is absent. False is a valid result.
    local isTradeskill = select(6, ...)
    if A.Access.Readable(isTradeskill) and type(isTradeskill) == "boolean" then return true end

    -- Keep supporting partial results with a public ID or name.
    local castBarID = select(idIndex, ...)
    local name = ...
    return (A.Access.Readable(castBarID) and castBarID ~= nil)
        or (A.Access.Readable(name) and type(name) == "string" and name ~= "")
end
local function hasCast(info, unit, idIndex)
    return type(info) == "function" and activeCast(idIndex, pcall(info, unit))
end
local targetCastColor = {0.95, 0.65, 0.20, 1}
local function setCastTimer(bar, duration, unit, interpolation, direction, color)
    local timer = duration(unit)
    if A.Access.Readable(timer) and timer == nil then return false end
    bar:SetTimerDuration(timer, interpolation, direction)
    bar:SetStatusBarColor(unpack(color))
    return true
end
-- The first result controls visibility. The second requests a timer recheck
-- for an active spell, including one whose duration is not ready yet.
function U.PaintCast(bar, unit, color)
    local directions = Enum and Enum.StatusBarTimerDirection
    local interpolation = Enum and Enum.StatusBarInterpolation
    if not directions or not interpolation or type(bar.SetTimerDuration) ~= "function" then return false end
    local duration, direction
    if hasCast(UnitCastingInfo, unit, 10) then
        duration, direction = UnitCastingDuration, directions.ElapsedTime
    elseif hasCast(UnitChannelInfo, unit, 11) then
        duration, direction = UnitChannelDuration, directions.RemainingTime
    end
    if type(duration) ~= "function" or direction == nil then return false end
    -- Pass the duration directly to the native timer sink; never read timestamps
    -- or do arithmetic/comparisons on restricted cast data.
    local ok, painted = pcall(setCastTimer, bar, duration, unit, interpolation.Immediate, direction, color or targetCastColor)
    return ok and painted, true
end
function U.PaintClassStrip(strip, classToken)
    strip:SetColorTexture(unpack(A.Style.muted))
    if not A.Access.Readable(classToken) or type(classToken) ~= "string" then return end
    pcall(function()
        local color = C_ClassColor.GetClassColor(classToken)
        if A.Access.Readable(color) and color then
            local r, g, b = color:GetRGB()
            strip:SetColorTexture(r, g, b, 1)
        end
    end)
end
function U.PaintFullName(label, unit)
    label:SetText("")
    -- Unit names may be restricted in instances. Pass them straight to native
    -- text sinks; never concatenate, compare, or read back restricted text.
    local ok, name, surname = pcall(UnitName, unit)
    if not ok or (A.Access.Readable(name) and type(name) ~= "string") then return end
    -- A restricted optional surname cannot establish whether a suffix exists.
    -- Still display the name instead of blanking the entire identity.
    if not A.Access.Readable(surname) or type(surname) ~= "string" or surname == "" then
        pcall(label.SetText, label, name)
        return
    end
    local constants = Constants and Constants.CharacterNameSeparatorConsts
    local separator = constants and constants.CHARACTERNAME_SURNAME_SEPARATOR
    if not A.Access.Readable(separator) or type(separator) ~= "string" then separator = " " end
    pcall(label.SetFormattedText, label, "%s%s%s", name, separator, surname)
end
function U.PaintName(label, unit)
    local classOK, _, classToken = pcall(UnitClass, unit)
    if classOK then U.PaintClassColor(label, classToken)
    else label:SetTextColor(1, 1, 1, 1) end
    U.PaintFullName(label, unit)
end
function U.State(unit)
    if R(UnitExists, unit) ~= true then return "missing" end
    local connected, dead = R(UnitIsConnected, unit), R(UnitIsDeadOrGhost, unit)
    if connected == false then return "offline" end
    if dead == true then return "dead" end
    if connected ~= true or dead ~= false then return "unknown" end
    return "alive"
end
function U.PaintLevel(label, unit)
    local level = R(UnitLevel, unit)
    if type(level) == "number" and level > 0 then label:SetFormattedText("%d", level)
    else label:SetText("?") end
end

function U.PaintTargetIdentity(row)
    local unit = row.unit
    local player = R(UnitIsPlayer, unit)
    row.name:SetText(""); row.level:SetText("")
    row.name:SetTextColor(1, 1, 1, 1)
    row.classStrip:SetColorTexture(unpack(A.Style.muted))
    if R(UnitExists, unit) == false then return end
    U.PaintFullName(row.name, unit)
    U.PaintLevel(row.level, unit)
    if player == true then
        local ok, _, classToken = pcall(UnitClass, unit)
        if ok then U.PaintClassStrip(row.classStrip, classToken) end
    elseif player == false then
        local reaction = R(UnitReaction, unit, "player")
        if type(reaction) ~= "number" then return end
        if reaction >= 5 then row.classStrip:SetColorTexture(0.28, 0.74, 0.46, 1)
        elseif reaction == 4 then row.classStrip:SetColorTexture(0.90, 0.74, 0.22, 1)
        elseif reaction >= 1 then row.classStrip:SetColorTexture(0.86, 0.30, 0.30, 1) end
    end
end
