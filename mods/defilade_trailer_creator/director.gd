extends RefCounted

# A shot stores a pose, never a copy of the battle. Both editors use the same cuts.
const KINDS=["free","infantry","vehicle","air"]
const FRAMES=["wide","action","close"]
const MOVES=["hold","push","orbit","pull"]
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
var _base_yaw=0.0
var rig
var api

func setup(camera_rig,a):
 rig=camera_rig
 api=a

func snapshot():
 return {"kind":rig.group,"unit":rig.subject,"focus":rig.focus,"frame":rig.framing,
  "yaw":rig.yaw,"pitch":rig.pitch,"distance":rig.distance,"fov":rig.lens.fov,
  "fov_end":rig.lens.fov,"orbit_dir":1,"easing":"smooth",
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
 else:
  rig.group=kind
  rig.subject=unit
  rig.framing=s.frame
  if kind!=0:
   target_focus=unit.global_position+Vector3.UP*rig.HEIGHTS[kind]
  rig.focus=target_focus
  rig._target_focus=target_focus
  rig._sync_heading()
 motion=s.motion
 seconds=s.seconds
 speed=s.speed
 _base_yaw=s.yaw
 if not held and s.frame>=0 and kind!=0:
  _base_yaw=rig.best_slope_yaw(s.yaw,s.pitch,s.distance,target_focus)
 rig.yaw=_base_yaw
 animate(0.0,0.0)
 return true

func animate(t, dt: float = 0.0):
 if index<0 or index>=shots.size():return
 var s=shots[index]
 var clamped=clampf(t,0.0,1.0)
 var e=ease_value(clamped,s.get("easing","smooth"))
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
 if shots.is_empty():return false
 if recovery_mode=="stop":
  for s in shots:
   if s.kind!=0 and not rig.valid_unit(s.unit):return false
 playing=cue(0,recovery_mode!="stop")
 return playing

func tick(dt):
 elapsed+=dt
 if elapsed>=seconds:
  if index+1>=shots.size():
   animate(1.0,0.0)
   return "done"
  if not cue(index+1,recovery_mode!="stop"):return "lost"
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
  result.append(entry)
 return result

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

# Validate the complete take before touching the timeline or moving the camera.
func load_plan(data, audio_spec = null):
 if not data is Array or data.size()<1 or data.size()>LIMIT:return "expected_1_to_12_shots"
 var audio_check=validate_audio(audio_spec)
 if audio_check.error!="ok":return audio_check.error
 var pending=[]
 var lists={}
 var origin=rig.focus
 for item in data:
  if not item is Dictionary:return "invalid_shot"
  for key in item:
   if not key in ["kind","unit","frame","motion","seconds","speed","fov","fov_end","orbit_dir","easing"]:return "unknown_field"
  var k=KINDS.find(item.get("kind"))
  var f=FRAMES.find(item.get("frame"))
  var m=MOVES.find(item.get("motion","hold"))
  var length=item.get("seconds",4)
  var rate=item.get("speed",1.0)
  if k<0 or f<0 or m<0:return "invalid_preset"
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
  var shot_focus=origin if k==0 else unit.global_position+Vector3.UP*rig.HEIGHTS[k]
  pending.append({"kind":k,"unit":unit,"focus":shot_focus,"frame":f,
   "yaw":atan2(offset.x,offset.z),"pitch":asin(offset.y/offset.length()),
   "distance":offset.length(),"fov":float(fov),"fov_end":float(fov_end),
   "orbit_dir":int(orbit_dir),"easing":easing_name,
   "seconds":int(length),"speed":float(rate),"motion":m})
 shots=pending
 audio_plan=audio_check.value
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
  out.append({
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
  })
 var doc={"version":"0.3.0","shots":out}
 if not audio_plan.is_empty():
  doc["audio"]=audio_plan.duplicate(true)
 return doc

func import_sequence(payload) -> Dictionary:
 if not payload is Dictionary:return {"ok":false,"error":"seq_invalid"}
 var data=payload.get("shots")
 if not data is Array or data.size()<1 or data.size()>LIMIT:
  return {"ok":false,"error":"expected_1_to_12_shots"}
 var audio_check=validate_audio(payload.get("audio",null))
 if audio_check.error!="ok":
  return {"ok":false,"error":audio_check.error}
 var pending=[]
 var lists={}
 var origin=rig.focus if rig!=null else Vector3.ZERO
 var reassigned=0
 var allowed=["kind","unit","frame","motion","seconds","speed","fov","fov_end","orbit_dir","easing","pose"]
 for item in data:
  if not item is Dictionary:return {"ok":false,"error":"invalid_shot"}
  for key in item:
   if not key in allowed:return {"ok":false,"error":"unknown_field"}
  var k=KINDS.find(item.get("kind"))
  var m=MOVES.find(item.get("motion","hold"))
  var length=item.get("seconds",4)
  var rate=item.get("speed",1.0)
  if k<0 or m<0:return {"ok":false,"error":"invalid_preset"}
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
  var final_yaw=pose_yaw if has_pose else atan2(offset.x,offset.z)
  var final_pitch=pose_pitch if has_pose else asin(offset.y/offset.length())
  var final_dist=pose_dist if has_pose else offset.length()
  var shot_focus=(pose_focus if has_focus else origin) if shot_k==0 else unit.global_position+Vector3.UP*rig.HEIGHTS[shot_k]
  pending.append({"kind":shot_k,"unit":unit,"focus":shot_focus,"frame":f,
   "yaw":final_yaw,"pitch":final_pitch,"distance":final_dist,
   "fov":float(fov),"fov_end":float(fov_end),
   "orbit_dir":int(orbit_dir),"easing":easing_name,
   "seconds":int(length),"speed":float(rate),"motion":m})
 shots=pending
 audio_plan=audio_check.value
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
