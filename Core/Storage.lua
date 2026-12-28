local _, A = ...
A.Storage = {}
function A.Storage.DefaultPosition()
    -- Independent Forever placement at 2x scale: align with Tank's 112px bars.
    -- Tank's player + single target + label end at UIParent center y=-81;
    -- this starts at y=-90, leaving a 9px gap without a runtime dependency.
    return { x = 70.5, y = -45 }
end
function A.Storage.DefaultEditorPosition()
    -- Match Keybinds' default Mouse grid: left edge -270, bottom -222.
    -- Ten logical pixels below it, independent of sibling load/visibility.
    return { x = -270, y = -232 }
end
local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < 100000
end
function A.Storage.Open(saved)
    if type(saved) == "table" and (tonumber(saved.version) or 0) > 3 then
        return nil, "Saved position is from a newer version; data preserved."
    end
    local position = type(saved) == "table" and saved.position
    if type(position) ~= "table" or not finite(position.x) or not finite(position.y) then
        position = A.Storage.DefaultPosition()
    end
    local editor = type(saved) == "table" and saved.editorPosition
    local editorPosition
    if type(editor) == "table" and finite(editor.x) and finite(editor.y) then
        editorPosition = { x = editor.x, y = editor.y }
    end
    local bindings = {}
    local source = type(saved) == "table" and saved.bindings
    if type(source) == "table" then
        for _, slot in ipairs(A.Bindings.slots) do
            local id = source[slot.id]
            if type(id) == "number" and id > 0 and id < 2147483647 and id % 1 == 0 then
                bindings[slot.id] = id
            elseif type(id) == "table" and id.kind == "item" and type(id.id) == "number"
                and id.id > 0 and id.id < 2147483647 and id.id % 1 == 0 then
                bindings[slot.id] = {kind="item", id=id.id}
            end
        end
    end
    local buffs = {}
    local watched = type(saved) == "table" and saved.buffs
    if type(watched) == "table" then
        for index = 1, A.Buffs.limit do
            local entry = watched[index]
            if type(entry) == "table" and type(entry.id) == "number"
                and entry.id > 0 and entry.id < 2147483647 and entry.id % 1 == 0
                and type(entry.enabled) == "boolean" then
                buffs[#buffs + 1] = {id=entry.id, enabled=entry.enabled, party=entry.party == true}
            end
        end
    end
    -- Retain the historical field verbatim for compatibility; minimap placement
    -- never initializes from it or writes session drags back to it.
    local angle
    if type(saved) == "table" then angle = saved.minimapAngle end
    local threatPosition = type(saved) == "table" and saved.threatPosition
    if type(threatPosition) == "table" and finite(threatPosition.x) and finite(threatPosition.y) then
        threatPosition = {x=threatPosition.x, y=threatPosition.y}
    else threatPosition = nil end
    local threatEnabled
    if type(saved) == "table" and type(saved.threatEnabled) == "boolean" then threatEnabled = saved.threatEnabled end
    local smartBuffs = {}
    if type(saved) == "table" and type(saved.smartBuffs) == "table" then
        for key, mode in pairs(saved.smartBuffs) do
            if type(key) == "string" and #key <= 80
                and (mode == "smart" or mode == "manual" or mode == "off") then smartBuffs[key] = mode end
        end
    end
    local choice = type(saved) == "table" and saved.defaultSpells
    return { version = 3, position = { x = position.x, y = position.y }, bindings = bindings, buffs = buffs,
        smartBuffs = smartBuffs,
        defaultSpells = type(choice) == "table" and { enabled=choice.enabled, time=choice.time, serial=choice.serial } or nil,
        minimapAngle = angle, editorPosition = editorPosition, threatPosition = threatPosition, threatEnabled = threatEnabled }
end

-- Keep the single-spec format until unlock. Each child of the versioned
-- container uses the existing settings schema and owns all its nested tables.
function A.Storage.Select(group, dual)
    if dual and not A.specs then
        A.specs = { A.db, A.Storage.Open(A.db) }
        ApogeeHealsDB = { version = 4, specs = A.specs }
    end
    A.spec = group
    if A.specs then A.db = A.specs[group] end
end

function A.Storage.Initialize(group, dual)
    if not group then group, dual = A.ReadSpec() end
    if not group then return false end
    local saved = ApogeeHealsDB
    -- An unknown container must never be opened as a legacy single setup.
    if type(saved) == "table" and saved.specs ~= nil then
        local slots = saved.specs
        if saved.version ~= 4 or type(slots) ~= "table" then
            return false, "Incompatible spec settings. Saved data preserved."
        end
        for i = 1, 2 do
            if type(slots[i]) ~= "table" or slots[i] == saved or slots[i] == slots
                or slots[1] == slots[2] or slots[i].specs ~= nil
                or (tonumber(slots[i].version) or 0) > 3 then
                return false, "Incompatible spec settings. Saved data preserved."
            end
        end
        for i = 1, 2 do slots[i] = A.Storage.Open(slots[i]) end
        A.specs = slots
    else
        local selected, reason = A.Storage.Open(saved)
        if not selected then return false, reason end
        A.specs, A.db, ApogeeHealsDB = nil, selected, selected
    end
    A.Storage.Select(group, dual)
    return true
end

function A.Storage.Reset()
    local function defaults(old)
        local fresh = A.Storage.Open(nil)
        fresh.defaultSpells = old.defaultSpells
        return fresh
    end
    if A.specs then
        for i = 1, 2 do A.specs[i] = defaults(A.specs[i]) end
        A.db = A.specs[A.spec]
    else
        A.db = defaults(A.db)
        ApogeeHealsDB = A.db
    end
end
