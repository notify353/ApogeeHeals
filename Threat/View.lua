local _, A = ...
local V, S = {}, A.Style
A.ThreatView = V
local MAX_ROWS = A.ThreatModel.MAX_ROWS
local width, rowHeight, header = 56, 7.5, 0
local hudScale = S.scale * 1.3
local stripHeight = 4 / hudScale
local castColor = {1, 180/255, 70/255, 1}
local warnings = {
    lead={"LEAD", 0.28,0.74,0.46}, weak={"WEAK LEAD", 0.90,0.74,0.22},
    noLead={"NO LEAD", 0.92,0.48,0.24}, noAggro={"NO AGGRO", 0.86,0.30,0.30},
    unknown={"UNKNOWN", 0.65,0.70,0.78},
}
local function finite(value)
    return A.Access.Readable(value) and type(value) == "number"
        and value == value and math.abs(value) < 100000
end
-- Secret booleans go directly through native conversion to a native alpha sink.
-- The returned alpha and frame visibility are never read back.
local function setBooleanAlpha(region, value, yes, no)
    if A.Access.Readable(value) then
        if type(value) ~= "boolean" then error("unknown comparison") end
        region:SetAlpha(value and yes or no)
    else
        region:SetAlpha(C_CurveUtil.EvaluateColorValueFromBoolean(value, yes, no))
    end
end
function V.BooleanAlpha(region, value, yes, no)
    local ok = pcall(setBooleanAlpha, region, value, yes, no)
    if not ok then region:SetAlpha(0) end
    return ok
end
function V.Place()
    if InCombatLockdown() then return end
    local extent=width+28
    V.root:SetScale(hudScale)
    V.root:SetSize(extent, MAX_ROWS * rowHeight - 0.5)
    V.root:ClearAllPoints()
    V.root:SetPoint("TOPLEFT", UIParent, "CENTER", -extent/2, 3.5)
end
function V.StopMoving()
    -- Compatibility with runtime lifecycle calls; the meter is permanently fixed.
end
function V.ResetPosition()
    if InCombatLockdown() then return end
    V.StopMoving(false); A.db.threatPosition = nil; V.Place()
end
local function bar(parent, w, h, point, x, y, reverse)
    local b = CreateFrame("StatusBar", nil, parent)
    b:SetSize(w,h); b:SetPoint(point,parent,point,x,y); b:EnableMouse(false)
    b:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    b:SetMinMaxValues(0,100); b:SetValue(0); b:SetReverseFill(reverse == true)
    return b
end
-- Native 0..1 clipping distinguishes zero capacity from positive capacity even
-- when maximum mana is restricted. Never read back the resulting fill/geometry.
local function manaTint(parent, region)
    local tint = CreateFrame("StatusBar",nil,parent)
    tint:SetAllPoints(region); tint:EnableMouse(false)
    tint:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    tint:SetStatusBarColor(0.08,0.19,0.32,1)
    tint:SetMinMaxValues(0,1); tint:SetValue(0)
    return tint
end
-- Native-only complement: the colored remainder is anchored from the native
-- fill edge to center. The driver is transparent, so no opaque cover is needed.
-- The right half uses native range 100..200. Neither requires Lua arithmetic.
local function nativeLane(row)
    local lane = CreateFrame("Frame",nil,row); lane:SetAllPoints(row); lane:EnableMouse(false)
    lane.mask = bar(lane,width/2,7,"TOPLEFT",0,0,false)
    lane.mask:SetStatusBarColor(0,0,0,0)
    lane.fill = lane:CreateTexture(nil,"BACKGROUND")
    lane.fill:SetPoint("TOPLEFT",lane.mask:GetStatusBarTexture(),"TOPRIGHT",0,0)
    lane.fill:SetPoint("BOTTOMRIGHT",lane.mask,"BOTTOMRIGHT",0,0)
    lane.mana = manaTint(lane.mask,lane.mask:GetStatusBarTexture())
    lane.right = bar(lane,width/2,7,"TOPRIGHT",0,0,false)
    lane.right:SetMinMaxValues(100,200)
    lane.notice = S.Text(lane.right,5); lane.notice:SetPoint("TOPRIGHT",-2,0)
    lane.notice:SetSize(21,7); lane.notice:SetJustifyH("RIGHT"); lane.notice:Hide()
    lane:SetAlpha(0)
    return lane
