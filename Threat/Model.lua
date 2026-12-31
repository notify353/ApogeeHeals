local _, A = ...
local M = {}
A.ThreatModel = M
local function state(value)
    return A.Access.Readable(value) and type(value) == "number"
        and value >= 0 and value <= 3 and value % 1 == 0
end
function M.Classify(lead, tanking, status)
    -- Lead state 3 means not first on threat, NOT necessarily loss of aggro.
    -- States 1/2 are combined by Blizzard's tank nameplate presentation.
    if state(status) and A.Access.Readable(tanking) and tanking == false then return "noAggro" end
    -- Lead is an independent native reading; missing detailed data must not
    -- discard it. Aggro availability is presented separately by the view.
    if not state(lead) then return "unknown" end
    if lead == 3 then return "noLead" end
    if lead == 1 or lead == 2 then return "weak" end
    return "lead"
end
function M.Sample(unit)
    local hostile = A.Access.Read(UnitCanAttack, "player", unit)
    if A.Access.Read(UnitExists, unit) == false
        or A.Access.Read(UnitIsDeadOrGhost, unit) == true
        or hostile == false then
        return "absent", "unknown"
    end
    if hostile ~= true then return "unknown", "unknown" end
    local ok, tanking, status, _, raw = pcall(UnitDetailedThreatSituation, "player", unit)
    local presence = "unknown"
    if ok and A.Access.Readable(status) then
        if status == nil then presence = "unengaged"
        elseif state(status) then presence = "present" end
    end
    local leadOK, lead = pcall(UnitThreatLeadSituation, "player", unit)
    if not leadOK then lead = nil end
    if not A.Access.Readable(lead) then presence, lead = "unknown", nil end
    if state(lead) then presence = "present" end
    -- Only presence/warning enter the model. Remaining results flow directly
    -- to the view in this refresh; never cache restricted samples.
    if not ok then tanking, status = nil, nil end
    return presence, M.Classify(lead, tanking, status), ok, tanking, raw
end
function M.New()
    return {entries={}, slots={}, sequence=0, count=0}
end
function M.Remove(model, unit)
    if not model.entries[unit] then return end
    model.entries[unit] = nil
    model.count = model.count - 1
    model.dirty = true
    for i = 1, 8 do if model.slots[i] == unit then model.slots[i] = nil end end
end
function M.Observe(model, unit, presence, warning)
    local entry = model.entries[unit]
    if presence == "absent" then M.Remove(model, unit); return end
    if presence == "unengaged" and not entry then return end
    if not entry then
        model.sequence = model.sequence + 1
        model.count = model.count + 1
        entry = {order=model.sequence}; model.entries[unit] = entry
        model.dirty = true
    end
    entry.warning = warning
end
function M.Fill(model)
    if not model.dirty then return end
    -- At most eight vacancies. A full stack never needs a queue or a sort.
    for i=1,8 do
        if not model.slots[i] then
            local oldest, candidate
            for unit, entry in pairs(model.entries) do
                if not entry.slot and (not oldest or entry.order < oldest.order) then
                    oldest, candidate = entry, unit
                end
            end
            if not oldest then break end
            model.slots[i], oldest.slot = candidate, i
        end
    end
    model.dirty = nil
end

-- Native containers own aura enumeration, filtering and stack text. No Lua scans.
function M.PaintDebuffs(row, unit)
    -- Rows start clear. Leave unbound rows eligible for post-combat setup.
    if not row.debuffContainers or row.debuffUnit == unit then return end
    for _,container in ipairs(row.debuffContainers) do
        container:SetUnit(unit); container:SetEnabled(true)
    end
    row.debuffUnit = unit
    for _,label in ipairs(row.debuffs) do label:SetText(""); label:Hide() end
end
