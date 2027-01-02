extends Node

var api
var game
var original
var rig
var director
var ui
var link
var recorder
const OPTIONS=["Auto","English","Español"]
const RECOVERY_OPTIONS=["Recover","Hold","Stop"]
const OCCLUSION_OPTIONS=["Off","On"]
const EVENT_OPTIONS=["Off","On"]
const EVENT_HOLD_OPTIONS=["2s","3s","4s"]
const FPS_OPTIONS=["24","30","60"]
const HEIGHT_OPTIONS=["Source","1080p","720p"]
const FORMAT_OPTIONS=["JPG","PNG"]
var record_armed=false
var last_take={}
var locales
var words
var preference="Auto"
var locale="en"
var active=false
var ai=false
var clean=false
var saved={}
var last_tick=0
var note=""
var dragging=false
var retained=[]
var last_game_id=0
var modules={}

func _mod_init(a):
 api=a
 process_mode=PROCESS_MODE_ALWAYS
 set_process(false)
 api.register_setting("language",{"type":"choice","label":"Language / Idioma","options":["Auto","Español","English"],"default":"Auto"})
 api.register_setting("recover_lost",{"type":"choice","label":"Lost unit / Unidad perdida","options":RECOVERY_OPTIONS,"default":"Recover"})
 api.register_setting("avoid_occlusion",{"type":"choice","label":"Avoid buildings / Evitar edificios","options":OCCLUSION_OPTIONS,"default":"Off"})
 api.register_setting("event_director",{"type":"choice","label":"Event director / Director de eventos","options":EVENT_OPTIONS,"default":"Off"})
 api.register_setting("event_hold",{"type":"choice","label":"Event min hold / Duración mín. evento","options":EVENT_HOLD_OPTIONS,"default":"3s"})
 api.register_setting("capture_fps",{"type":"choice","label":"Capture FPS / FPS captura","options":FPS_OPTIONS,"default":"30"})
 api.register_setting("capture_height",{"type":"choice","label":"Capture size / Tamaño captura","options":HEIGHT_OPTIONS,"default":"1080p"})
 api.register_setting("capture_format",{"type":"choice","label":"Capture format / Formato captura","options":FORMAT_OPTIONS,"default":"JPG"})
 locales=api.load_json("locales.json",{})
 if not locales is Dictionary or not locales.get("en") is Dictionary or not locales.get("es") is Dictionary:
  set_process_input(false)
  api.notify("Missing translations / Faltan traducciones · locales.json","error",6)
  return
 language()
 api.on("match_ended",ended)
 api.on("match_started",hint)
 for part in ["rig","director","panel","bridge","recorder","spline","events"]:
  modules[part]=api.load_script(part+".gd")
  if modules[part]==null:
   set_process_input(false)
   api.notify(words.load_failed%(part+".gd"),"error",6)
   return

func language():
 preference=api.get_setting("language","Auto")
 if preference not in OPTIONS:preference="Auto"
 var code=api.get_game_language() if preference=="Auto" else preference
 locale="es" if code.strip_edges().to_lower().begins_with("es") else "en"
 words=locales[locale]

func recovery_mode():
 var choice=str(api.get_setting("recover_lost","Recover")).strip_edges().to_lower()
 if choice in ["recover","hold","stop"]:return choice
 return "recover"

func occlusion_enabled() -> bool:
 return str(api.get_setting("avoid_occlusion","Off")).strip_edges().to_lower()=="on"

func event_director_enabled() -> bool:
 return str(api.get_setting("event_director","Off")).strip_edges().to_lower()=="on"

func event_hold_seconds() -> float:
 var raw=str(api.get_setting("event_hold","3s")).strip_edges().to_lower().trim_suffix("s")
 var val=float(raw)
 return clampf(val if val>=1.0 else 3.0,1.0,10.0)

func build_panel():
 ui=modules.panel.new()
 add_child(ui)
 ui.setup(words,preference)
 ui.action.connect(action)

func change_language(option):
 if option!=preference:api.set_setting("language",option)
 language()
 # Keep the shot list, camera and agent session alive. Only the controls are rebuilt.
 var was_clean=clean
 var old=ui
 old.hide()
 build_panel()
 ui.brief.text=old.brief.text
 ui.brief.set_caret_line(old.brief.get_caret_line())
 ui.brief.set_caret_column(old.brief.get_caret_column())
 ui.file_name.text=old.file_name.text
 ui.file_name.caret_column=old.file_name.caret_column
 old.queue_free()
 if director!=null:
  director.recovery_mode=recovery_mode()
  director.event_hold=event_hold_seconds()
 if rig!=null:rig.avoid_occlusion=occlusion_enabled()
 if was_clean:preview(true)
 if ai:
  ui.buttons.permission.set_pressed_no_signal(link.allow_stills)
  ui.buttons.permission.text=words.allow_yes if link.allow_stills else words.allow_no
  ui.bridge_info.text=words.get(link.last_message,words.enabled)
  if not link.sync_language(locale):
   ui.bridge_info.text=words.link_failed
 refresh()