end
local function clearNative(row)
    for _,lane in ipairs(row.nativeLanes) do
        lane:SetAlpha(0); lane.mask:SetValue(100); lane.right:SetValue(100); lane.notice:SetText("")
    end
end
local function writeLane(lane, value, tanking)
    if tanking then lane.mask:SetValue(100) else lane.mask:SetValue(value) end
    lane.right:SetValue(value)
end
local function paintNative(lane, value, tanking)
    lane.notice:SetText("")
    if A.Access.Readable(value) then
        if type(value) ~= "number" or value ~= value or value < 0 or value == math.huge then
            lane.mask:SetValue(100); lane.right:SetValue(100); lane.notice:SetText("?"); return
        end
        if tanking and value == 0 then
            lane.mask:SetValue(100); lane.right:SetValue(100); lane.notice:SetText("-"); return
        end
    end
    -- A tank lead value is not a deficit measurement. In particular, an
    -- opaque zero must stay neutral. Only the non-tanking lane exposes left.
    local ok = pcall(writeLane, lane, value, tanking)
    if not ok then
        lane.mask:SetValue(100); lane.right:SetValue(100); lane.notice:SetText("?")
    end
end
-- Two native fills share one footprint. The timer never owns the health bar.
local function createStrip(row, overlay)
    local track = overlay:CreateTexture(nil,"OVERLAY")
    track:SetPoint("BOTTOMRIGHT",overlay,"BOTTOMRIGHT",0,0)
    track:SetSize(width/2, stripHeight + 1 / hudScale) -- Keep the 1 px separator above the fill.
    track:SetColorTexture(11/255,20/255,28/255,1)
    track:SetAlpha(0)
    row.stripTrack = track
    row.health = bar(overlay,width/2,stripHeight,"BOTTOMRIGHT",0,0)
    row.cast = bar(overlay,width/2,stripHeight,"BOTTOMRIGHT",0,0)
    row.health:SetStatusBarColor(163/255,230/255,244/255,1)
    row.cast:SetStatusBarColor(unpack(castColor))
    row.health:SetAlpha(0)
    row.cast:SetAlpha(0)
end

local function showStrip(row, mode)
    if row.stripMode == mode then return end
    row.stripMode = mode
    row.stripTrack:SetAlpha(mode and 1 or 0)
    row.health:SetAlpha(mode == "health" and 1 or 0)
    row.cast:SetAlpha(mode == "cast" and 1 or 0)
end

-- Keep restricted values in native sinks. No percentage math or color curve.
local function writeHealth(bar, unit)
    local maximum, current = UnitHealthMax(unit), UnitHealth(unit)
    if A.Access.Readable(maximum) and (type(maximum) ~= "number" or maximum <= 0) then return false end
    if A.Access.Readable(current) and type(current) ~= "number" then return false end
    bar:SetMinMaxValues(0,maximum)
    bar:SetValue(current)
    return true
end

function V.PaintStrip(row, checkSpell)
    local timed, active
    if checkSpell then timed, active = A.UnitAPI.PaintCast(row.cast, row.unit, castColor) end
    if timed then
        showStrip(row, "cast")
    else
        local ok, painted = pcall(writeHealth, row.health, row.unit)
        showStrip(row, ok and painted and "health" or nil)
    end
    return active
end

