extends RefCounted

# Asynchronous viewport frame capture and audio/NLE cue-sheet writer.
# Runs image resizing and disk encoding on a worker thread so playback stays smooth.
const TAKES_DIR="user://defilade_trailer_creator/takes/"
const MAX_QUEUE=8

var active := false
var take_dir := ""
var take_id := ""
var target_fps := 30
var max_height := 1080
var fmt := "jpg"
var frames_captured := 0
var dropped := 0
var elapsed := 0.0
var _sim_time := 0.0
var _next_capture := 0.0
var _last_shot := -1
var _last_speed := -1.0
var _last_event_cuts := 0
var _frame_log := []
var _markers := []
var _audio_spec := {}
var _global_dir := ""
var _thread: Thread
var _mutex: Mutex
var _sem: Semaphore
var _queue := []
var _stop_worker := false
var _write_errors := 0

func configure(fps_opt: String, height_opt: String, fmt_opt: String):
 var fps_val=int(fps_opt)
 target_fps=fps_val if fps_val in [24,30,60] else 30
 match height_opt.strip_edges().to_lower():
  "source":max_height=0
  "720p":max_height=720
  _:max_height=1080
 fmt="png" if fmt_opt.strip_edges().to_lower()=="png" else "jpg"

func _timestamp_id() -> String:
 var dt=Time.get_datetime_dict_from_system(true)
 var suffix=Crypto.new().generate_random_bytes(3).hex_encode()
 return "take_%04d%02d%02d_%02d%02d%02d_%s"%[dt.year,dt.month,dt.day,dt.hour,dt.minute,dt.second,suffix]

func start(director_ref) -> Dictionary:
 if active:return {"ok":false,"error":"busy"}
 if DisplayServer.get_name()=="headless":return {"ok":false,"error":"no_renderer"}
 take_id=_timestamp_id()
 take_dir=TAKES_DIR+take_id+"/"
 _global_dir=ProjectSettings.globalize_path(take_dir)
 if DirAccess.make_dir_recursive_absolute(_global_dir)!=OK:
  take_dir=""
  _global_dir=""
  return {"ok":false,"error":"record_failed"}
 active=true
 frames_captured=0
 dropped=0
 elapsed=0.0
 _sim_time=0.0
 _next_capture=0.0
 _last_shot=-1
 _last_speed=-1.0
 _last_event_cuts=0
 _frame_log=[]
 _markers=[]
 _write_errors=0
 _queue=[]
 _stop_worker=false
 _audio_spec=director_ref.audio_plan.duplicate(true) if director_ref!=null and director_ref.get("audio_plan") is Dictionary else {}
 note_event("start","take_start",0,director_ref.speed if director_ref!=null else 1.0)
 _mutex=Mutex.new()
 _sem=Semaphore.new()
 _thread=Thread.new()
 if _thread.start(_worker_loop)!=OK:
  active=false
  _thread=null
  return {"ok":false,"error":"record_failed"}
 return {"ok":true,"take_dir":_global_dir,"take_id":take_id}

func note_event(kind: String, label: String, shot_idx: int, speed: float):
 _markers.append({
  "t":snappedf(elapsed,0.001),
  "sim_t":snappedf(_sim_time,0.001),
  "kind":kind,
  "label":label,
  "shot":shot_idx+1,
  "speed":speed
 })

