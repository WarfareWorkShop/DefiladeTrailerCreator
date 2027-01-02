extends RefCounted

# A shot stores a pose, never a copy of the battle. Both editors use the same cuts.
const KINDS=["free","infantry","vehicle","air"]
const FRAMES=["wide","action","close"]
const MOVES=["hold","push","orbit","pull","path"]
const SPLINES=["catmull_rom","bezier","linear"]
const TRIGGERS=["","any","firing","destruction","arrival","flyover"]
const EASINGS=["smooth","linear","ease_in","ease_out"]
const RATES=[0.25,0.5,1.0]
const LIMIT=12
const SEQUENCES_DIR="user://defilade_trailer_creator/sequences/"
const MAX_SEQUENCE_BYTES=65536
var shots=[]
var index=-1
var elapsed=0.0
var playing=false
var seconds=4
var motion=0
var speed=1.0
var recovery_mode="recover"
var recoveries=0
var audio_plan={}
var events_plan={}
var events_armed=false
var event_hold=3.0
var event_cuts=0
var last_event={}
var _reaction={}
var _reaction_elapsed=0.0
var _reaction_duration=0.0
var _base_yaw=0.0
var rig
var api
var spline_mod
var events_mod

func setup(camera_rig,a,spline_ref=null,events_ref=null):
 rig=camera_rig
 api=a
 spline_mod=spline_ref
 events_mod=events_ref

func snapshot():
 return {"kind":rig.group,"unit":rig.subject,"focus":rig.focus,"frame":rig.framing,
  "yaw":rig.yaw,"pitch":rig.pitch,"distance":rig.distance,"fov":rig.lens.fov,
  "fov_end":rig.lens.fov,"orbit_dir":1,"easing":"smooth",
  "spline":"catmull_rom","keyframes":[],"trigger":"",
  "seconds":seconds,"motion":motion,"speed":_snap_rate(float(speed))}

func _shot_eye(s: Dictionary) -> Vector3:
 var off=Vector3(sin(float(s.yaw))*cos(float(s.pitch)),sin(float(s.pitch)),cos(float(s.yaw))*cos(float(s.pitch)))*float(s.distance)
 return s.focus+off

func _current_anchor(s: Dictionary) -> Vector3:
 if s.kind==0:return Vector3.ZERO
 if rig!=null and rig.valid_unit(s.unit):
  return s.unit.global_position+Vector3.UP*rig.HEIGHTS[s.kind]
 return s.focus

func _redistribute_kf_times(kfs: Array):
 var n=kfs.size()
 if n==0:return
 if n==1:
  kfs[0]["t"]=0.0
  return
 for i in n:
  kfs[i]["t"]=float(i)/float(n-1)

func _snap_rate(v: float) -> float:
 var best=RATES[0]
 var best_d=absf(v-best)
 for r in RATES:
  var d=absf(v-r)
  if d<best_d:
   best=r
   best_d=d
 return best

func add_keyframe() -> String:
 if index<0 or index>=shots.size():return "missing"
 var s=shots[index]
 var kfs: Array=s.get("keyframes",[]).duplicate(true)
 if kfs.size()>=8:return "kf_max"
 var anchor=_current_anchor(s)
 var cur_eye=rig.lens.global_position-anchor
 var cur_focus=rig.focus-anchor
 var cur_rate=_snap_rate(float(speed))
 if kfs.is_empty():
  var first_eye=_shot_eye(s)-anchor
  var first_focus=s.focus-anchor
  var first_rate=_snap_rate(float(s.speed))
  kfs.append({"eye":first_eye,"focus":first_focus,"fov":float(s.fov),"speed":first_rate,"t":0.0})
  if cur_eye.distance_to(first_eye)>0.05 or cur_focus.distance_to(first_focus)>0.05 or absf(rig.lens.fov-float(s.fov))>0.5:
   kfs.append({"eye":cur_eye,"focus":cur_focus,"fov":float(rig.lens.fov),"speed":cur_rate,"t":1.0})
 else:
  kfs.append({"eye":cur_eye,"focus":cur_focus,"fov":float(rig.lens.fov),"speed":cur_rate,"t":1.0})
 _redistribute_kf_times(kfs)
 s["keyframes"]=kfs
 if not s.has("spline"):s["spline"]="catmull_rom"
 if kfs.size()>=2:
  s["motion"]=4
  motion=4
 return "ok"

func pop_keyframe() -> bool:
 if index<0 or index>=shots.size():return false
 var s=shots[index]
 var kfs: Array=s.get("keyframes",[])
 if kfs.is_empty():return false
 kfs.pop_back()
 if kfs.size()<2:
  s["keyframes"]=[]
  if s.motion==4:
   s["motion"]=0
   motion=0
 else:
  _redistribute_kf_times(kfs)
  s["keyframes"]=kfs
 return true

func clear_keyframes() -> bool:
 if index<0 or index>=shots.size():return false
 var s=shots[index]
 var had=not s.get("keyframes",[]).is_empty() or s.motion==4
 s["keyframes"]=[]
 if s.motion==4:
  s["motion"]=0
  motion=0
 return had