local function createRow(parent, index)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(width,7); row:SetPoint("TOPLEFT",V.root,"TOPLEFT",0,-header-(index-1)*rowHeight)
    row:EnableMouse(false)
    row.background=row:CreateTexture(nil,"BACKGROUND"); row.background:SetAllPoints(row)
    row.mana = manaTint(row,row)
    row.mana:SetFrameLevel(row:GetFrameLevel())
    -- Immutable half-bars meet at the center. Left fills toward the left edge.
    row.left = bar(row,width/2,7,"TOPLEFT",0,0,true)
    row.right = bar(row,width/2,7,"TOPRIGHT",0,0,false)
    row.nativeTank, row.nativeRaw = nativeLane(row), nativeLane(row)
    row.nativeLanes = {row.nativeTank,row.nativeRaw}
    local overlay = CreateFrame("Frame",nil,row); overlay:SetAllPoints(row); overlay:EnableMouse(false)
    local level = A.Access.Read(row.GetFrameLevel,row)
    if finite(level) then overlay:SetFrameLevel(level+5) end
    row.reference = overlay:CreateTexture(nil,"OVERLAY"); row.reference:SetSize(0.5,7)
    row.reference:SetPoint("TOPLEFT",row,"TOPLEFT",width/2,0); row.reference:SetColorTexture(0.83,0.87,0.85,0.25)
    createStrip(row, overlay)
    row.notice = S.Text(overlay,5); row.notice:SetPoint("TOPRIGHT",-2,0); row.notice:SetSize(21,7)
    row.notice:SetJustifyH("RIGHT"); row.notice:Hide()
    -- A chrome-gray base remains visible when the native target highlight is off.
    row.unselected = overlay:CreateTexture(nil,"OVERLAY")
    row.unselected:SetSize(3,7); row.unselected:SetPoint("TOPLEFT",row,"TOPRIGHT",1,0)
    row.unselected:SetColorTexture(0.48,0.51,0.55,1)
    row.selection = CreateFrame("Frame",nil,overlay); row.selection:SetAllPoints(row); row.selection:EnableMouse(false)
    local marker = row.selection:CreateTexture(nil,"OVERLAY")
    marker:SetSize(3,7); marker:SetPoint("TOPLEFT",row,"TOPRIGHT",1,0)
    marker:SetColorTexture(0.87,0.76,0.48,1)
    row.debuffs = {}
    for i=1,3 do
        local label=S.Text(overlay,5); label:SetSize(12,7)
        label:SetPoint("TOPLEFT",row,"TOPLEFT",width+6+(i-1)*12,0)
        label:SetJustifyH("LEFT"); row.debuffs[i]=label
    end
    row.demoIcons, row.demoFrames = {}, {}
    for i,id in ipairs({7386,6343,1160}) do
        local frame=overlay:CreateTexture(nil,"ARTWORK"); frame:SetSize(7,7)
        frame:SetPoint("TOPLEFT",row,"TOPLEFT",width+6+(i-1)*7.5,0)
        frame:SetColorTexture(0.06,0.075,0.1,0.94); frame:Hide(); row.demoFrames[i]=frame
        local icon=overlay:CreateTexture(nil,"OVERLAY"); icon:SetSize(6.2,6.2)
        icon:SetPoint("TOPLEFT",row,"TOPLEFT",width+6.4+(i-1)*7.5,-0.4)
        icon:SetTexCoord(0.07,0.93,0.07,0.93)
        local info=A.Access.Read(C_Spell and C_Spell.GetSpellInfo,id)
        local texture=type(info)=="table" and A.Access.Readable(info.iconID) and info.iconID or nil
        icon:SetTexture(texture or "Interface\\Icons\\INV_Misc_QuestionMark")
        icon:Hide(); row.demoIcons[i]=icon
    end
    row.demoCount=S.Text(overlay,5); row.demoCount:SetSize(7,7)
    local countFont=row.demoCount:GetFont(); row.demoCount:SetFont(countFont,5,"OUTLINE")
    row.demoCount:SetShadowColor(0,0,0,0.85); row.demoCount:SetShadowOffset(0.2,-0.2)
    row.demoCount:SetPoint("TOPLEFT",row,"TOPLEFT",width+6,0)
    row.demoCount:SetJustifyH("CENTER"); row.demoCount:SetJustifyV("MIDDLE"); row.demoCount:SetTextColor(1,1,1,1); row.demoCount:Hide()
    row:SetAlpha(0); row.selection:SetAlpha(0)
    return row
end
function V.Create()
    V.root = CreateFrame("Frame",nil,UIParent)
    V.root:SetScale(S.scale*1.1); V.root:SetSize(width + 42, MAX_ROWS * rowHeight - 0.5)
    V.root:SetMovable(false); V.root:SetClampedToScreen(true); V.root:EnableMouse(false)
    V.handle = CreateFrame("Button",nil,V.root); V.handle:EnableMouse(false)
    V.handle:SetPoint("TOPLEFT",0,0); V.handle:SetSize(width,header)
    V.title = S.CleanText(V.handle,5); V.title:SetAllPoints(); V.title:SetJustifyH("LEFT")
    V.title:SetText("Threat"); V.title:SetTextColor(unpack(S.muted))
    V.title:SetAlpha(0); V.handle:Hide()
    V.footer = S.CleanText(V.root,5); V.footer:SetPoint("BOTTOMLEFT",0,0); V.footer:SetTextColor(unpack(S.muted)); V.footer:SetAlpha(0)
    V.rows = {}
    for i = 1, MAX_ROWS do V.rows[i] = createRow(V.root, i) end
    V.Place(); V.Clear()