func step(dt: float, host, director_ref):
 if not active or not is_instance_valid(host) or director_ref==null:return
 elapsed+=maxf(0.0,dt)
 _sim_time+=maxf(0.0,dt)*float(director_ref.speed)
 if director_ref.index!=_last_shot:
  _last_shot=director_ref.index
  var label="shot_%02d"%(_last_shot+1)
  note_event("cut",label,_last_shot,director_ref.speed)
 if absf(float(director_ref.speed)-_last_speed)>0.05:
  _last_speed=float(director_ref.speed)
  note_event("speed","%sx"%String.num(_last_speed,2),director_ref.index,_last_speed)
 var cur_ev_cuts=int(director_ref.get("event_cuts"))
 if cur_ev_cuts!=_last_event_cuts:
  _last_event_cuts=cur_ev_cuts
  var ev_info=director_ref.get("last_event")
  var ev_label="%s:%s"%[str(ev_info.get("type","event")),str(ev_info.get("label",""))] if ev_info is Dictionary else "event"
  note_event("event",ev_label,director_ref.index,director_ref.speed)
 if elapsed<_next_capture:return
 var interval=1.0/float(target_fps)
 _next_capture=maxf(_next_capture+interval,elapsed+interval*0.25)
 var vp=host.get_viewport()
 if not is_instance_valid(vp):return
 var tex=vp.get_texture()
 if tex==null:return
 var img=tex.get_image()
 if img==null or img.is_empty():return
 _mutex.lock()
 var full=_queue.size()>=MAX_QUEUE
 if not full:
  frames_captured+=1
  var fname="frame_%06d.%s"%[frames_captured,fmt]
  _frame_log.append({
   "file":fname,
   "t":elapsed,
   "shot":director_ref.index+1,
   "speed":float(director_ref.speed),
   "fov":snappedf(host.rig.lens.fov,0.1) if host.rig!=null and is_instance_valid(host.rig.lens) else 0.0
  })
  _queue.append({"path":_global_dir.path_join(fname),"img":img,"max_h":max_height,"fmt":fmt})
  _mutex.unlock()
  _sem.post()
 else:
  dropped+=1
  _mutex.unlock()

func _worker_loop():
 while true:
  _sem.wait()
  _mutex.lock()
  if _queue.is_empty():
   var done=_stop_worker
   _mutex.unlock()
   if done:break
   continue
  var item=_queue.pop_front()
  _mutex.unlock()
  var img: Image=item.img
  var mh: int=item.max_h
  if mh>0 and img.get_height()>mh:
   var nw=maxi(2,int(round(img.get_width()*float(mh)/float(img.get_height())))&(~1))
   var nh=maxi(2,mh&(~1))
   img.resize(nw,nh,Image.INTERPOLATE_BILINEAR)
  elif (img.get_width()&1)!=0 or (img.get_height()&1)!=0:
   var ew=maxi(2,img.get_width()&(~1))
   var eh=maxi(2,img.get_height()&(~1))
   img.resize(ew,eh,Image.INTERPOLATE_BILINEAR)
  var err=img.save_png(item.path) if item.fmt=="png" else img.save_jpg(item.path,0.92)
  if err!=OK:
   _mutex.lock()
   _write_errors+=1
   _mutex.unlock()

func _format_tc(seconds: float, sep: String = ".") -> String:
 var total_ms=maxi(0,int(round(seconds*1000.0)))
 var ms=total_ms%1000
 var total_s=int(total_ms/1000)
 var s=total_s%60
 var m=int(total_s/60)%60
 var h=int(total_s/3600)
 return "%02d:%02d:%02d%s%03d"%[h,m,s,sep,ms]

func _csv_cell(value: String) -> String:
 if value.find(",")>=0 or value.find("\"")>=0 or value.find("\n")>=0:
  return "\""+value.replace("\"","\"\"")+"\""
 return value