func cycle_spline() -> String:
 if index<0 or index>=shots.size():return "catmull_rom"
 var s=shots[index]
 var cur=str(s.get("spline","catmull_rom"))
 var pos=SPLINES.find(cur)
 var next_mode=SPLINES[posmod(pos+1,SPLINES.size())]
 s["spline"]=next_mode
 return next_mode

func cycle_trigger() -> String:
 if index<0 or index>=shots.size():return ""
 var s=shots[index]
 var cur=str(s.get("trigger",""))
 var pos=TRIGGERS.find(cur)
 var next_trig=TRIGGERS[posmod(pos+1,TRIGGERS.size())]
 s["trigger"]=next_trig
 return next_trig

func _has_triggered_shots() -> bool:
 for s in shots:
  if not str(s.get("trigger","")).is_empty():return true
 return false

func _events_active() -> bool:
 return events_mod!=null and (events_armed or bool(events_plan.get("enabled",false)) or _has_triggered_shots())

func _start_reaction(ev: Dictionary):
 var ev_type=str(ev.get("type","firing"))
 var r_kind=int(ev.get("kind",0))
 var r_unit=ev.get("unit")
 var r_pos: Vector3=ev.get("pos",rig.focus)
 if not rig.valid_unit(r_unit):
  r_unit=null
  r_kind=0
  if ev_type=="destruction":
   var near=rig.find_replacement(api,2,r_pos)
   if near!=null and near.global_position.distance_to(r_pos)<=45.0:
    r_pos=r_pos.lerp(near.global_position+Vector3.UP*rig.HEIGHTS[2],0.25)
 var dur=3.0
 var spd=0.5
 var r_motion=1
 var r_frame=1
 match ev_type:
  "destruction":
   dur=3.0; spd=0.5; r_motion=3; r_frame=0
  "firing":
   dur=3.0; spd=0.5; r_motion=1; r_frame=1
  "flyover":
   dur=4.0; spd=0.5; r_motion=2; r_frame=0
  "arrival":
   dur=4.0; spd=1.0; r_motion=1; r_frame=0
 var preset=rig.SHOTS[r_kind][r_frame]
 var off: Vector3=preset[0]
 var target_focus=r_pos if r_kind==0 else r_unit.global_position+Vector3.UP*rig.HEIGHTS[r_kind]
 rig.velocity=Vector3.ZERO
 rig._reset_tracking_state()
 rig.group=r_kind
 rig.subject=r_unit
 rig.framing=r_frame
 rig.focus=target_focus
 rig._target_focus=target_focus
 rig._anchor=target_focus
 rig._sync_heading()
 _reaction={"type":ev_type,"kind":r_kind,"unit":r_unit,"pos":target_focus,
  "yaw":atan2(off.x,off.z),"pitch":asin(off.y/off.length()),
  "distance":off.length(),"fov":float(preset[1]),"motion":r_motion,"speed":spd}
 _reaction_elapsed=0.0
 _reaction_duration=dur
 speed=spd
 _animate_reaction(0.0)

func _animate_reaction(dt: float):
 var prog=clampf(_reaction_elapsed/maxf(0.1,_reaction_duration),0.0,1.0)
 var e=ease_value(prog,"smooth")
 var factor=1.0
 var m=int(_reaction.motion)
 if m==1:factor=1.0-0.29*e
 elif m==3:factor=1.0+0.35*e
 rig.distance=float(_reaction.distance)*factor
 rig.yaw=float(_reaction.yaw)+(0.72*e if m==2 else 0.0)
 rig.pitch=float(_reaction.pitch)
 rig.lens.fov=float(_reaction.fov)
 speed=float(_reaction.speed)
 if rig.group!=0 and not rig.valid_unit(rig.subject):
  rig.detach_hold(rig.focus)
 rig.advance(dt,Vector3.ZERO,false,false)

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

func ease_value(t: float, curve: String) -> float:
 match curve:
  "linear":return t
  "ease_in":return t*t
  "ease_out":return 1.0-(1.0-t)*(1.0-t)
  _:return smoothstep(0.0,1.0,t)

func cue(i, allow_recover: bool = false):
 if i<0 or i>=shots.size():return false
 var s=shots[i]
 var unit=s.unit
 var kind=s.kind
 var target_focus=s.focus
 var held=false
 if kind!=0 and not rig.valid_unit(unit):
  if not allow_recover or recovery_mode=="stop":return false
  var repl=rig.find_replacement(api,kind,s.focus) if recovery_mode=="recover" else null
  if repl!=null:
   unit=repl
   s.unit=repl
   recoveries+=1
  else:
   held=true
   recoveries+=1
 index=i
 elapsed=0
 rig.velocity=Vector3.ZERO
 rig._reset_tracking_state()
 if held:
  rig.detach_hold(target_focus)
  rig._anchor=target_focus
 else:
  rig.group=kind
  rig.subject=unit
  rig.framing=s.frame
  if kind!=0:
   target_focus=unit.global_position+Vector3.UP*rig.HEIGHTS[kind]
  rig.focus=target_focus
  rig._target_focus=target_focus
  rig._anchor=target_focus
  rig._sync_heading()
 motion=s.motion
 seconds=s.seconds
 speed=s.speed
 _base_yaw=s.yaw
 if not held and s.frame>=0 and kind!=0 and motion!=4:
  _base_yaw=rig.best_slope_yaw(s.yaw,s.pitch,s.distance,target_focus)
 rig.yaw=_base_yaw
 animate(0.0,0.0)
 return true