end
-- Independent implementation using Blizzard's documented native container API.
local debuffRanks = {
    {[7386]=true,[7405]=true,[8380]=true,[11596]=true,[11597]=true},
    {[6343]=true,[8198]=true,[8204]=true,[8205]=true,[11580]=true,[11581]=true},
    {[1160]=true,[6190]=true,[11554]=true,[11555]=true,[11556]=true},
}
function V.PrepareDebuffs()
    if InCombatLockdown() then return end
    local info=A.Access.Read(C_XMLUtil and C_XMLUtil.GetTemplateInfo,"CustomAuraContainerTemplate")
    if type(info)~="table" or not A.Access.Readable(info.type) or info.type~="AuraContainer" then return end
    for _,row in ipairs(V.rows) do
        if not row.debuffContainers then
            row.debuffContainers={}
            for i,ids in ipairs(debuffRanks) do
                local index=i
                local container=CreateFrame("AuraContainer",nil,row,"CustomAuraContainerTemplate")
                local level=A.Access.Read(row.GetFrameLevel,row)
                if finite(level) then container:SetFrameLevel(level+10) end
                container:SetSize(7,7); container:SetPoint("TOPLEFT",row,"TOPLEFT",width+6+(i-1)*7.5,0)
                container:AddAuraGroup("own","HARMFUL|PLAYER",{
                    maxFrameCount=1, candidateFilters={includeSpellIDs=ids},
                    layout={elementWidth=7,elementHeight=7,elementSpacing=0},
                    initializeFrame=function(button)
                        button:SetSize(7,7); button:SetCancelAuraButtons(nil)
                        button:SetTooltipAnchorPoint("ANCHOR_RIGHT")
                        S.Background(button)
                        local icon=button:CreateTexture(nil,"ARTWORK"); icon:SetSize(6.2,6.2)
                        icon:SetPoint("TOPLEFT",0.4,-0.4); icon:SetTexCoord(0.07,0.93,0.07,0.93)
                        button:SetIcon(icon)
                        if index==1 then
                            local count=S.Text(button,5); count:SetPoint("TOPLEFT",0,0); count:SetSize(7,7)
                            local font=count:GetFont(); count:SetFont(font,5,"OUTLINE")
                            count:SetJustifyH("CENTER"); count:SetJustifyV("MIDDLE"); count:SetTextColor(1,1,1,1)
                            count:SetShadowColor(0,0,0,0.85); count:SetShadowOffset(0.2,-0.2)
                            button:SetApplicationCount(count)
                        end
                    end,
                })
                container:SetEnabled(false)
                row.debuffContainers[i]=container
            end
        end
    end
end
function V.ClearRow(row)
    if row.cleared and not row.debuffUnit then return end
    if row.unit then row:UnregisterAllEvents() end
    row.stripPending, row.stripRetry, row.stripEventsIncomplete = nil, nil, nil
    -- The next binding paints before showing. Cleanup must work even when
    -- the previous unit's native bar rejected a write.
    showStrip(row, nil)
    for _,container in ipairs(row.debuffContainers or {}) do container:SetEnabled(false) end
    row.debuffUnit = nil
    row.eraIcons = nil
    row.cleared = true
    for _,label in ipairs(row.debuffs) do label:SetText(""); label:Hide() end
    for _,icon in ipairs(row.demoIcons) do icon:Hide() end
    for _,frame in ipairs(row.demoFrames) do frame:Hide() end
    row.demoCount:Hide()
    clearNative(row)
    row.relativeMode = nil
    row.lastNotice, row.targetChecked = nil, nil
    row:SetAlpha(0)
    row.notice:SetText("")
    row.left:SetValue(0); row.right:SetValue(0)
    row.selection:SetAlpha(0)
    V.PaintManaBackground(row, false)
    row.unit = nil
end
function V.Clear()
    for _,row in ipairs(V.rows) do V.ClearRow(row) end
    V.footer:SetText("")
    V.footerText = nil
end

