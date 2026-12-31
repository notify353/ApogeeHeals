local Mock = dofile("tests/mock.lua")
local m = Mock.New()
local reads = 0
UnitDetailedThreatSituation = function() reads=reads+1; return true,3,100,100,500 end
UnitThreatLeadSituation = function() reads=reads+1; return 0 end
UnitThreatPercentageOfLead = function() reads=reads+1; return 150 end
local a = m.Start()
local r,v = a.Threat,a.ThreatView
assert(not r.demo and not v.root.shown)
a.Settings.threatDemo:SetChecked(true); a.Settings.threatDemo.scripts.OnClick(a.Settings.threatDemo)
assert(r.demo and v.root.shown and a.db.threatEnabled==nil and reads==0)
assert(v.title.alpha==0 and v.footer.alpha==0 and not v.handle.mouse)
assert(v.rows[1].right.value==82 and v.rows[3].right.value==12)
assert(v.rows[4].left.value==0 and v.rows[5].notice.text=="LOST")
assert(v.rows[6].notice.text=="?" and v.rows[7].notice.text=="-")
assert(v.rows[8].selection.alpha==1)
for _,row in ipairs(v.rows) do assert(not row.notice.shown and not row.nativeTank.notice.shown and not row.nativeRaw.notice.shown) end
assert(v.rows[1].background.color[4]==0 and v.rows[2].background.color[3]==0.32
    and v.rows[2].background.color[4]==1)
for _,row in ipairs(v.rows) do assert(row.unit==nil and not row.protected and next(row.attributes)==nil) end
assert(next(r.model.entries)==nil and next(r.exposed)==nil)
m.Event("PLAYER_TARGET_CHANGED"); m.Event("NAME_PLATE_UNIT_ADDED","nameplate1")
assert(reads==0 and next(r.model.entries)==nil)
local caster,channeler=v.rows[2],v.rows[4]
assert(caster.health.alpha==1 and caster.cast.alpha==0)
local clears,clearRow=0,v.ClearRow
v.ClearRow=function(row) clears=clears+1; clearRow(row) end
r.frame.scripts.OnUpdate(r.frame,3)
assert(caster.cast.alpha==1 and caster.health.alpha==0 and channeler.cast.alpha==1 and channeler.health.alpha==0)
local forward,backward=caster.cast.value,channeler.cast.value
r.frame.scripts.OnUpdate(r.frame,0.5)
assert(caster.cast.value>forward and channeler.cast.value<backward)
r.frame.scripts.OnUpdate(r.frame,8.5)
assert(caster.left.value==30 and caster.right.value==0 and caster.notice.text=="LOST")
assert(caster.health.alpha==1 and caster.cast.alpha==0 and channeler.health.alpha==1 and channeler.cast.alpha==0)
r.frame.scripts.OnUpdate(r.frame,12)
assert(caster.right.value==80 and caster.left.value==0 and caster.notice.text=="" and reads==0)
assert(clears==0, "Animation should update the demo in place")
v.ClearRow=clearRow
r.SetDemo(false)
assert(not v.root.shown and not r.frame.scripts.OnUpdate and a.db.threatEnabled==nil)
r.SetDemo(true); m.combat=true; m.Event("PLAYER_REGEN_DISABLED")
assert(not r.demo and not v.root.shown and not a.Settings.threatDemo.checked)
r.SetDemo(true); assert(not r.demo)
m.combat=false; m.Event("PLAYER_REGEN_ENABLED")
m.units.nameplate1={name="Actual enemy",hostile=true,dead=false}
C_NamePlate={GetNamePlates=function() return {{IsForbidden=function() return false end,
    GetUnit=function() return "nameplate1" end}} end}
r.SetEnabled(true); assert(v.rows[1].unit=="nameplate1")
r.SetDemo(true); local before=reads
r.Refresh(); r.frame.scripts.OnUpdate(r.frame,0.2); assert(reads==before)
r.SetDemo(false)
assert(a.db.threatEnabled==true and v.rows[1].unit=="nameplate1" and v.rows[1].name==nil and v.rows[1].level==nil)
r.SetDemo(true); m.Event("PLAYER_LEAVING_WORLD")
assert(not r.demo and not v.root.shown and not r.frame.scripts.OnUpdate)
m.Event("PLAYER_ENTERING_WORLD"); assert(not r.demo and v.rows[1].unit=="nameplate1")
r.SetDemo(true); a.ResetCharacter()
assert(not r.demo and not v.root.shown and a.db.threatDemo==nil)
print("PASS solo threat demo: shared rows, scripted animation, zero threat reads, isolation, stop/restore, combat/world/default cleanup")