func animate(t, dt: float = 0.0):
 if index<0 or index>=shots.size():return
 var s=shots[index]
 var clamped=clampf(t,0.0,1.0)
 var e=ease_value(clamped,s.get("easing","smooth"))
 if motion==4 and spline_mod!=null and s.get("keyframes",[]).size()>=2:
  var pt=spline_mod.sample(s.keyframes,str(s.get("spline","catmull_rom")),e)
  var anchor=Vector3.ZERO if s.kind==0 else (rig.track_anchor(dt) if rig.group!=0 and rig.valid_unit(rig.subject) else rig._anchor)
  speed=float(pt.speed)
  rig.apply_pose(anchor+pt.eye,anchor+pt.focus,float(pt.fov),dt)
  return
 var factor=1.0
 if motion==1:factor=1.0-0.29*e
 elif motion==3:factor=1.0+0.35*e
 rig.distance=s.distance*factor
 if motion==2:
  rig.yaw=_base_yaw+0.72*float(s.get("orbit_dir",1))*e
 rig.pitch=s.pitch
 var fov_start=float(s.fov)
 var fov_finish=float(s.get("fov_end",fov_start))
 rig.lens.fov=lerpf(fov_start,fov_finish,e)
 var follow=dt>0.0 and motion!=2 and rig.group!=0
 rig.advance(dt,Vector3.ZERO,false,follow)

func begin():
 recoveries=0
 event_cuts=0
 last_event={}
 _reaction={}
 _reaction_elapsed=0.0
 _reaction_duration=0.0
 if shots.is_empty():return false
 if recovery_mode=="stop":
  for s in shots:
   if s.kind!=0 and not rig.valid_unit(s.unit):return false
 playing=cue(0,recovery_mode!="stop")
 if playing and _events_active():
  var ev_enabled=events_armed or bool(events_plan.get("enabled",false))
  var hold_val=float(events_plan.get("min_hold",event_hold))
  var cd_val=float(events_plan.get("cooldown",6.0))
  var types_val: Array=events_plan.get("types",["firing","destruction","arrival","flyover"])
  events_mod.configure(ev_enabled,hold_val,cd_val,types_val)
  events_mod.reset(api,rig)
  events_mod.note_manual_cut()
 return playing

func tick(dt):
 if not _reaction.is_empty():
  _reaction_elapsed+=dt
  if _events_active():
   events_mod.observe(dt,api,rig)
   if events_armed or bool(events_plan.get("enabled",false)):
    var preempt=events_mod.consume("")
    if not preempt.is_empty():
     event_cuts+=1
     last_event={"type":str(preempt.type),"label":str(preempt.label)}
     _start_reaction(preempt)
     return "playing"
  if _reaction_elapsed>=_reaction_duration:
   _reaction={}
   if not cue(index,recovery_mode!="stop"):return "lost"
   if events_mod!=null:events_mod.note_manual_cut()
   return "playing"
  _animate_reaction(dt)
  return "playing"
 if _events_active():
  events_mod.observe(dt,api,rig)
  for j in range(index+1,shots.size()):
   var trig=str(shots[j].get("trigger",""))
   if trig.is_empty():continue
   var hit=events_mod.consume(trig)
   if not hit.is_empty():
    event_cuts+=1
    last_event={"type":str(hit.type),"label":str(hit.label)}
    if shots[j].kind!=0 and rig.valid_unit(hit.unit) and (shots[j].unit==null or int(shots[j].kind)==int(hit.kind)):
     shots[j].unit=hit.unit
    if not cue(j,recovery_mode!="stop"):return "lost"
    return "playing"
  if events_armed or bool(events_plan.get("enabled",false)):
   var ev=events_mod.consume("")
   if not ev.is_empty():
    event_cuts+=1
    last_event={"type":str(ev.type),"label":str(ev.label)}
    _start_reaction(ev)
    return "playing"
 elapsed+=dt
 if elapsed>=seconds:
  if index+1>=shots.size():
   animate(1.0,0.0)
   return "done"
  if not cue(index+1,recovery_mode!="stop"):return "lost"
  if events_mod!=null:events_mod.note_manual_cut()
  return "playing"
 if rig.group!=0 and not rig.valid_unit(rig.subject):
  if recovery_mode=="stop":return "lost"
  if recovery_mode=="recover":
   var repl=rig.find_replacement(api,rig.group,rig.focus)
   if repl!=null:
    shots[index].unit=repl
    recoveries+=1
    rig.recover_to(repl,rig.group)
   else:
    recoveries+=1
    rig.detach_hold(rig.focus)
  else:
   recoveries+=1
   rig.detach_hold(rig.focus)
 animate(elapsed/seconds,dt)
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
  var entry={"kind":KINDS[s.kind],"unit":id,"frame":FRAMES[s.frame] if s.frame>=0 else "custom",
   "motion":MOVES[s.motion],"seconds":s.seconds,"speed":s.speed,"fov":s.fov}
  var fov_finish=float(s.get("fov_end",s.fov))
  var orbit_dir=int(s.get("orbit_dir",1))
  var easing_name=str(s.get("easing","smooth"))
  if absf(fov_finish-float(s.fov))>0.01:entry["fov_end"]=fov_finish
  if orbit_dir!=1:entry["orbit_dir"]=orbit_dir
  if easing_name!="smooth":entry["easing"]=easing_name
  var kfs: Array=s.get("keyframes",[])
  if kfs.size()>=2:
   entry["spline"]=str(s.get("spline","catmull_rom"))
   entry["keyframes"]=_serialize_keyframes(kfs)
  var trig_name=str(s.get("trigger",""))
  if not trig_name.is_empty():entry["trigger"]=trig_name
  result.append(entry)
 return result