-- Cache only whether the comparison succeeded. The result can be opaque.
function V.UpdateTargetMarker(row)
    local ok, same = pcall(UnitIsUnit, row.unit, "target")
    if not ok then row.selection:SetAlpha(0) end
    row.targetChecked = ok and V.BooleanAlpha(row.selection, same, 1, 0)
end

function V.UpdateFooter(visible, waiting, targetsKnown)
    local text = ""
    if not targetsKnown then
        text = "Target match unknown"
    elseif visible == 0 then
        text = InCombatLockdown() and "No tracked enemies - show nameplates" or "Idle - no tracked enemies"
    elseif waiting > 0 then
        text = "+" .. waiting .. " more"
    end
    if V.footerText ~= text then
        V.footer:SetText(text)
        V.footerText = text
    end
end

function V.PaintWarning(row, warning, unavailable)
    warning = warnings[warning] and warning or "unknown"
    local info = warnings[warning]
    if row.warning ~= warning then
        row.warning = warning
        row.left:SetStatusBarColor(info[2],info[3],info[4],1)
        row.right:SetStatusBarColor(info[2],info[3],info[4],1)
        for _,lane in ipairs(row.nativeLanes) do
            lane.fill:SetColorTexture(info[2],info[3],info[4],1)
            lane.right:SetStatusBarColor(info[2],info[3],info[4],1)
        end
        row.notice:SetTextColor(info[2],info[3],info[4],1)
    end
    local notice = warning == "noAggro" and "LOST" or unavailable or (warning == "unknown" and "?" or "")
    if row.lastNotice ~= notice then
        row.notice:SetText(notice)
        row.lastNotice = notice
    end
end
function V.PaintCentered(row, percentage)
    -- Public-only transform. Never subtract/compare a restricted percentage.
    if not A.Access.Readable(percentage) or type(percentage) ~= "number"
        or percentage ~= percentage or percentage < 0 or percentage == math.huge then
        row.left:SetValue(0); row.right:SetValue(0); return false
    end
    local delta = percentage-100
    row.left:SetValue(math.min(100,math.max(0,-delta)))
    row.right:SetValue(math.min(100,math.max(0,delta)))
    return true
end
local function relativeMode(row, mode)
    if row.relativeMode == mode then return end
    clearNative(row); row.left:SetValue(0); row.right:SetValue(0)
    row.relativeMode = mode
end
function V.PaintRelative(row, unit, ok, tanking, rawPercentage)
    if not ok then relativeMode(row,"none"); return "?" end
    if not A.Access.Readable(tanking) then
        relativeMode(row,"dual")
        local leadOK, lead = pcall(UnitThreatPercentageOfLead,"player",unit)
        if not leadOK then lead = nil end
        paintNative(row.nativeTank,lead,true)
        paintNative(row.nativeRaw,rawPercentage,false)
        local tankOK = V.BooleanAlpha(row.nativeTank,tanking,1,0)
        local rawOK = V.BooleanAlpha(row.nativeRaw,tanking,0,1)
        if not tankOK or not rawOK then clearNative(row); return "?" end
        return
    end
    if type(tanking) ~= "boolean" then relativeMode(row,"none"); return "?" end
    local percentage = rawPercentage
    if tanking then
        local leadOK, value = pcall(UnitThreatPercentageOfLead,"player",unit)
        if not leadOK then relativeMode(row,"none"); return "?" end
        percentage = value
    end
    if not A.Access.Readable(percentage) then
        relativeMode(row,tanking and "tank" or "raw")
        local lane = tanking and row.nativeTank or row.nativeRaw
        paintNative(lane,percentage,tanking); lane:SetAlpha(1)
        return
    end
    relativeMode(row,"public")
    if tanking and percentage == 0 then V.PaintCentered(row,100); return "-" end
    if tanking and type(percentage) == "number" and percentage >= 0 and percentage < 100 then
        -- Valid low lead readings can shrink to center, never assert a deficit.
        percentage = 100
    end
    if not V.PaintCentered(row,percentage) then return "?" end
end
function V.PaintManaBackground(row, mana, native)
    local r,g,b=0.10,0.12,0.15
    if mana then r,g,b=0.08,0.19,0.32 end
    if row.manaColor ~= mana then
        row.manaColor = mana
        row.background:SetColorTexture(r,g,b,mana and 1 or 0)
    end
    if row.manaNative and not native then
        row.mana:SetValue(0); row.nativeTank.mana:SetValue(0); row.nativeRaw.mana:SetValue(0)
    end
    row.manaNative = native == true
