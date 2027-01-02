extends RefCounted

# Local mailbox for one director. Only process messages while the player opts in.
const DIR="user://defilade_trailer_creator/"
var session=""
var brief=""
var last_message="enabled"
var last_id=""
var next_poll=0
var report=""
var allow_stills=false
var pending=false

func publish(file,data):
 var tmp=DIR+file+".tmp"
 var global_tmp=ProjectSettings.globalize_path(tmp)
 var global_dst=ProjectSettings.globalize_path(DIR+file)
 var payload=JSON.stringify(data)
 var stream=FileAccess.open(tmp,FileAccess.WRITE)
 if stream==null:return false
 stream.store_string(payload)
 stream.close()
 for attempt in 3:
  if DirAccess.rename_absolute(global_tmp,global_dst)==OK:return true
 # Fallback for transient Windows file locks while an external reader polls response.json
 var direct=FileAccess.open(DIR+file,FileAccess.WRITE)
 var ok=false
 if direct!=null:
  direct.store_string(payload)
  direct.close()
  ok=true
 if FileAccess.file_exists(tmp):DirAccess.remove_absolute(global_tmp)
 return ok

func sync_language(locale):
 return publish("session.json",{"session":session,"version":"0.5.0","language":locale})

func open(locale):
 if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))!=OK:return false
 session=Crypto.new().generate_random_bytes(12).hex_encode()
 last_id=""
 clear_still()
 report="ready"
 last_message="enabled"
 if not sync_language(locale):
  session=""
  return false
 return true

func clear_still():
 if FileAccess.file_exists(DIR+"preview.jpg"):
  DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR+"preview.jpg"))

func close():
 if session.is_empty():return
 allow_stills=false
 clear_still()
 session=""
 for name in ["session.json","request.json","response.json"]:
  if FileAccess.file_exists(DIR+name):DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR+name))

func poll(host):
 if session.is_empty() or Time.get_ticks_msec()<next_poll:return
 next_poll=Time.get_ticks_msec()+200
 var file=DIR+"request.json"
 if not FileAccess.file_exists(file):return
 var input=FileAccess.open(file,FileAccess.READ)
 if input==null:return
 var req=null
 if input.get_length()<=32768:
  var decoder=JSON.new()
  if decoder.parse(input.get_as_text())==OK:req=decoder.data
 input.close()
 DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
 if not req is Dictionary or req.get("session")!=session:return
 var id=req.get("id")
 if not id is String or id.length()!=32 or not id.is_valid_hex_number(false) or id==last_id:return
 last_id=id
 var op=req.get("op")
 var d=host.director
 var result="unknown_command"
 if op=="status":result="ok"
 elif op=="stop":
  host.stop("stopped")
  result="ok"
 elif d.playing:result="busy"
 elif op=="preview":
  var n=req.get("index")
  if not allow_stills:result="stills_disabled"
  elif DisplayServer.get_name()=="headless":result="no_renderer"
  elif not d.number(n) or n<1 or n>d.shots.size() or floor(n)!=n:result="invalid_index"
  elif not d.cue(int(n)-1):result="unit_unavailable"
  else:
   var token=session
   pending=true
   clear_still()
   host.stop("preview")
   host.preview(true)
   for i in 3:await RenderingServer.frame_post_draw
   pending=false
   if token!=session or not is_instance_valid(host) or not host.active or not is_instance_valid(host.ui):return
   result="cancelled"
   if host.clean and allow_stills:
    var img=host.get_viewport().get_texture().get_image()
    if img and not img.is_empty():
     if img.get_width()>1280:img.resize(1280,maxi(1,roundi(img.get_height()*1280.0/img.get_width())),Image.INTERPOLATE_LANCZOS)
     result="ok" if img.save_jpg(DIR+"preview.jpg",0.9)==OK else "write_failed"
   host.preview(false)
   host.refresh()
 elif op=="plan":
  result=d.load_plan(req.get("shots"),req.get("audio",null),req.get("events",null))
  if result=="ok":
   host.stop("loaded")
 elif op=="play":
  result="ok" if host.play(false) else "no_valid_sequence"
 elif op=="record":
  if DisplayServer.get_name()=="headless":result="no_renderer"
  else:result="ok" if host.play(true) else "no_valid_sequence"
 last_message="op_"+str(op) if result=="ok" else result
 var message=host.words.get(last_message,host.words.unknown_command)
 host.ui.bridge_info.text=message
 var camera_info={}
 if host.rig!=null and is_instance_valid(host.rig.lens):
  camera_info={"fov":host.rig.lens.fov,"distance":host.rig.distance}
 var is_recording=host.recorder!=null and host.recorder.active
 publish("response.json",{"session":session,"id":id,"result":result,
  "language":host.locale,"message":message,"brief":brief,"allow_stills":allow_stills,"state":report,"playing":d.playing,"recording":is_recording,"index":d.index+1,
  "recoveries":d.recoveries,"recovery_mode":d.recovery_mode,"camera":camera_info,"has_audio":not d.audio_plan.is_empty(),"events_enabled":d._events_active(),"has_events":not d.events_plan.is_empty(),"event_cuts":d.event_cuts,"last_take":host.last_take,
  "shots":d.plan_info(),"units":d.inventory()})
