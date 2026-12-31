local Mock = dofile("tests/mock.lua")
local originalCreatureType = UnitCreatureType
local function setup(saved, useDefaults)
    if saved == nil and not useDefaults then saved = {version=3,threatEnabled=true} end
    local m = Mock.New()
    m.typeReads = 0
    UnitCreatureType = function(unit)
        m.typeReads = m.typeReads + 1
        if m.typeError then error("unavailable") end
        return m.typeName, m.units[unit].typeID
    end
    m.threatReads, m.leadReads, m.pairReads = 0, 0, 0
    UnitDetailedThreatSituation = function(player, unit)
        assert(player == "player"); m.threatReads = m.threatReads + 1
        if m.threatError then error("unavailable") end
        local data = m.units[unit]
        if data then return data.tanking, data.threatStatus, data.percent, data.percent, data.amount end
    end
    UnitThreatLeadSituation = function(player, unit)
        assert(player == "player"); m.leadReads = m.leadReads + 1
        if m.leadError then error("unavailable") end
        return m.units[unit] and m.units[unit].lead
    end
    UnitThreatPercentageOfLead = function(player, unit)
        assert(player == "player")
        return m.units[unit] and m.units[unit].leadPercent
    end
    GetRaidTargetIndex = function(unit) return m.units[unit] and m.units[unit].marker end
    UnitIsUnit = function(first, second)
        m.pairReads = m.pairReads + 1
        if m.matchError then error("incomparable") end
        if m.secretMatch then return m.secretMatch end
        return m.units[first] ~= nil and m.units[first] == m.units[second]
    end
    C_NamePlate = {GetNamePlates=function() return m.plates or {} end}
    local a=m.Load(); ApogeeHealsDB=saved
    m.Event("ADDON_LOADED", "ApogeeHeals"); m.Flush()
    function m.Mob(index, tanking, status, lead, typeID)
        local token = "nameplate" .. index
        m.units[token] = {name="Mob " .. index, typeID=typeID, hostile=true, tanking=tanking, threatStatus=status,
            lead=lead, leadPercent=150, health=50, maxHealth=100, power=0, maxPower=0, kind=0, auras={}}
        m.Event("NAME_PLATE_UNIT_ADDED", token); return token
    end
    function m.Target(token)
        m.units.target = token and m.units[token] or nil
        m.Event("PLAYER_TARGET_CHANGED"); m.Flush()
    end
    return m,a,a.Threat,a.ThreatView