func _vec3_from_array(v):
 if not v is Array or v.size()!=3:return null
 if not number(v[0]) or not number(v[1]) or not number(v[2]):return null
 return Vector3(float(v[0]),float(v[1]),float(v[2]))

func _serialize_keyframes(kfs: Array) -> Array:
 var out=[]
 for kf in kfs:
  var eye: Vector3=kf.eye
  var foc: Vector3=kf.focus
  var item={
   "eye":[eye.x,eye.y,eye.z],
   "focus":[foc.x,foc.y,foc.z],
   "fov":float(kf.fov),
   "speed":float(kf.speed),
   "t":float(kf.t)
  }
  if kf.has("handle_in") and kf.handle_in is Vector3:
   var hi: Vector3=kf.handle_in
   item["handle_in"]=[hi.x,hi.y,hi.z]
  if kf.has("handle_out") and kf.handle_out is Vector3:
   var ho: Vector3=kf.handle_out
   item["handle_out"]=[ho.x,ho.y,ho.z]
  out.append(item)
 return out

func _validate_keyframes(raw_kfs, default_focus: Vector3, default_fov: float, default_speed: float) -> Dictionary:
 if not raw_kfs is Array or raw_kfs.size()<2 or raw_kfs.size()>8:
  return {"error":"invalid_keyframes","value":[]}
 var allowed=["eye","focus","fov","speed","t","handle_in","handle_out"]
 var out=[]
 var has_t_count=0
 for item in raw_kfs:
  if not item is Dictionary:return {"error":"invalid_keyframes","value":[]}
  for key in item:
   if not key in allowed:return {"error":"unknown_keyframe_field","value":[]}
  if not item.has("eye"):return {"error":"invalid_keyframes","value":[]}
  var eye=_vec3_from_array(item.get("eye"))
  if eye==null:return {"error":"invalid_keyframes","value":[]}
  var foc=default_focus
  if item.has("focus"):
   foc=_vec3_from_array(item.get("focus"))
   if foc==null:return {"error":"invalid_keyframes","value":[]}
  var kf_fov=item.get("fov",default_fov)
  if not number(kf_fov) or float(kf_fov)<20.0 or float(kf_fov)>85.0:
   return {"error":"invalid_fov","value":[]}
  var kf_speed=item.get("speed",default_speed)
  if not number(kf_speed) or not float(kf_speed) in RATES:
   return {"error":"invalid_speed","value":[]}
  var entry={"eye":eye,"focus":foc,"fov":float(kf_fov),"speed":float(kf_speed),"t":-1.0}
  if item.has("t"):
   var tv=item.get("t")
   if not number(tv) or float(tv)<0.0 or float(tv)>1.0:
    return {"error":"invalid_keyframes","value":[]}
   entry["t"]=float(tv)
   has_t_count+=1
  if item.has("handle_in"):
   var hi=_vec3_from_array(item.get("handle_in"))
   if hi==null:return {"error":"invalid_keyframes","value":[]}
   entry["handle_in"]=hi
  if item.has("handle_out"):
   var ho=_vec3_from_array(item.get("handle_out"))
   if ho==null:return {"error":"invalid_keyframes","value":[]}
   entry["handle_out"]=ho
  out.append(entry)
 var n=out.size()
 if has_t_count==0:
  for i in n:out[i]["t"]=float(i)/float(n-1)
 elif has_t_count!=n:
  return {"error":"invalid_keyframes","value":[]}
 else:
  if absf(float(out[0]["t"]))>0.0001 or absf(float(out[n-1]["t"])-1.0)>0.0001:
   return {"error":"invalid_keyframes","value":[]}
  for i in range(1,n):
   if float(out[i]["t"])<=float(out[i-1]["t"]):
    return {"error":"invalid_keyframes","value":[]}
 return {"error":"ok","value":out}