end
local function writeMana(row, maximum)
    row.mana:SetValue(maximum)
    row.nativeTank.mana:SetValue(maximum)
    row.nativeRaw.mana:SetValue(maximum)
end
function V.PaintIdentity(row, unit)
    local kind = A.Access.Read(UnitPowerType,unit)
    if kind == 0 then
        local ok, maximum = pcall(UnitPowerMax,unit,0)
        if not ok then V.PaintManaBackground(row,false); return end
        if A.Access.Readable(maximum) then
            V.PaintManaBackground(row,type(maximum) == "number" and maximum > 0 and maximum < math.huge)
            return
        end
        -- Restricted maximum goes straight to native bars, including masks
        -- anchored to the native threat fill. No Lua numeric inspection.
        V.PaintManaBackground(row,false,true)
        local painted = pcall(writeMana, row, maximum)
        if not painted then V.PaintManaBackground(row,false) end
    else V.PaintManaBackground(row,false) end
end
function V.Paint(row, unit, warning, ok, tanking, rawPercentage, threatOnly)
    if row.unit ~= unit then
        row.cleared = false
        row.unit = unit
        row:SetAlpha(1)
    end
    if not threatOnly then V.PaintIdentity(row, unit) end
    A.ThreatModel.PaintDebuffs(row, unit)
    local unavailable = V.PaintRelative(row, unit, ok, tanking, rawPercentage)
    V.PaintWarning(row, warning, unavailable)
end
local demoRows = {
    {health=86, warning="lead", threat=182},
    {health=82, mana=true}, -- Animated threat and cast.
    {health=68, warning="weak", threat=112},
    {health=92, warning="noLead", threat=100, mana=true},
    {health=34, warning="noAggro", threat=70},
    {health=47, warning="unknown"},
    {health=21, warning="lead", notice="-"},
    {health=77, warning="lead", threat=145, mana=true, selected=true},
}
local demoLabels = {"S", "T", "D"}

local function prepareDemo()
    for i, sample in ipairs(demoRows) do
        local row = V.rows[i]
        V.ClearRow(row)
        row.cleared = false
        row:SetAlpha(1)
        row.health:SetMinMaxValues(0, 100)
        row.cast:SetMinMaxValues(0, 100)
        row.cast:SetValue(0)
        if sample.warning then
            V.PaintWarning(row, sample.warning, sample.notice)
            V.PaintCentered(row, sample.threat)
        end
        if sample.mana then V.PaintManaBackground(row, true) end
        row.selection:SetAlpha(sample.selected and 1 or 0)
        row.demoCount:SetText(i <= 5 and tostring(i) or "")
        row.demoCount:Show()
        for j, label in ipairs(row.debuffs) do
            local active = i ~= 6 and ((j == 1 and i <= 5) or (i+j)%3 ~= 0)
            row.demoIcons[j]:SetShown(active)
            row.demoFrames[j]:SetShown(active)
            label:SetText(demoLabels[j])
        end
    end
    V.footer:SetText("DEMO")
end

local function animateDemoThreat(row, time)
    local phase = (time % 24) / 12
    local depth = phase <= 1 and phase or 2 - phase
    depth = depth * depth * (3 - 2 * depth)
    local percentage = 180 - 110 * depth
    local warning = "lead"
    if percentage < 85 then warning = "noAggro"
    elseif percentage < 100 then warning = "noLead"
    elseif percentage < 125 then warning = "weak" end
    V.PaintWarning(row, warning)
    if warning ~= "noAggro" then percentage = math.max(100, percentage) end
    V.PaintCentered(row, percentage)
end

function V.PaintDemo(time)
    if time == 0 then prepareDemo() end
    animateDemoThreat(V.rows[2], time)
    local t = time % 12
    for i, sample in ipairs(demoRows) do
        local row = V.rows[i]
        if i == 2 and t >= 1 and t < 4 then
            row.cast:SetValue((t-1)*100/3)
            showStrip(row, "cast")
        elseif i == 4 and t >= 2 and t < 6 then
            row.cast:SetValue((6-t)*25)
            showStrip(row, "cast")
        else
            row.health:SetValue(sample.health * (1-t/20))
            showStrip(row, "health")
        end
    end
end