func hint(_g=null):
 if api.where()=="both" and not api.is_online_mp():
  language()
  api.notify(words.hint)

func ended(_g=null):
 leave()
 retained=[]
 last_game_id=0

func _mod_unload():
 ended()
 set_process_input(false)

func _exit_tree():
 leave()

func blocked():
 if api==null or api.where()!="both" or api.is_online_mp() or not api.is_in_match():return true
 if not is_instance_valid(game) or api.get_game()!=game or game.get("match_over")==true:return true
 var se=api.get_se()
 if is_instance_valid(se):
  var menu=se.get("_mod_menu")
  if is_instance_valid(menu) and menu.get("_is_open")==true:return true
 var pause_menu=game.get("pause_menu")
 return is_instance_valid(pause_menu) and pause_menu.get("is_open")==true

func enter():
 if active:return
 language()
 game=api.get_game()
 original=get_viewport().get_camera_3d()
 if blocked() or get_tree().paused or not is_instance_valid(original) or game.get("arena")==null:
  api.notify(words.match_required)
  return
 saved={"mask":get_viewport().canvas_cull_mask,"mouse":Input.mouse_mode,"time":Engine.time_scale,"paused":get_tree().paused}
 rig=modules.rig.new()
 rig.avoid_occlusion=occlusion_enabled()
 rig.start(game,original)
 director=modules.director.new()
 director.setup(rig,api,modules.spline,modules.events.new())
 director.recovery_mode=recovery_mode()
 director.events_armed=event_director_enabled()
 director.event_hold=event_hold_seconds()
 recorder=modules.recorder.new()
 record_armed=false
 if game.get_instance_id()!=last_game_id:retained=[]
 last_game_id=game.get_instance_id()
 director.shots=retained
 director.index=0 if not retained.is_empty() else -1
 link=modules.bridge.new()
 build_panel()
 active=true
 ai=false
 get_tree().paused=true
 preview(false)
 last_tick=Time.get_ticks_usec()
 set_process(true)
 refresh()

func leave():
 if not active:return
 active=false
 set_process(false)
 if director!=null:retained=director.shots
 if recorder!=null and recorder.active:last_take=recorder.finish("aborted",director)
 if link!=null:link.close()
 record_armed=false
 dragging=false
 if is_instance_valid(ui):
  ui.hide()
  ui.queue_free()
 if rig!=null and is_instance_valid(rig.lens):rig.lens.queue_free()
 if is_instance_valid(original) and original.is_inside_tree():original.make_current()
 var vp=get_viewport()
 if is_instance_valid(vp) and saved.has("mask"):vp.canvas_cull_mask=saved.mask
 if saved.has("mouse"):Input.mouse_mode=saved.mouse
 if saved.has("time"):Engine.time_scale=saved.time
 var tree=get_tree()
 if is_instance_valid(tree) and saved.has("paused"):tree.paused=saved.paused
 director=null
 rig=null
 link=null
 recorder=null
 ui=null

func preview(on):
 if on:
  ui.brief.release_focus()
  ui.file_name.release_focus()
 clean=on
 dragging=false
 ui.visible=not on
 get_viewport().canvas_cull_mask=0 if on else ui.MASK
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN if on else Input.MOUSE_MODE_VISIBLE

func refresh(message=""):
 note=message
 if note=="":
  note=words.paused if get_tree().paused else words.live
  note+=words.escape
 ui.update_view(director,ai,get_tree().paused,note,record_armed)

func play(record_now: bool = false):
 director.recovery_mode=recovery_mode()
 director.event_hold=event_hold_seconds()
 rig.avoid_occlusion=occlusion_enabled()
 var will_record=(record_now or record_armed) and recorder!=null
 if will_record:
  recorder.configure(
   str(api.get_setting("capture_fps","30")),
   str(api.get_setting("capture_height","1080p")),
   str(api.get_setting("capture_format","JPG"))
  )
  var rec_res=recorder.start(director)
  if not rec_res.ok:
   refresh(words.get(rec_res.error,words.record_failed))
   return false
 if not director.begin():
  if recorder!=null and recorder.active:last_take=recorder.finish("aborted",director)
  refresh(words.missing)
  return false
 link.report="recording" if (recorder!=null and recorder.active) else "playing"
 preview(true)
 Engine.time_scale=director.speed
 get_tree().paused=false
 last_tick=Time.get_ticks_usec()
 return true