func number(v):
 return (v is float or v is int) and is_finite(v)

func validate_audio(spec):
 if spec==null:return {"error":"ok","value":{}}
 if not spec is Dictionary:return {"error":"invalid_audio","value":{}}
 var allowed=["music","music_volume","music_offset","fade_in","fade_out","cues"]
 for key in spec:
  if not key in allowed:return {"error":"unknown_audio_field","value":{}}
 var out={}
 if spec.has("music"):
  var m=spec.get("music")
  if not m is String or m.length()>512:return {"error":"invalid_audio","value":{}}
  if not m.strip_edges().is_empty():out["music"]=m.strip_edges()
 var mvol=spec.get("music_volume",1.0)
 if not number(mvol) or mvol<0.0 or mvol>2.0:return {"error":"invalid_audio","value":{}}
 out["music_volume"]=float(mvol)
 var moff=spec.get("music_offset",0.0)
 if not number(moff) or moff<0.0:return {"error":"invalid_audio","value":{}}
 out["music_offset"]=float(moff)
 var fin=spec.get("fade_in",0.0)
 if not number(fin) or fin<0.0 or fin>15.0:return {"error":"invalid_audio","value":{}}
 out["fade_in"]=float(fin)
 var fout=spec.get("fade_out",0.0)
 if not number(fout) or fout<0.0 or fout>15.0:return {"error":"invalid_audio","value":{}}
 out["fade_out"]=float(fout)
 var cues_out=[]
 if spec.has("cues"):
  var cues=spec.get("cues")
  if not cues is Array or cues.size()>32:return {"error":"invalid_audio","value":{}}
  for c in cues:
   if not c is Dictionary:return {"error":"invalid_audio","value":{}}
   for ck in c:
    if not ck in ["time","label","file","volume"]:return {"error":"unknown_audio_field","value":{}}
   var ct=c.get("time")
   if not number(ct) or ct<0.0:return {"error":"invalid_audio","value":{}}
   var cvol=c.get("volume",1.0)
   if not number(cvol) or cvol<0.0 or cvol>2.0:return {"error":"invalid_audio","value":{}}
   var entry={"time":float(ct),"volume":float(cvol)}
   if c.has("label"):
    var lbl=c.get("label")
    if not lbl is String or lbl.length()>120:return {"error":"invalid_audio","value":{}}
    entry["label"]=lbl
   if c.has("file"):
    var fpath=c.get("file")
    if not fpath is String or fpath.length()>512:return {"error":"invalid_audio","value":{}}
    if not fpath.strip_edges().is_empty():entry["file"]=fpath.strip_edges()
   cues_out.append(entry)
 out["cues"]=cues_out
 return {"error":"ok","value":out}

func load_audio(spec):
 var check=validate_audio(spec)
 if check.error!="ok":return check.error
 audio_plan=check.value
 return "ok"

func validate_events(spec):
 if spec==null:return {"error":"ok","value":{}}
 if not spec is Dictionary:return {"error":"invalid_events","value":{}}
 var allowed=["enabled","min_hold","cooldown","types"]
 for key in spec:
  if not key in allowed:return {"error":"unknown_events_field","value":{}}
 var out={}
 var en=spec.get("enabled",true)
 if not en is bool:return {"error":"invalid_events","value":{}}
 out["enabled"]=en
 var mh=spec.get("min_hold",3.0)
 if not number(mh) or float(mh)<1.0 or float(mh)>10.0:return {"error":"invalid_events","value":{}}
 out["min_hold"]=float(mh)
 var cd=spec.get("cooldown",6.0)
 if not number(cd) or float(cd)<1.0 or float(cd)>20.0:return {"error":"invalid_events","value":{}}
 out["cooldown"]=float(cd)
 var valid_types=["firing","destruction","arrival","flyover"]
 var types_out=[]
 if spec.has("types"):
  var tarr=spec.get("types")
  if not tarr is Array or tarr.is_empty():return {"error":"invalid_events","value":{}}
  for tv in tarr:
   if not tv is String:return {"error":"invalid_events","value":{}}
   var norm=tv.strip_edges().to_lower()
   if not norm in valid_types:return {"error":"invalid_events","value":{}}
   if not norm in types_out:types_out.append(norm)
 else:
  types_out=valid_types.duplicate()
 out["types"]=types_out
 return {"error":"ok","value":out}

