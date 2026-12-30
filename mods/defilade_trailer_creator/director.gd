extends RefCounted

# A shot stores a pose, never a copy of the battle. Both editors use the same cuts.
const KINDS=["free","infantry","vehicle","air"]
const FRAMES=["wide","action","close"]
const MOVES=["hold","push","orbit"]
const RATES=[0.25,0.5,1.0]
const LIMIT=12
var shots=[]
var index=-1
var elapsed=0.0
var playing=false
var seconds=4
var motion=0
var speed=1.0
var rig
var api

func setup(camera_rig,a):
 rig=camera_rig
 api=a

func snapshot():
 return {"kind":rig.group,"unit":rig.subject,"focus":rig.focus,"frame":rig.framing,
  "yaw":rig.yaw,"pitch":rig.pitch,"distance":rig.distance,"fov":rig.lens.fov,
  "seconds":seconds,"motion":motion,"speed":speed}

func append():
 if shots.size()>=LIMIT:return
 shots.append(snapshot())
 index=shots.size()-1

func reorder(by):
 var dest=index+by
 if index<0 or dest<0 or dest>=shots.size():return
 shots.insert(dest,shots.pop_at(index))
 index=dest

func remove():
 if index<0:return
 shots.remove_at(index)
 index=mini(index,shots.size()-1)

func cue(i):
 if i<0 or i>=shots.size():return false
 var s=shots[i]
 if s.kind!=0 and not rig.valid_unit(s.unit):return false
 index=i
 elapsed=0
 rig.velocity=Vector3.ZERO
 rig.group=s.kind
 rig.subject=s.unit
 rig.focus=s.focus
 rig.framing=s.frame
 motion=s.motion
 seconds=s.seconds
 speed=s.speed
 animate(0)
 return true

func animate(t):
 var s=shots[index]
 var ease=smoothstep(0.0,1.0,t)
 rig.distance=s.distance*(1.0-0.29*ease if motion==1 else 1.0)
 rig.yaw=s.yaw+(0.72*ease if motion==2 else 0.0)
 rig.pitch=s.pitch
 rig.lens.fov=s.fov
 rig.advance(0.0,Vector3.ZERO,false)

func begin():
 if shots.is_empty():return false
 for s in shots:
  if s.kind!=0 and not rig.valid_unit(s.unit):return false
 playing=cue(0)
 return playing

func tick(dt):
 elapsed+=dt
 if elapsed>=seconds:
  if index+1>=shots.size():
   animate(1.0)
   return "done"
  if not cue(index+1):return "lost"
 if rig.group!=0 and not rig.valid_unit(rig.subject):return "lost"
 animate(elapsed/seconds)
 return "playing"

func inventory():
 var result=[]
 for k in range(1,4):
  for u in rig.candidates(api,k):
   var label=rig.display_name(u)
   result.append({"id":str(u.get_instance_id()),"kind":KINDS[k],"label":str(label).left(72)})
 return result

func plan_info():
 var result=[]
 for s in shots:
  var id=""
  if s.kind!=0:id=str(s.unit.get_instance_id()) if rig.valid_unit(s.unit) else "lost"
  result.append({"kind":KINDS[s.kind],"unit":id,"frame":FRAMES[s.frame] if s.frame>=0 else "custom",
   "motion":MOVES[s.motion],"seconds":s.seconds,"speed":s.speed,"fov":s.fov})
 return result

func number(v):
 return (v is float or v is int) and is_finite(v)

# Validate the complete take before touching the timeline or moving the camera.
func load_plan(data):
 if not data is Array or data.size()<1 or data.size()>LIMIT:return "expected_1_to_12_shots"
 var pending=[]
 var lists={}
 var origin=rig.focus
 for item in data:
  if not item is Dictionary:return "invalid_shot"
  for key in item:
   if not key in ["kind","unit","frame","motion","seconds","speed","fov"]:return "unknown_field"
  var k=KINDS.find(item.get("kind"))
  var f=FRAMES.find(item.get("frame"))
  var m=MOVES.find(item.get("motion","hold"))
  var length=item.get("seconds",4)
  var rate=item.get("speed",1.0)
  if k<0 or f<0 or m<0:return "invalid_preset"
  if not number(length) or length<1 or length>15 or floor(length)!=length:return "invalid_duration"
  if not number(rate) or not rate in RATES:return "invalid_speed"
  var unit=null
  var id=item.get("unit","")
  if not id is String or (k==0 and id!=""):return "invalid_id"
  if k!=0:
   if not lists.has(k):lists[k]=rig.candidates(api,k)
   for u in lists[k]:
    if id=="" or str(u.get_instance_id())==id:
     unit=u
     break
   if unit==null:return "unit_unavailable"
  var preset=rig.SHOTS[k][f]
  var offset=preset[0]
  var fov=item.get("fov",preset[1])
  if not number(fov) or fov<20 or fov>85:return "invalid_fov"
  pending.append({"kind":k,"unit":unit,"focus":origin,"frame":f,
   "yaw":atan2(offset.x,offset.z),"pitch":asin(offset.y/offset.length()),
   "distance":offset.length(),"fov":float(fov),"seconds":int(length),"speed":float(rate),"motion":m})
 shots=pending
 cue(0)
 return "ok"