func write_cue_sheets(global_dir: String, meta: Dictionary, frame_entries: Array) -> bool:
 if DirAccess.make_dir_recursive_absolute(global_dir)!=OK:return false
 var ok=true
 # 1. FFmpeg concat demuxer manifest (variable frame pacing preserved)
 var ff_lines=["ffconcat version 1.0"]
 var total_dur=maxf(0.0,float(meta.get("duration",0.0)))
 var fps_fallback=1.0/maxf(1.0,float(meta.get("fps",30)))
 var last_file=""
 for i in frame_entries.size():
  var entry=frame_entries[i]
  var dur=fps_fallback
  if entry.has("duration"):
   dur=maxf(0.001,float(entry.duration))
  elif i+1<frame_entries.size():
   dur=maxf(0.001,float(frame_entries[i+1].t)-float(entry.t))
  else:
   dur=maxf(fps_fallback,total_dur-float(entry.t))
  last_file=str(entry.file)
  ff_lines.append("file '%s'"%last_file.replace("'","'\\''"))
  ff_lines.append("duration %.6f"%dur)
 if not last_file.is_empty():
  # Repeat final frame per FFmpeg concat specification so its duration is held.
  ff_lines.append("file '%s'"%last_file.replace("'","'\\''"))
 var ff=FileAccess.open(global_dir.path_join("frames.ffconcat"),FileAccess.WRITE)
 if ff!=null:
  ff.store_string("\n".join(ff_lines)+"\n")
  ff.close()
 else:ok=false

 # 2. Complete take manifest (JSON)
 var jf=FileAccess.open(global_dir.path_join("take.json"),FileAccess.WRITE)
 if jf!=null:
  jf.store_string(JSON.stringify(meta,"\t"))
  jf.close()
 else:ok=false

 # 3. NLE CSV marker sheet
 var markers: Array=meta.get("markers",[])
 var csv_lines=["Timecode,Seconds,SimSeconds,Kind,Shot,Speed,Label"]
 for m in markers:
  var mt=float(m.get("t",0.0))
  var mst=float(m.get("sim_t",0.0))
  csv_lines.append("%s,%.3f,%.3f,%s,%d,%.2f,%s"%[
   _format_tc(mt,"."),
   mt,
   mst,
   _csv_cell(str(m.get("kind","marker"))),
   int(m.get("shot",0)),
   float(m.get("speed",1.0)),
   _csv_cell(str(m.get("label","")))
  ])
 var cf=FileAccess.open(global_dir.path_join("markers.csv"),FileAccess.WRITE)
 if cf!=null:
  cf.store_string("\n".join(csv_lines)+"\n")
  cf.close()
 else:ok=false

 # 4. SRT subtitle cue sheet
 var srt_lines=[]
 for i in markers.size():
  var m=markers[i]
  var st=maxf(0.0,float(m.get("t",0.0)))
  var et=st+2.0
  if i+1<markers.size():
   et=clampf(float(markers[i+1].get("t",et)),st+0.25,st+2.0)
  srt_lines.append(str(i+1))
  srt_lines.append("%s --> %s"%[_format_tc(st,","),_format_tc(et,",")])
  srt_lines.append("[%s] Shot %02d (%sx) %s"%[str(m.get("kind","marker")),int(m.get("shot",0)),String.num(float(m.get("speed",1.0)),2),str(m.get("label",""))])
  srt_lines.append("")
 var sf=FileAccess.open(global_dir.path_join("markers.srt"),FileAccess.WRITE)
 if sf!=null:
  sf.store_string("\n".join(srt_lines))
  sf.close()
 else:ok=false
 return ok

func finish(reason: String, director_ref) -> Dictionary:
 if not active:return {}
 active=false
 note_event("end",reason,director_ref.index if director_ref!=null else 0,director_ref.speed if director_ref!=null else 1.0)
 if _mutex!=null and _sem!=null and _thread!=null:
  _mutex.lock()
  _stop_worker=true
  _mutex.unlock()
  _sem.post()
  if _thread.is_started():_thread.wait_to_finish()
 var err_count=_write_errors
 var meta={
  "version":"0.5.0",
  "take_id":take_id,
  "reason":reason,
  "fps":target_fps,
  "format":fmt,
  "frames":frames_captured,
  "dropped":dropped,
  "write_errors":err_count,
  "duration":snappedf(elapsed,0.001),
  "sim_duration":snappedf(_sim_time,0.001),
  "shots":director_ref.plan_info() if director_ref!=null else [],
  "markers":_markers,
  "audio":_audio_spec
 }
 write_cue_sheets(_global_dir,meta,_frame_log)
 _thread=null
 _mutex=null
 _sem=null
 _queue=[]
 return {
  "take_dir":_global_dir,
  "take_id":take_id,
  "frames":frames_captured,
  "dropped":dropped,
  "write_errors":err_count,
  "duration":meta.duration,
  "markers":_markers.size()
 }