end
local m,a,r,v=setup()
local unit=m.Mob(1,true,3,0)
local row=v.rows[1]
assert(#v.rows==8 and v.gates==nil and not row.protected and next(row.attributes)==nil)
assert(row.left.reverseFill and not row.right.reverseFill and row.left.width==row.right.width)
assert(row.left.height==7 and row.height==7)
assert(row.stripTrack.width==row.right.width and math.abs(row.stripTrack.height*v.root.scale-5)<0.01)
for _,strip in ipairs({row.health,row.cast}) do
    assert(strip.width==row.right.width and math.abs(strip.height*v.root.scale-4)<0.01)
    assert(strip.point[1]=="BOTTOMRIGHT" and not strip.reverseFill and not strip.mouse)
    assert(not strip.scripts.OnUpdate)
end
assert(row.right.value==50 and row.left.value==0 and row.notice.text=="")
for _,case in ipairs({{0,100,0},{70,30,0},{95,5,0},{100,0,0},{112,0,12},{150,0,50},{250,0,100}}) do
    assert(v.PaintCentered(row,case[1])); assert(row.left.value==case[2] and row.right.value==case[3])
end
local leftPoint,rightPoint=row.left.point,row.right.point
m.combat=true
for _,percent in ipairs({75,100,160}) do
    m.units[unit].leadPercent=percent; r.Refresh()
    assert(row.left.point==leftPoint and row.right.point==rightPoint)
end
m.units[unit].lead=3; m.units[unit].leadPercent=95; r.Refresh()
assert(r.model.entries[unit].warning=="noLead" and row.left.value==0 and row.notice.text=="")
m.units[unit].tanking=false; m.units[unit].percent=70; r.Refresh()
assert(r.model.entries[unit].warning=="noAggro" and row.notice.text=="LOST" and row.left.value==30)
m.units[unit].lead=0; r.Refresh(); assert(row.notice.text=="LOST")
m.units[unit].tanking=true; m.units[unit].leadPercent=0; r.Refresh()
assert(row.notice.text=="-" and row.left.value==0 and row.right.value==0)
-- Owner solo capture: tanking=true, status=3, scaled=100, raw=255,
-- threat=1299, lead warning=0, lead percentage=0 must never become a deficit.
m.units[unit].percent=255; m.units[unit].amount=1299; r.Refresh()
assert(row.left.value==0 and row.right.value==0 and row.notice.text=="-")
local opaque=m.Secret(); m.units[unit].leadPercent=opaque; r.Refresh()
assert(row.notice.text=="" and row.left.value==0 and row.right.value==0)
assert(row.nativeTank.alpha==1 and row.nativeTank.mask.value==100
    and rawequal(row.nativeTank.right.value,opaque) and row.nativeRaw.alpha==0)
m.units[unit].leadPercent=150; m.units[unit].tanking=opaque; r.Refresh()
assert(row.notice.text=="?" and row.left.value==0 and row.right.value==0)
local nativeAlphas={m.Secret(),m.Secret()}
C_CurveUtil.EvaluateColorValueFromBoolean=function(value,yes,no)
    assert(rawequal(value,opaque))
    return yes==1 and nativeAlphas[1] or nativeAlphas[2]
end
m.units[unit].percent=70; r.Refresh()
assert(row.notice.text=="" and rawequal(row.nativeTank.alpha,nativeAlphas[1])
    and rawequal(row.nativeRaw.alpha,nativeAlphas[2]))
assert(row.nativeTank.mask.value==100 and row.nativeTank.right.value==150)
assert(row.nativeRaw.mask.value==70 and row.nativeRaw.right.value==70)
assert(row.nativeTank.mask.min==0 and row.nativeTank.mask.max==100)
assert(row.nativeTank.right.min==100 and row.nativeTank.right.max==200)
assert(not row.nativeTank.mask.reverseFill and row.nativeTank.mask.color[4]==0)
assert(row.nativeTank.fill.point[1]=="BOTTOMRIGHT" and row.nativeTank.fill.point[2]==row.nativeTank.mask)
-- Missing data blanks only its own native lane; never reuse stale fill.
m.units[unit].leadPercent=nil; r.Refresh()
assert(row.nativeTank.notice.text=="?" and row.nativeTank.mask.value==100
    and row.nativeTank.right.value==100 and row.nativeRaw.mask.value==70)
m.units[unit].tanking=true; m.units[unit].leadPercent=150; r.Refresh()
assert(row.nativeTank.alpha==0 and row.nativeRaw.alpha==0 and row.right.value==50)
C_CurveUtil.EvaluateColorValueFromBoolean=nil
for _,bad in ipairs({-1,math.huge,0/0,"150",false}) do
    m.units[unit].leadPercent=bad; r.Refresh(); assert(row.notice.text=="?" and row.right.value==0)
end
m.units[unit].leadPercent=nil; r.Refresh(); assert(row.notice.text=="?")
UnitThreatPercentageOfLead=nil; r.Refresh(); assert(row.notice.text=="?")
assert(a.ThreatModel.Classify(0,true,3)=="lead")
assert(a.ThreatModel.Classify(1,true,3)=="weak" and a.ThreatModel.Classify(2,true,3)=="weak")
assert(a.ThreatModel.Classify(3,true,3)=="noLead" and a.ThreatModel.Classify(3,false,0)=="noAggro")
assert(a.ThreatModel.Classify(opaque,true,3)=="unknown")
print("PASS centered threat: both directions, empty equality, capped ends, independent aggro loss and guarded restricted arithmetic")

m,a,r,v=setup(); unit=m.Mob(1,true,3,0); row=v.rows[1]
assert(row.health.alpha==1 and row.health.value==50 and row.cast.alpha==0 and row.background.color[4]==0)
m.units[unit].maxPower=200; m.units[unit].level=20; r.Refresh()
assert(row.background.color[3]==0.32 and row.background.color[4]==1 and row.level==nil and row.name==nil)
assert(row.nativeTank.mask.color[4]==0 and row.nativeRaw.mask.color[4]==0 and row.rail==nil)
m.units[unit].kind=1; r.Refresh(); assert(row.background.color[4]==0)
m.units[unit].kind=0; m.units[unit].maxPower=m.Secret(); m.combat=true; r.Refresh()
assert(row.background.color[1]==0.10)
for _,tint in ipairs({row.mana,row.nativeTank.mana,row.nativeRaw.mana}) do
    assert(rawequal(tint.value,m.units[unit].maxPower) and tint.min==0 and tint.max==1)
    assert(tint.color[3]==0.32)
end
assert(row.mana.level==row:GetFrameLevel())
assert(row.nativeTank.mana.allPoints==row.nativeTank.mask:GetStatusBarTexture())
assert(row.nativeRaw.mana.allPoints==row.nativeRaw.mask:GetStatusBarTexture())
m.units[unit].maxPower=0; r.Refresh()
assert(row.background.color[1]==0.10 and row.mana.value==0 and row.nativeRaw.mana.value==0)
m.units[unit].maxPower=m.Secret(); r.Refresh()
m.units[unit].kind=1; r.Refresh()
assert(row.mana.value==0 and row.nativeTank.mana.value==0 and row.nativeRaw.mana.value==0)
m.units[unit].kind=0; r.Refresh()
local originalMax=UnitPowerMax
UnitPowerMax=function() error("unavailable") end; r.Refresh()
assert(row.mana.value==0 and row.background.color[1]==0.10)
UnitPowerMax=originalMax; r.Refresh()
local originalSet=row.nativeRaw.mana.SetValue
row.nativeRaw.mana.SetValue=function(self,value)
    if not a.Access.Readable(value) then error("sink unavailable") end
    originalSet(self,value)
end
r.Refresh(); assert(row.mana.value==0 and row.nativeTank.mana.value==0)
row.nativeRaw.mana.SetValue=originalSet; r.Refresh()
m.Event("NAME_PLATE_UNIT_REMOVED",unit)
assert(row.mana.value==0 and row.nativeTank.mana.value==0 and row.nativeRaw.mana.value==0)
assert(row.left.value==0 and row.right.value==0 and row.name==nil and row.level==nil)
assert(row.health.alpha==0 and row.cast.alpha==0)
print("PASS compact threat rows, mana-type background and stale-data cleanup")

-- The shared strip follows a visible plate independently of the threat read queue.
do
    local m,_,r,v=setup()
    local healthReads,castReads=0,0
    local getHealth=UnitHealth
    UnitHealth=function(u) healthReads=healthReads+1; return getHealth(u) end
    UnitCastingInfo=function(u)
        castReads=castReads+1
        if m.units[u].casting then return m.Secret(),nil,nil,nil,nil,nil,nil,nil,nil,101 end
    end
    UnitChannelInfo=function(u) if m.units[u].channeling then return "Channel" end end
    UnitCastingDuration=function(u) return m.units[u].duration end
    UnitChannelDuration=UnitCastingDuration
    local function tick(seconds) r.frame.scripts.OnUpdate(r.frame,seconds or 0.001) end
    for i=1,9 do m.Mob(i,true,3,0,7) end
    m.Mob(10,true,3,0,11)
    local first,second=v.rows[1],v.rows[2]
    local u,w=first.unit,second.unit
    local caster,channeler=m.units[u],m.units[w]
    local reads=m.threatReads
    m.combat=true
    for _,token in ipairs({"nameplate9","nameplate10"}) do
        m.Event("UNIT_HEALTH",token); m.Event("UNIT_SPELLCAST_START",token)
    end
    tick()
    assert(healthReads==8 and castReads==8 and m.threatReads==reads)
    caster.health,caster.maxHealth=m.Secret(),m.Secret()
    for i=1,25 do m.Event("UNIT_HEALTH",u); m.Event("UNIT_MAXHEALTH",u) end
    tick()
    assert(healthReads==9 and castReads==8 and rawequal(first.health.value,caster.health)
        and rawequal(first.health.max,caster.maxHealth))
    assert(first.health.color[1]==163/255 and first.health.color[2]==230/255 and first.health.color[3]==244/255)

    caster.casting,caster.duration=true,m.Secret()
    channeler.channeling,channeler.duration=true,m.Secret()
    for i=1,25 do m.Event("UNIT_SPELLCAST_START",u,m.Secret()); m.Event("UNIT_SPELLCAST_CHANNEL_START",w) end
    tick()
    assert(castReads==10 and first.cast.alpha==1 and first.health.alpha==0 and second.cast.alpha==1 and second.health.alpha==0)
    assert(first.cast.color[1]==1 and first.cast.color[2]==180/255 and first.cast.color[3]==70/255)
    assert(first.cast.direction==Enum.StatusBarTimerDirection.ElapsedTime and rawequal(first.cast.duration,caster.duration))
    assert(second.cast.direction==Enum.StatusBarTimerDirection.RemainingTime and rawequal(second.cast.duration,channeler.duration))
    caster.health,caster.maxHealth=52,100
    local before=healthReads
    m.Event("UNIT_HEALTH",u); tick()
    assert(first.cast.alpha==1 and healthReads==before)
    caster.duration=m.Secret()
    m.Event("UNIT_SPELLCAST_DELAYED",u); tick()
    assert(rawequal(first.cast.duration,caster.duration))
    caster.casting=false
    m.Event("UNIT_SPELLCAST_INTERRUPTED",u); tick()
    assert(first.cast.alpha==0 and first.health.alpha==1 and first.health.value==52 and first.health.max==100)
    assert(second.cast.alpha==1 and first.right.value==50 and m.threatReads==reads)
    channeler.duration=m.Secret()
    m.Event("UNIT_SPELLCAST_CHANNEL_UPDATE",w); m.Event("UNIT_SPELLCAST_STOP",w,"older spell"); tick()
    assert(second.cast.alpha==1 and rawequal(second.cast.duration,channeler.duration))
    channeler.channeling=false; channeler.health=33
    m.Event("UNIT_SPELLCAST_CHANNEL_STOP",w); tick()
    assert(second.cast.alpha==0 and second.health.alpha==1 and second.health.value==33)

    -- Missing timing keeps current health. If neither display can be drawn, hide both.
    caster.casting,caster.duration=true,nil
    m.Event("UNIT_SPELLCAST_START",u); tick()
    assert(first.cast.alpha==0 and first.health.alpha==1 and first.health.value==52)
    caster.duration=m.Secret()
    for i=1,7 do m.Event("UNIT_HEALTH",u); tick(0.1) end
    assert(first.cast.alpha==1 and rawequal(first.cast.duration,caster.duration))
    reads=m.threatReads
    m.timerError=true; caster.health=nil
    m.Event("UNIT_HEALTH",u); m.Event("UNIT_SPELLCAST_DELAYED",u); tick()
    assert(first.cast.alpha==0 and first.health.alpha==0 and first.right.value==50 and m.threatReads==reads)
    m.timerError=false
    -- Only missing data and active casts need recovery after missed events.
    caster.casting=false; caster.health=41
    tick(0.6)
    assert(first.health.alpha==1 and first.health.value==41)
    caster.casting=true; m.Event("UNIT_SPELLCAST_START",u); tick()
    assert(first.cast.alpha==1 and first.health.alpha==0)
    caster.casting=false; caster.health=29
    tick(0.6)
    assert(first.cast.alpha==0 and first.health.alpha==1 and first.health.value==29)
    local lastHealth,lastCast=healthReads,castReads
    for i=1,10 do tick(0.1) end
    assert(healthReads==lastHealth and castReads==lastCast)

    -- Promotion seeds a spell already in progress. Reuse drops the previous binding and queued work.
    m.units.nameplate9.casting,m.units.nameplate9.duration=true,m.Secret()
    m.Event("NAME_PLATE_UNIT_REMOVED",u)
    assert(first.unit=="nameplate9" and first.cast.alpha==1 and rawequal(first.cast.duration,m.units.nameplate9.duration))
    m.Event("UNIT_SPELLCAST_STOP","nameplate9")
    m.Mob(9,true,3,0,7)
    before=castReads
    tick()
    assert(first.cast.alpha==0 and first.health.alpha==1 and first.health.value==50 and castReads==before)

    -- If a spell subscription fails, ongoing health events cannot starve recovery.
    local register=first.RegisterUnitEvent
    first.RegisterUnitEvent=function(self,event,token)
        if event=="UNIT_SPELLCAST_START" then return false end
        if event=="UNIT_SPELLCAST_FAILED_QUIET" then error("unsupported") end
        return register(self,event,token)
    end
    m.Mob(9,true,3,0,7)
    assert(first.events.UNIT_SPELLCAST_CHANNEL_START=="nameplate9")
    m.units.nameplate9.channeling,m.units.nameplate9.duration=true,m.Secret()
    m.Event("UNIT_SPELLCAST_CHANNEL_START","nameplate9"); tick()
    assert(first.cast.alpha==1 and first.cast.direction==Enum.StatusBarTimerDirection.RemainingTime)
    m.units.nameplate9.channeling=false
    m.Event("UNIT_SPELLCAST_CHANNEL_STOP","nameplate9"); tick()
    assert(first.health.alpha==1)
    m.units.nameplate9.casting,m.units.nameplate9.duration=true,m.Secret()
    for i=1,7 do m.Event("UNIT_HEALTH","nameplate9"); tick(0.1) end
    assert(first.cast.alpha==1 and first.health.alpha==0)
    m.combat=false
    r.SetEnabled(false)
    for _,slot in ipairs(v.rows) do
        assert(slot.health.alpha==0 and slot.cast.alpha==0 and not next(slot.events))
    end
    print("PASS threat strip: per-unit bursts, independent spells, fresh health, fallback, promotion and reuse")
end

-- A spell start may precede its first usable lookup. Only that row needs a second look.
do
    local m,_,r,v=setup()
    local function tick(seconds) r.frame.scripts.OnUpdate(r.frame,seconds or 0.001) end
    local reads,casting,channeling=0,false,false
    local duration=m.Secret()
    UnitCastingInfo=function()
        reads=reads+1
        if casting then return m.Secret(),nil,nil,nil,nil,false end -- No optional cast-bar ID.
    end
    UnitChannelInfo=function()
        if channeling then return m.Secret(),nil,nil,nil,nil,false end
    end
    UnitCastingDuration=function() return duration end
    UnitChannelDuration=UnitCastingDuration
    local u=m.Mob(1,true,3,0,7)
    local row=v.rows[1]
    m.Event("UNIT_SPELLCAST_START",u)
    m.Event("UNIT_SPELLCAST_STOP",u,"old cast")
    tick()
    assert(row.health.alpha==1)
    casting=true
    m.Event("UNIT_HEALTH",u); tick(0.11)
    assert(row.cast.alpha==1 and row.cast.direction==Enum.StatusBarTimerDirection.ElapsedTime)
    casting=false
    m.Event("UNIT_SPELLCAST_CHANNEL_START",u); tick()
    assert(row.health.alpha==1)
    channeling=true
    tick(0.11)
    assert(row.cast.alpha==1 and row.cast.direction==Enum.StatusBarTimerDirection.RemainingTime)

    channeling=false
    m.Event("UNIT_SPELLCAST_START",u); tick()
    local before=reads
    for i=1,12 do tick(0.11) end
    assert(reads==before+1 and row.health.alpha==1)

    -- Releasing a broken display must still free the row and its unit events.
    row.health.SetValue=function() error("health sink unavailable") end
    m.Event("UNIT_HEALTH",u); tick()
    assert(row.health.alpha==0 and row.cast.alpha==0)
    m.Event("NAME_PLATE_UNIT_REMOVED",u)
    assert(not row.unit and not next(row.events) and not row.stripRetry)
    print("PASS threat strip: late start, optional cast IDs, bounded recovery and failed health display cleanup")
end

m,a,r,v=setup()
for i=1,10 do m.Mob(i,true,3,0) end
for i=1,8 do assert(r.model.slots[i]=="nameplate"..i) end
assert(v.footer.text=="+2 more")
local slots={unpack(r.model.slots)}
m.combat=true
for i=1,8 do
    m.Target("nameplate"..i)
    assert(v.rows[i].selection.alpha==1)
    for j=1,8 do assert(r.model.slots[j]==slots[j] and v.rows[j].unit==slots[j]) end
end
m.Target("nameplate9")
assert(v.rows[8].unit=="nameplate8" and v.rows[8].selection.alpha==0 and v.footer.text=="+2 more")
m.units.nameplate4.lead=3; r.Refresh()
for i=1,8 do assert(r.model.slots[i]==slots[i]) end
m.Event("NAME_PLATE_UNIT_REMOVED","nameplate3")
assert(r.model.entries.nameplate3==nil and r.model.slots[3]=="nameplate9")
assert(v.rows[3].selection.alpha==1 and r.model.slots[4]=="nameplate4")
m.units.nameplate3={name="Replacement",hostile=true,tanking=false,threatStatus=0,lead=3}
m.Event("NAME_PLATE_UNIT_ADDED","nameplate3")
assert(r.model.entries.nameplate3.warning=="noAggro" and r.model.entries.nameplate3.order==11)
print("PASS eight stable slots; selection never creates or moves rows; overflow fills only vacated slots")

m,a,r,v=setup()
unit=m.Mob(1,true,3,0); m.combat=true; m.Target(unit)
m.units[unit].name=m.Secret(); r.Refresh()
assert(v.rows[1].name==nil and v.rows[1].level==nil)
m.secretMatch=m.Secret()
local calls=0
C_CurveUtil.EvaluateColorValueFromBoolean=function(value,yes,no)
    assert(rawequal(value,m.secretMatch)); calls=calls+1
    return m.Secret() -- Engine boundary only; alpha sink accepts the opaque result.
end
r.Refresh()
assert(calls==1 and issecretvalue(v.rows[1].selection.alpha))
assert(r.model.slots[1]==unit and not issecretvalue(r.model.entries[unit].warning))
C_CurveUtil.EvaluateColorValueFromBoolean=nil
r.Refresh(); assert(v.rows[1].selection.alpha==0 and v.rows[8].alpha==0 and v.footer.text=="Target match unknown")
m.secretMatch=nil; m.matchError=true; r.Refresh()
assert(v.rows[1].selection.alpha==0 and v.rows[8].alpha==0)
m.matchError=nil; r.Refresh(); assert(v.rows[1].selection.alpha==1 and v.rows[1].alpha==1)
print("PASS nameless rows and native secret target comparisons; unknown identity never guesses a target")

m,a,r,v=setup()
unit=m.Mob(1,true,3,0)
local anchors={}
for i,row in ipairs(v.rows) do anchors[i]=row.point end
assert(not v.root.movable and not v.handle.mouse and not v.handle.scripts.OnDragStart)
m.combat=true; m.Event("PLAYER_REGEN_DISABLED")
assert(not v.moving and not v.root.moving)
assert(not v.moving and v.title.alpha==0 and v.footer.alpha==0)
r.SetEnabled(false); assert(a.db.threatEnabled==true)
local reads=m.threatReads; r.frame.scripts.OnUpdate(r.frame,0.09); assert(m.threatReads==reads)
r.frame.scripts.OnUpdate(r.frame,0.011); assert(m.threatReads==reads+1)
for i,row in ipairs(v.rows) do assert(row.point==anchors[i] and next(row.attributes)==nil) end
m.Event("PLAYER_LEAVING_WORLD")
assert(next(r.model.entries)==nil and r.frame.scripts.OnUpdate==nil and not v.root.shown)
reads=m.threatReads; m.Event("UNIT_THREAT_LIST_UPDATE",unit); assert(m.threatReads==reads)
m.combat=false
m.plates={{IsForbidden=function() return false end, GetUnit=function() return unit end},
    {IsForbidden=function() return true end, GetUnit=function() error("forbidden read") end}}
m.Event("PLAYER_ENTERING_WORLD"); m.Flush()
assert(v.root.shown and v.rows[1].unit=="nameplate1" and r.frame.scripts.OnUpdate)
r.SetEnabled(false); assert(not v.root.shown and r.frame.scripts.OnUpdate==nil and next(r.model.entries)==nil)
reads=m.threatReads; m.Event("NAME_PLATE_UNIT_ADDED",unit); assert(m.threatReads==reads)
r.SetEnabled(true); assert(v.root.shown and r.model.slots[1]==unit)
a.db.threatPosition={x=-380,y=330}
v.Place(); assert(v.root.point[1]=="TOPLEFT" and v.root.point[4]==-42 and v.root.point[5]==3.5)
local saved=a.db
m,a,r,v=setup(saved); assert(v.root.point[4]==-42 and v.root.point[5]==3.5)
a.Settings.ResetPositions(); assert(a.db.threatPosition==nil and v.root.point[4]==-42)
r.SetEnabled(false); a.ResetCharacter(); assert(a.db.threatEnabled==nil and not v.root.shown)
assert(a.Settings.threat.checked==false and r.frame.scripts.OnUpdate==nil)
local clean=a.Storage.Open({version=3,threatPosition={x=0/0,y=1},threatEnabled="true",bindings={["2"]=2050}})
assert(clean.threatPosition==nil and clean.threatEnabled==nil and clean.bindings["2"]==2050)
m,a,r,v=setup({version=3,threatEnabled=false}); assert(not v.root.shown and r.frame.scripts.OnUpdate==nil)
print("PASS combat-safe fixed geometry, bounded polling, zoning/bootstrap, toggle, fixed center and reset isolation")

-- Reproduce target-before-damage: no bottom placeholder; acquisition uses one
-- stable row and later threat changes/target switches cannot move it.
m,a,r,v=setup(); m.combat=true
m.units.nameplate1={hostile=true}; m.Event("NAME_PLATE_UNIT_ADDED","nameplate1")
m.Target("nameplate1")
for _,row in ipairs(v.rows) do assert(row.alpha==0) end
m.units.nameplate1.threatStatus=3; m.units.nameplate1.tanking=true
m.units.nameplate1.lead=0; m.units.nameplate1.leadPercent=150
m.Event("UNIT_THREAT_LIST_UPDATE","nameplate1")
r.frame.scripts.OnUpdate(r.frame,0.001)
assert(v.rows[1].unit=="nameplate1" and v.rows[1].selection.alpha==1 and v.rows[8].alpha==0)
local anchor=v.rows[1].point
m.units.nameplate1.threatStatus=nil; m.units.nameplate1.lead=nil; r.Refresh()
assert(v.rows[1].unit=="nameplate1" and v.rows[1].point==anchor and v.rows[1].notice.text=="?")
m.Target(nil); assert(v.rows[1].unit=="nameplate1" and v.rows[1].selection.alpha==0)
m.Target("nameplate1"); assert(v.rows[1].selection.alpha==1 and v.rows[1].point==anchor)
m.units.nameplate1.dead=true; r.Refresh(); assert(v.rows[1].alpha==0)
print("PASS target-before-damage stays on one row; missing readings and selection never relocate it")

m,a,r,v=setup(nil,true)
assert(a.db.threatEnabled==nil and not v.root.shown and a.Settings.threat.checked==false)
assert(r.frame.scripts.OnUpdate==nil and m.threatReads==0 and m.leadReads==0)
m.Mob(1,true,3,0); m.Event("UNIT_THREAT_LIST_UPDATE","nameplate1")
assert(next(r.model.entries)==nil and m.threatReads==0 and m.leadReads==0)
a.Settings.threat:SetChecked(true); a.Settings.threat.scripts.OnClick(a.Settings.threat)
assert(a.db.threatEnabled==true and v.root.shown and a.Settings.threat.checked==true and r.frame.scripts.OnUpdate)
local savedEnabled=a.db
m,a,r,v=setup(savedEnabled); assert(v.root.shown and a.Settings.threat.checked==true)
a.Settings.threat:SetChecked(false); a.Settings.threat.scripts.OnClick(a.Settings.threat)
assert(a.db.threatEnabled==false and not v.root.shown and r.frame.scripts.OnUpdate==nil)
local savedDisabled=a.db
m,a,r,v=setup(savedDisabled); assert(not v.root.shown and a.Settings.threat.checked==false)
print("PASS default-off threat has no polling/reads; settings checkbox opt-in and explicit choices persist")

-- Empty-state text stays internal; the owner requested no visible heading/footer.
m,a,r,v=setup()
assert(v.root.shown and v.footer.alpha==0 and v.title.alpha==0 and v.footer.text=="Idle - no tracked enemies")
m.combat=true; m.Event("PLAYER_REGEN_DISABLED")
assert(v.footer.text=="No tracked enemies - show nameplates")
unit=m.Mob(1,true,3,0); m.Target(unit)
assert(v.rows[1].alpha==1 and v.footer.text=="")
m.units[unit].dead=true; r.Refresh()
assert(v.footer.text=="No tracked enemies - show nameplates")
m.combat=false; m.Event("PLAYER_REGEN_ENABLED")
assert(v.footer.text=="Idle - no tracked enemies")
print("PASS empty threat state explains idle/combat and clears when an enemy is tracked")

-- Bursts must not turn one game update into hundreds of full-stack repaints.
m,a,r,v=setup()
for i=1,8 do m.Mob(i,true,3,0) end
reads=m.threatReads
for i=1,100 do
    m.Event("UNIT_AURA","nameplate1")
    m.Event("UNIT_NAME_UPDATE","nameplate1")
    m.Event("UNIT_FLAGS","party1")
    m.Event("UNIT_MAXPOWER",m.Secret())
end
assert(m.threatReads==reads and not r.pending)
for i=1,100 do m.Event("UNIT_THREAT_LIST_UPDATE","nameplate1") end
assert(m.threatReads==reads and r.pending)
r.frame.scripts.OnUpdate(r.frame,0.001)
assert(m.threatReads==reads+8 and not r.pending)
reads=m.threatReads; r.frame.scripts.OnUpdate(r.frame,0.05); assert(m.threatReads==reads)
r.frame.scripts.OnUpdate(r.frame,0.051); assert(m.threatReads==reads+8)
reads=m.threatReads; r.frame.scripts.OnUpdate(r.frame,5); assert(m.threatReads==reads+8)
reads=m.threatReads; r.frame.scripts.OnUpdate(r.frame,0.001); assert(m.threatReads==reads)
assert(not r.model.dirty)

-- Stable paints write final values without clearing/rebuilding every lane.
row=v.rows[1]
local writes=0; local setValue=row.right.SetValue
row.right.SetValue=function(self,value) writes=writes+1; setValue(self,value) end
r.Refresh(); assert(writes==1 and row.right.value==50)
row.right.SetValue=setValue
m.units.nameplate1.leadPercent=m.Secret(); r.Refresh()
writes=0; setValue=row.nativeTank.right.SetValue
row.nativeTank.right.SetValue=function(self,value) writes=writes+1; setValue(self,value) end
r.Refresh(); assert(writes==1 and rawequal(row.nativeTank.right.value,m.units.nameplate1.leadPercent))
row.nativeTank.right.SetValue=setValue
m.Event("UNIT_THREAT_LIST_UPDATE","nameplate1"); assert(r.pending)
r.SetEnabled(false); assert(not r.pending and not r.frame.scripts.OnUpdate)
print("PASS threat refresh budget: 100 relevant events coalesce to 8 reads; unrelated events cost zero; no catch-up burst or steady-fill reset")

-- Replay the same stable pull across implementations. Instrument only the mock.
local function replay(n)
    local m,a,r,v=setup()
    local paints, writes=0,0
    local paint=v.Paint
    v.Paint=function(...) paints=paints+1; return paint(...) end
    local function count(region,method)
        local original=region[method]
        region[method]=function(...)
            writes=writes+1
            return original(...)
        end
    end
    for _,row in ipairs(v.rows) do
        count(row,"SetAlpha"); count(row.notice,"SetText"); count(row.selection,"SetAlpha")
    end
    count(v.footer,"SetText")
    local function report(tag)
        print("threat replay",n,tag,m.threatReads,m.leadReads,paints,writes)
        assert(m.threatReads==m.leadReads and m.typeReads==n)
        m.threatReads,m.leadReads,m.pairReads,paints,writes=0,0,0,0,0
    end
    for i=1,n do m.Mob(i,true,3,0,7) end
    assert(m.threatReads==n and paints==8)
    report("add")
    for i=1,8 do
        local row=v.rows[i]
        assert(row.unit=="nameplate"..i and row.warning=="lead" and row.right.value==50)
    end
    for i=1,10 do r.frame.scripts.OnUpdate(r.frame,0.1) end
    assert(m.threatReads==n*10)
    report("poll")
    for i=1,60 do
        m.Event("UNIT_THREAT_LIST_UPDATE","nameplate1")
        r.frame.scripts.OnUpdate(r.frame,1/60)
    end
    assert(paints==480 and m.threatReads<=480+(n-8)*10)
    assert(writes<=80 and m.pairReads<=80)
    report("busy")
    for i=1,n do m.Event("NAME_PLATE_UNIT_REMOVED","nameplate"..i) end
    assert(next(r.model.entries)==nil and r.model.count==0 and not v.rows[1].unit)
    report("remove")
end
for _,n in ipairs({8,20,40}) do replay(n) end

m,a,r,v=setup()
for i=1,12 do m.Mob(i,true,3,0) end
m.Event("NAME_PLATE_UNIT_REMOVED","nameplate6")
m.Event("NAME_PLATE_UNIT_REMOVED","nameplate2")
assert(v.rows[6].unit=="nameplate9" and v.rows[2].unit=="nameplate10")
m.units.nameplate11.dead=true
m.Event("NAME_PLATE_UNIT_REMOVED","nameplate3")
assert(v.rows[3].unit=="nameplate12" and not r.model.entries.nameplate11)
m.Target("nameplate1")
m.Mob(1,false,0,3)
assert(v.rows[1].selection.alpha==0 and v.rows[1].warning=="noAggro")

m,a,r,v=setup()
for i=1,10 do m.Mob(i,true,3,0) end
m.units.nameplate2.tanking=false
m.units.nameplate9.dead=true
for i=1,5 do
    m.Event("UNIT_THREAT_LIST_UPDATE","nameplate1")
    r.frame.scripts.OnUpdate(r.frame,0.021)
    assert(v.rows[2].notice.text=="LOST")
    assert((r.model.entries.nameplate9~=nil)==(i<5))
end
assert(v.footer.text=="+1 more")
m.Event("UNIT_THREAT_SITUATION_UPDATE","player")
m.Event("PLAYER_LEAVING_WORLD")
assert(not r.pending and not r.frame.scripts.OnUpdate)

m,a,r,v=setup()
for i=1,8 do m.Mob(i,true,3,0) end
m.units.nameplate1.maxPower=200
m.Event("UNIT_MAXPOWER","nameplate1")
m.Event("UNIT_THREAT_LIST_UPDATE","nameplate2")
m.Target("nameplate3")
assert(r.pending and v.rows[3].selection.alpha==1)
r.frame.scripts.OnUpdate(r.frame,0.01)
assert(v.rows[1].background.color[4]==1)
m.matchError=true; m.Target("nameplate4")
m.Event("UNIT_THREAT_LIST_UPDATE","nameplate1")
r.frame.scripts.OnUpdate(r.frame,0.01)
assert(v.footer.text=="Target match unknown" and v.rows[3].selection.alpha==0)
m.matchError=nil; r.Refresh()
assert(v.rows[4].selection.alpha==1 and v.footer.text=="")

-- Rebinding during the same frame must not inherit the previous occupant's
-- marker, power background or pending warning.
m.units.nameplate4.maxPower=500
m.Event("UNIT_MAXPOWER","nameplate4")
m.Mob(4,false,0,3)
r.frame.scripts.OnUpdate(r.frame,0.01)
assert(v.rows[4].selection.alpha==0 and v.rows[4].background.color[4]==0)
assert(v.rows[4].notice.text=="LOST")

-- A full stack must still register a newly engaged plate before later adds.
m,a,r,v=setup()
for i=1,8 do m.Mob(i,true,3,0) end
local ninth=m.Mob(9,nil,nil,nil)
assert(not r.model.entries[ninth])
m.units[ninth].tanking=false
m.units[ninth].threatStatus=0
reads=m.threatReads
for i=1,100 do m.Event("UNIT_THREAT_LIST_UPDATE",ninth) end
r.frame.scripts.OnUpdate(r.frame,0.01)
assert(m.threatReads==reads+9 and v.footer.text=="+1 more")
m.Mob(10,true,3,0)
m.Event("NAME_PLATE_UNIT_REMOVED","nameplate2")
assert(v.rows[2].unit==ninth and v.rows[2].notice.text=="LOST")

-- An event must not follow a recycled token into a later lifetime.
m.Event("UNIT_FLAGS","nameplate10")
m.Event("NAME_PLATE_UNIT_REMOVED","nameplate10")
m.Mob(10,true,3,0)
reads=m.threatReads
r.frame.scripts.OnUpdate(r.frame,0.01)
assert(m.threatReads==reads+8)

-- A visible enemy dies in the same pass that another becomes eligible.
m,a,r,v=setup()
for i=1,8 do m.Mob(i,true,3,0) end
ninth=m.Mob(9,nil,nil,nil)
m.units[ninth].threatStatus=3
m.units[ninth].tanking=true
m.units.nameplate5.dead=true
m.Event("UNIT_THREAT_SITUATION_UPDATE","player")
r.frame.scripts.OnUpdate(r.frame,0.01)
assert(v.rows[5].unit==ninth and r.model.count==8)

-- Multiple threat events and an add can all precede the same frame.
m,a,r,v=setup()
for i=1,8 do m.Mob(i,true,3,0) end
for i=9,10 do m.Mob(i,nil,nil,nil) end
for i=10,9,-1 do
    local token="nameplate"..i
    m.units[token].threatStatus=0
    m.units[token].tanking=false
    m.Event("UNIT_THREAT_LIST_UPDATE",token)
end
m.Mob(11,true,3,0)
m.Event("NAME_PLATE_UNIT_REMOVED","nameplate7")
m.Event("NAME_PLATE_UNIT_REMOVED","nameplate2")
assert(v.rows[7].unit=="nameplate10" and v.rows[2].unit=="nameplate9")
assert(r.pending and not next(r.queued) and not next(r.pendingPlates))
r.frame.scripts.OnUpdate(r.frame,0.01)
assert(v.rows[7].notice.text=="LOST" and v.footer.text=="+1 more")

-- Filter by public type ID, regardless of language, both on add and discovery.
m,a,r,v=setup()
m.typeName="Tótem"
unit=m.Mob(1,true,3,0,11)
m.Target(unit)
m.Event("UNIT_THREAT_LIST_UPDATE",unit)
assert(not r.pending and not r.exposed[unit] and not v.rows[1].unit)
r.frame.scripts.OnUpdate(r.frame,0.2)
assert(m.typeReads==1 and m.threatReads==0 and m.leadReads==0)
r.SetEnabled(false)
m.plates={{IsForbidden=function() return false end, GetUnit=function() return unit end}}
r.SetEnabled(true)
assert(m.typeReads==2 and m.threatReads==0 and r.model.count==0)

-- Reusing the same token must retire its old occupant in either direction.
m.typeName="Totem"
m.Mob(1,true,3,0,12)
m.Target(unit)
assert(v.rows[1].unit==unit and v.rows[1].selection.alpha==1)
m.Mob(1,true,3,0,11)
assert(not v.rows[1].unit and v.rows[1].selection.alpha==0 and m.threatReads==1)

-- Both a visible and a queued totem become identifiable on the same pass.
m,a,r,v=setup()
for i=1,7 do m.Mob(i,true,3,0,7) end
local eighth=m.Mob(8,true,3,0,m.Secret())
ninth=m.Mob(9,true,3,0)
local tenth=m.Mob(10,true,3,0,8)
assert(v.rows[8].unit==eighth and r.model.count==10)
m.units[eighth].typeID=11; m.units[ninth].typeID=11
r.Refresh()
assert(m.typeReads==10 and v.rows[8].unit==eighth)
m.Event("UNIT_FLAGS",ninth)
assert(r.queued[ninth])
r.frame.scripts.OnUpdate(r.frame,0.1)
assert(m.typeReads==12 and r.model.count==8 and v.rows[8].unit==tenth)
assert(not r.exposed[eighth] and not r.exposed[ninth] and not r.queued[ninth])
for i=1,7 do assert(v.rows[i].unit=="nameplate"..i) end
reads=m.threatReads
r.frame.scripts.OnUpdate(r.frame,0.1)
assert(m.threatReads==reads+8 and m.typeReads==12)

-- Repeated full refreshes cannot spend the retry early or delay it forever.
m,a,r,v=setup()
m.typeError=true
unit=m.Mob(1,true,3,0,11)
m.typeError=false
for i=1,5 do
    m.Event("UNIT_THREAT_LIST_UPDATE",unit)
    r.frame.scripts.OnUpdate(r.frame,0.021)
    assert(m.typeReads==(i<5 and 1 or 2))
end
assert(r.model.count==0)
unit=m.Mob(1,true,3,0,m.Secret())
for i=1,3 do r.frame.scripts.OnUpdate(r.frame,0.11) end
assert(m.typeReads==4 and v.rows[1].unit==unit)
UnitCreatureType=nil
m.Mob(2,true,3,0,11)
r.frame.scripts.OnUpdate(r.frame,0.11)
assert(r.model.count==2)
UnitCreatureType=originalCreatureType
print("PASS totem filtering: discovery, reuse, delayed removal, stable slots, bounded reads and unknown types")