func stop(reason):
 director.playing=false
 get_tree().paused=true
 preview(false)
 var saved_take={}
 if recorder!=null and recorder.active:
  saved_take=recorder.finish(reason,director)
  last_take=saved_take
  record_armed=false
 link.report=reason
 if reason=="lost":
  rig.detach()
  refresh(words.lost_review)
 elif reason=="loaded":refresh(words.loaded)
 elif not saved_take.is_empty() and int(saved_take.get("frames",0))>0:
  refresh(words.take_saved%int(saved_take.frames))
 elif reason=="done":
  if director.recoveries>0:refresh(words.done_recovered%director.recoveries)
  elif director.event_cuts>0:refresh(words.done_events%director.event_cuts)
  else:refresh(words.done)
 else:refresh()

func cycle(kind,step):
 if kind==0:
  rig.detach()
  refresh()
  return
 var units=rig.candidates(api,kind)
 if units.is_empty():
  refresh(words.no_units)
  return
 var i=0
 if rig.group==kind and rig.valid_unit(rig.subject):i=posmod(units.find(rig.subject)+step,units.size())
 rig.choose(units[i],kind)
 refresh("%s    %d / %d"%[ui.names[kind],i+1,units.size()])

func zoom(delta):
 rig.framing=-1
 rig.lens.fov=clampf(rig.lens.fov+delta,20,85)
 refresh()

func action(id):
 if not active:return
 var d=director
 match id:
  "auto":change_language("Auto");return
  "en":change_language("English");return
  "es":change_language("Español");return
  "exit":leave();return
  "clean":preview(not clean);return
  "permission":
   link.allow_stills=ui.buttons.permission.button_pressed
   if link.allow_stills:
    ui.buttons.permission.text=words.allow_yes
   else:
    link.clear_still()
    ui.buttons.permission.text=words.allow_no
  "manual":
   ui.buttons.permission.set_pressed_no_signal(false)
   ui.buttons.permission.text=words.allow_no
   link.close()
   ai=false
   ui.brief.release_focus()
  "agent":
   if not ai and not link.open(locale):
    refresh(words.link_failed)
    return
   ai=true
   get_tree().paused=true
   ui.file_name.release_focus()
   ui.bridge_info.text=words.enabled
  "share":
   if ui.brief.text.strip_edges().length()>800:
    refresh(words.max_chars)
    return
   link.brief=ui.brief.text.strip_edges()
   ui.brief.release_focus()
   refresh(words.saved)
   return
  "rec":
   record_armed=ui.buttons.rec.button_pressed
  "play":play(record_armed);return
  "prev":cycle(rig.group,-1);return
  "next":cycle(rig.group,1);return
  "reset":rig.reset(original)
  "in":zoom(-4);return
  "out":zoom(4);return
  "pause":
   get_tree().paused=not get_tree().paused
   Engine.time_scale=d.speed
  "short":d.seconds=maxi(1,d.seconds-1)
  "long":d.seconds=mini(15,d.seconds+1)
  "add":d.append()
  "replace":
   if d.index>=0:d.shots[d.index]=d.snapshot()
  "remove":d.remove()
  "left":d.reorder(-1)
  "right":d.reorder(1)
  "spline_mode":
   d.cycle_spline()
  "kf_add":
   var k_res=d.add_keyframe()
   if k_res=="ok":
    refresh(words.kf_added%d.shots[d.index].keyframes.size())
   else:
    refresh(words.get(k_res,words.missing))
   return
  "kf_pop":
   if d.pop_keyframe():refresh(words.kf_removed)
   else:refresh()
   return
  "kf_clear":
   if d.clear_keyframes():refresh(words.kf_cleared)
   else:refresh()
   return
  "ev_toggle":
   d.events_armed=ui.buttons.ev_toggle.button_pressed
  "ev_trigger":
   d.cycle_trigger()
  "file_prev","file_next":
   ui.file_name.release_focus()
   var files=d.list_sequences()
   if files.is_empty():
    refresh(words.no_saved_sequences)
    return
   var cur=d.sanitize_sequence_name(ui.file_name.text)
   var pos=files.find(cur)
   var step=-1 if id=="file_prev" else 1
   var next_idx=posmod(pos+step,files.size()) if pos>=0 else (files.size()-1 if step<0 else 0)
   var stem=str(files[next_idx])
   ui.file_name.text=stem
   refresh("%s.json    %d / %d"%[stem,next_idx+1,files.size()])
   return
  "save_seq":
   ui.file_name.release_focus()
   var sres=d.save_sequence_file(ui.file_name.text)
   if sres.ok:
    ui.file_name.text=sres.name
    refresh(words.seq_saved%sres.name)
   else:
    refresh(words.get(sres.error,words.seq_save_failed))
   return
  "load_seq":
   ui.file_name.release_focus()
   var target=ui.file_name.text.strip_edges()
   if target.is_empty():
    var avail=d.list_sequences()
    if avail.is_empty():
     refresh(words.no_saved_sequences)
     return
    target=str(avail[0])
   var lres=d.load_sequence_file(target)
   if lres.ok:
    get_tree().paused=true
    ui.file_name.text=lres.name
    if int(lres.reassigned)>0:
     refresh(words.seq_loaded_reassigned%[lres.name,int(lres.reassigned)])
    else:
     refresh(words.seq_loaded%lres.name)
   else:
    refresh(words.get(lres.error,words.seq_load_failed))
   return
  _:
   if id.begins_with("kind"):cycle(int(id.right(1)),0);return
   if id.begins_with("frame"):rig.frame(int(id.right(1)))
   if id.begins_with("motion"):d.motion=int(id.right(1))
   if id.begins_with("rate"):
    d.speed=d.RATES[int(id.right(1))]
    Engine.time_scale=d.speed
   if id.begins_with("cut"):
    get_tree().paused=true
    if not d.cue(int(id.substr(3))):
     d.index=int(id.substr(3))
     refresh(words.lost_replace)
     return
 refresh()