# Validate the complete take before touching the timeline or moving the camera.
func load_plan(data, audio_spec = null, events_spec = null):
 if not data is Array or data.size()<1 or data.size()>LIMIT:return "expected_1_to_12_shots"
 var audio_check=validate_audio(audio_spec)
 if audio_check.error!="ok":return audio_check.error
 var events_check=validate_events(events_spec)
 if events_check.error!="ok":return events_check.error
 var pending=[]
 var lists={}
 var origin=rig.focus
 for item in data:
  if not item is Dictionary:return "invalid_shot"
  for key in item:
   if not key in ["kind","unit","frame","motion","seconds","speed","fov","fov_end","orbit_dir","easing","spline","keyframes","trigger"]:return "unknown_field"
  var k=KINDS.find(item.get("kind"))
  var f=FRAMES.find(item.get("frame"))
  var default_motion="path" if item.has("keyframes") else "hold"
  var m=MOVES.find(item.get("motion",default_motion))
  var length=item.get("seconds",4)
  var rate=item.get("speed",1.0)
  if k<0 or f<0 or m<0:return "invalid_preset"
  if item.has("keyframes") and item.has("motion") and item.get("motion")!="path":return "invalid_preset"
  if m==4 and not item.has("keyframes"):return "invalid_keyframes"
  if not number(length) or length<1 or length>15 or floor(length)!=length:return "invalid_duration"
  if not number(rate) or not float(rate) in RATES:return "invalid_speed"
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
  var fov_end=item.get("fov_end",fov)
  if not number(fov_end) or fov_end<20 or fov_end>85:return "invalid_fov"
  var orbit_dir=item.get("orbit_dir",1)
  if not number(orbit_dir) or (float(orbit_dir)!=1.0 and float(orbit_dir)!=-1.0):return "invalid_orbit_dir"
  var easing_name=item.get("easing","smooth")
  if not easing_name is String or not easing_name in EASINGS:return "invalid_easing"
  var spline_name=item.get("spline","catmull_rom")
  if not spline_name is String or not spline_name in SPLINES:return "invalid_spline"
  var trig_name=item.get("trigger","")
  if not trig_name is String or not trig_name in TRIGGERS:return "invalid_trigger"
  var shot_focus=origin if k==0 else unit.global_position+Vector3.UP*rig.HEIGHTS[k]
  var kfs=[]
  if item.has("keyframes"):
   var kf_res=_validate_keyframes(item.get("keyframes"),origin if k==0 else Vector3.ZERO,float(fov),float(rate))
   if kf_res.error!="ok":return kf_res.error
   kfs=kf_res.value
  pending.append({"kind":k,"unit":unit,"focus":shot_focus,"frame":f,
   "yaw":atan2(offset.x,offset.z),"pitch":asin(offset.y/offset.length()),
   "distance":offset.length(),"fov":float(fov),"fov_end":float(fov_end),
   "orbit_dir":int(orbit_dir),"easing":easing_name,
   "spline":spline_name,"keyframes":kfs,"trigger":trig_name,
   "seconds":int(length),"speed":float(rate),"motion":m})
 shots=pending
 audio_plan=audio_check.value
 events_plan=events_check.value
 _reaction={}
 event_cuts=0
 last_event={}
 playing=false
 recoveries=0
 cue(0)
 return "ok"

func sanitize_sequence_name(raw: String) -> String:
 var s=raw.strip_edges()
 if s.to_lower().ends_with(".json"):
  s=s.left(s.length()-5)
 var bad="\\/:*?\"<>|"
 var cleaned=""
 for i in s.length():
  var ch=s.substr(i,1)
  var code=s.unicode_at(i)
  if code<32 or bad.find(ch)>=0:
   cleaned+="_"
  else:
   cleaned+=ch
 while cleaned.length()>0 and cleaned.substr(0,1) in ["."," ","_"]:
  cleaned=cleaned.substr(1)
 while cleaned.length()>0 and cleaned.substr(cleaned.length()-1,1) in ["."," ","_"]:
  cleaned=cleaned.left(cleaned.length()-1)
 if cleaned=="." or cleaned=="..":return ""
 if cleaned.length()>48:
  cleaned=cleaned.left(48)
  while cleaned.length()>0 and cleaned.substr(cleaned.length()-1,1) in ["."," ","_"]:
   cleaned=cleaned.left(cleaned.length()-1)
 return cleaned

func export_sequence() -> Dictionary:
 var out=[]
 for s in shots:
  var id=""
  if s.kind!=0 and rig!=null and rig.valid_unit(s.unit):
   id=str(s.unit.get_instance_id())
  var fpos: Vector3=s.focus
  var entry={
   "kind":KINDS[s.kind],
   "unit":id,
   "frame":FRAMES[s.frame] if s.frame>=0 else "custom",
   "motion":MOVES[s.motion],
   "seconds":s.seconds,
   "speed":s.speed,
   "fov":float(s.fov),
   "fov_end":float(s.get("fov_end",s.fov)),
   "orbit_dir":int(s.get("orbit_dir",1)),
   "easing":str(s.get("easing","smooth")),
   "pose":{
    "focus":[fpos.x,fpos.y,fpos.z],
    "yaw":float(s.yaw),
    "pitch":float(s.pitch),
    "distance":float(s.distance)
   }
  }
  var kfs: Array=s.get("keyframes",[])
  if kfs.size()>=2:
   entry["spline"]=str(s.get("spline","catmull_rom"))
   entry["keyframes"]=_serialize_keyframes(kfs)
  var trig_name=str(s.get("trigger",""))
  if not trig_name.is_empty():entry["trigger"]=trig_name
  out.append(entry)
 var doc={"version":"0.5.0","shots":out}
 if not audio_plan.is_empty():
  doc["audio"]=audio_plan.duplicate(true)
 if not events_plan.is_empty():
  doc["events"]=events_plan.duplicate(true)
 return doc