func _input(e):
 var key=e is InputEventKey and e.pressed and not e.echo
 var owner=get_viewport().gui_get_focus_owner()
 if owner is LineEdit or owner is TextEdit:
  var ours=active and is_instance_valid(ui) and (owner==ui.brief or owner==ui.file_name)
  if ours and key and e.keycode==KEY_ESCAPE:
   owner.release_focus()
   get_viewport().set_input_as_handled()
  if not ours:return
  if e is InputEventKey and not (key and e.keycode in [KEY_F9,KEY_F8]):return
 if key and e.keycode==KEY_F8 and e.ctrl_pressed:
  if active:leave()
  else:enter()
  get_viewport().set_input_as_handled()
  return
 if not active:return
 if key and e.keycode==KEY_F9:
  leave()
  return
 if e is InputEventMouse:
  if e is InputEventMouseButton and not e.pressed:dragging=false
  if not dragging and ui.contains(e.position):return
 get_viewport().set_input_as_handled()
 if key and e.keycode in [KEY_ESCAPE,KEY_H]:
  if director.playing:stop("stopped")
  elif clean or e.keycode==KEY_H:preview(not clean)
  else:leave()
  return
 if director.playing or ai:return
 if key and e.keycode==KEY_SPACE:action("pause")
 if e is InputEventMouseMotion and dragging:
  rig.rotate_by(e.relative)
  refresh()
 if e is InputEventMouseButton and e.pressed:
  match e.button_index:
   MOUSE_BUTTON_RIGHT:dragging=true
   MOUSE_BUTTON_WHEEL_UP:zoom(-3)
   MOUSE_BUTTON_WHEEL_DOWN:zoom(3)
   MOUSE_BUTTON_LEFT:
    if not clean and rig.pick(api,e.position):refresh()

func axis(pos,neg):
 return float(Input.is_key_pressed(pos))-float(Input.is_key_pressed(neg))

func _process(_delta):
 if not active:return
 if blocked() or not is_instance_valid(original) or not is_instance_valid(rig.lens):
  leave()
  return
 var now=Time.get_ticks_usec()
 var dt=clampf((now-last_tick)*0.000001,0,0.2)
 last_tick=now
 if ai and not link.pending:link.poll(self)
 if not rig.lens.current:rig.lens.make_current()
 if director.playing:
  var result=director.tick(dt)
  if result!="playing":stop(result)
  else:
   Engine.time_scale=director.speed
   if recorder!=null and recorder.active:recorder.step(dt,self,director)
  return
 var focus_owner=get_viewport().gui_get_focus_owner()
 var typing=is_instance_valid(ui) and (focus_owner==ui.brief or focus_owner==ui.file_name)
 var movement=Vector3.ZERO if (ai or typing) else Vector3(axis(KEY_D,KEY_A),axis(KEY_E,KEY_Q),axis(KEY_S,KEY_W))
 var changed=rig.group!=0 or rig.framing>=0
 if not rig.advance(minf(dt,0.05),movement,Input.is_key_pressed(KEY_SHIFT)):
  refresh(words.lost_free)
 elif changed and not movement.is_zero_approx():refresh()