func import_sequence(payload) -> Dictionary:
 if not payload is Dictionary:return {"ok":false,"error":"seq_invalid"}
 var data=payload.get("shots")
 if not data is Array or data.size()<1 or data.size()>LIMIT:
  return {"ok":false,"error":"expected_1_to_12_shots"}
 var audio_check=validate_audio(payload.get("audio",null))
 if audio_check.error!="ok":
  return {"ok":false,"error":audio_check.error}
 var events_check=validate_events(payload.get("events",null))
 if events_check.error!="ok":
  return {"ok":false,"error":events_check.error}
 var pending=[]
 var lists={}
 var origin=rig.focus if rig!=null else Vector3.ZERO
 var reassigned=0
 var allowed=["kind","unit","frame","motion","seconds","speed","fov","fov_end","orbit_dir","easing","pose","spline","keyframes","trigger"]
 for item in data:
  if not item is Dictionary:return {"ok":false,"error":"invalid_shot"}
  for key in item:
   if not key in allowed:return {"ok":false,"error":"unknown_field"}
  var k=KINDS.find(item.get("kind"))
  var default_motion="path" if item.has("keyframes") else "hold"
  var m=MOVES.find(item.get("motion",default_motion))
  var length=item.get("seconds",4)
  var rate=item.get("speed",1.0)
  if k<0 or m<0:return {"ok":false,"error":"invalid_preset"}
  if item.has("keyframes") and item.has("motion") and item.get("motion")!="path":
   return {"ok":false,"error":"invalid_preset"}
  if m==4 and not item.has("keyframes"):
   return {"ok":false,"error":"invalid_keyframes"}
  if not number(length) or length<1 or length>15 or floor(length)!=length:
   return {"ok":false,"error":"invalid_duration"}
  if not number(rate) or not float(rate) in RATES:
   return {"ok":false,"error":"invalid_speed"}
  var has_pose=item.has("pose")
  var pose_yaw=0.0
  var pose_pitch=0.0
  var pose_dist=0.0
  var has_focus=false
  var pose_focus=origin
  if has_pose:
   var p=item.get("pose")
   if not p is Dictionary:return {"ok":false,"error":"invalid_shot"}
   if not p.has("yaw") or not p.has("pitch") or not p.has("distance"):
    return {"ok":false,"error":"invalid_shot"}
   var py=p.get("yaw")
   var pp=p.get("pitch")
   var pd=p.get("distance")
   if not number(py) or not number(pp) or not number(pd) or float(pd)<0.5:
    return {"ok":false,"error":"invalid_shot"}
   pose_yaw=float(py)
   pose_pitch=clampf(float(pp),-1.51,1.51)
   pose_dist=float(pd)
   if p.has("focus"):
    var fc=p.get("focus")
    if not fc is Array or fc.size()!=3 or not number(fc[0]) or not number(fc[1]) or not number(fc[2]):
     return {"ok":false,"error":"invalid_shot"}
    pose_focus=Vector3(float(fc[0]),float(fc[1]),float(fc[2]))
    has_focus=true
  var frame_val=item.get("frame")
  var f=-1
  if frame_val is String and frame_val=="custom":
   if not has_pose:return {"ok":false,"error":"invalid_preset"}
   f=-1
  else:
   f=FRAMES.find(frame_val)
   if f<0:return {"ok":false,"error":"invalid_preset"}
  var id=item.get("unit","")
  if not id is String or (k==0 and id!=""):return {"ok":false,"error":"invalid_id"}
  var shot_k=k
  var unit=null
  if k!=0:
   if not lists.has(k):lists[k]=rig.candidates(api,k)
   var cands: Array=lists[k]
   if not id.is_empty():
    for u in cands:
     if str(u.get_instance_id())==id:
      unit=u
      break
   if unit==null:
    if not cands.is_empty():
     unit=cands[0]
     if not id.is_empty():reassigned+=1
    else:
     shot_k=0
     reassigned+=1
  var preset_idx=f if f>=0 else 0
  var preset=rig.SHOTS[k][preset_idx]
  var offset: Vector3=preset[0]
  var fov=item.get("fov",preset[1])
  if not number(fov) or fov<20 or fov>85:return {"ok":false,"error":"invalid_fov"}
  var fov_end=item.get("fov_end",fov)
  if not number(fov_end) or fov_end<20 or fov_end>85:return {"ok":false,"error":"invalid_fov"}
  var orbit_dir=item.get("orbit_dir",1)
  if not number(orbit_dir) or (float(orbit_dir)!=1.0 and float(orbit_dir)!=-1.0):
   return {"ok":false,"error":"invalid_orbit_dir"}
  var easing_name=item.get("easing","smooth")
  if not easing_name is String or not easing_name in EASINGS:
   return {"ok":false,"error":"invalid_easing"}
  var spline_name=item.get("spline","catmull_rom")
  if not spline_name is String or not spline_name in SPLINES:
   return {"ok":false,"error":"invalid_spline"}
  var trig_name=item.get("trigger","")
  if not trig_name is String or not trig_name in TRIGGERS:
   return {"ok":false,"error":"invalid_trigger"}
  var final_yaw=pose_yaw if has_pose else atan2(offset.x,offset.z)
  var final_pitch=pose_pitch if has_pose else asin(offset.y/offset.length())
  var final_dist=pose_dist if has_pose else offset.length()
  var shot_focus=(pose_focus if has_focus else origin) if shot_k==0 else unit.global_position+Vector3.UP*rig.HEIGHTS[shot_k]
  var kfs=[]
  if item.has("keyframes"):
   var kf_res=_validate_keyframes(item.get("keyframes"),shot_focus if shot_k==0 else Vector3.ZERO,float(fov),float(rate))
   if kf_res.error!="ok":return {"ok":false,"error":kf_res.error}
   kfs=kf_res.value
  pending.append({"kind":shot_k,"unit":unit,"focus":shot_focus,"frame":f,
   "yaw":final_yaw,"pitch":final_pitch,"distance":final_dist,
   "fov":float(fov),"fov_end":float(fov_end),
   "orbit_dir":int(orbit_dir),"easing":easing_name,
   "spline":spline_name,"keyframes":kfs,"trigger":trig_name,
   "seconds":int(length),"speed":float(rate),"motion":m})
 shots=pending
 audio_plan=audio_check.value
 events_plan=events_check.value
 _reaction={}
 event_cuts=0
 last_event={}
 playing=false
 recoveries=0
 cue(0)
 return {"ok":true,"reassigned":reassigned}

func list_sequences() -> Array:
 var result=[]
 var global_dir=ProjectSettings.globalize_path(SEQUENCES_DIR)
 var dir=DirAccess.open(global_dir)
 if dir==null:return result
 dir.list_dir_begin()
 var name=dir.get_next()
 while not name.is_empty():
  if not dir.current_is_dir():
   var lower=name.to_lower()
   if lower.ends_with(".json") and not lower.ends_with(".tmp"):
    result.append(name.left(name.length()-5))
  name=dir.get_next()
 dir.list_dir_end()
 result.sort()
 return result

func save_sequence_file(raw_name: String) -> Dictionary:
 if shots.is_empty():return {"ok":false,"error":"missing"}
 var stem=sanitize_sequence_name(raw_name)
 if stem.is_empty():
  var dt=Time.get_datetime_dict_from_system(true)
  stem="sequence_%04d%02d%02d_%02d%02d%02d"%[dt.year,dt.month,dt.day,dt.hour,dt.minute,dt.second]
 var global_dir=ProjectSettings.globalize_path(SEQUENCES_DIR)
 if DirAccess.make_dir_recursive_absolute(global_dir)!=OK:
  return {"ok":false,"error":"seq_save_failed"}
 var dst=SEQUENCES_DIR+stem+".json"
 var tmp=dst+".tmp"
 var global_tmp=ProjectSettings.globalize_path(tmp)
 var global_dst=ProjectSettings.globalize_path(dst)
 var text=JSON.stringify(export_sequence(),"\t")
 var stream=FileAccess.open(tmp,FileAccess.WRITE)
 if stream==null:return {"ok":false,"error":"seq_save_failed"}
 stream.store_string(text)
 stream.close()
 var renamed=false
 for attempt in 3:
  if DirAccess.rename_absolute(global_tmp,global_dst)==OK:
   renamed=true
   break
 if not renamed:
  var direct=FileAccess.open(dst,FileAccess.WRITE)
  if direct!=null:
   direct.store_string(text)
   direct.close()
   renamed=true
  if FileAccess.file_exists(tmp):
   DirAccess.remove_absolute(global_tmp)
 if not renamed:return {"ok":false,"error":"seq_save_failed"}
 return {"ok":true,"name":stem,"path":global_dst}

func load_sequence_file(raw_name: String) -> Dictionary:
 var stem=sanitize_sequence_name(raw_name)
 if stem.is_empty():return {"ok":false,"error":"seq_not_found"}
 var path=SEQUENCES_DIR+stem+".json"
 if not FileAccess.file_exists(path):return {"ok":false,"error":"seq_not_found"}
 var f=FileAccess.open(path,FileAccess.READ)
 if f==null:return {"ok":false,"error":"seq_load_failed"}
 if f.get_length()>MAX_SEQUENCE_BYTES:
  f.close()
  return {"ok":false,"error":"seq_invalid"}
 var content=f.get_as_text()
 f.close()
 var decoder=JSON.new()
 if decoder.parse(content)!=OK:
  return {"ok":false,"error":"seq_invalid"}
 var res=import_sequence(decoder.data)
 if not res.ok:return res
 return {"ok":true,"name":stem,"reassigned":res.reassigned}
