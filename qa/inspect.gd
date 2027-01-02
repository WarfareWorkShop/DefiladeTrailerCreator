extends Node

class Actor extends Node3D:
 var team=0
 var dead=false
 var destroyed=false
 var bay_hidden=false
 var heli=null
 var hp=10
 var firing=false
 var ammo=10
 var kind="APC"

var camera
var arena
var online=false
var lang="es-ES"
var preference="Auto"
var recover_pref="Recover"
var avoid_occlusion_pref="Off"
var event_director_pref="Off"
var event_hold_pref="3s"
var capture_fps="30"
var capture_height="1080p"
var capture_format="JPG"
var ground_fn: Callable=Callable()
var soldiers=[]
var vehicles=[]
var failed=0
var editor
var checks=0
var visual=false
var role="both"

func get_game():return self
func get_se():return self
func is_in_match():return true
func is_online_mp():return online
func where():return role
func get_game_language():return lang
func get_soldiers():return soldiers
func get_vehicles():return vehicles
func get_player_team():return 0
func ground_y(p):return ground_fn.call(p) if ground_fn.is_valid() else 0.0
func register_setting(_key,_spec):pass
func get_setting(key,_fallback):
 match key:
  "recover_lost":return recover_pref
  "avoid_occlusion":return avoid_occlusion_pref
  "event_director":return event_director_pref
  "event_hold":return event_hold_pref
  "capture_fps":return capture_fps
  "capture_height":return capture_height
  "capture_format":return capture_format
  _:return preference
func set_setting(key,value):
 match key:
  "recover_lost":recover_pref=value
  "avoid_occlusion":avoid_occlusion_pref=value
  "event_director":event_director_pref=value
  "event_hold":event_hold_pref=value
  "capture_fps":capture_fps=value
  "capture_height":capture_height=value
  "capture_format":capture_format=value
  _:preference=value
func load_json(file,_fallback):return JSON.parse_string(FileAccess.get_file_as_string("mod/"+file))
func on(_key,_handler):pass
func notify(_text,_type="info",_seconds=3):pass
func load_script(file):
 var sc=GDScript.new()
 sc.source_code=FileAccess.get_file_as_string("mod/"+file)
 sc.resource_name=file
 if sc.reload()!=OK:
  print("COMPILE ERROR ",file)
  get_tree().quit(2)
  return null
 return sc

func check(condition,title):
 checks+=1
 if not condition:
  failed+=1
  print("FAIL ",title)

func actor(title,side):
 var u=Actor.new()
 u.name=title
 u.team=side
 add_child(u)
 return u

func key(code,ctrl=false):
 var e=InputEventKey.new()
 e.pressed=true
 e.keycode=code
 e.ctrl_pressed=ctrl
 editor._input(e)

func click_button(b):
 for down in [true,false]:
  var event=InputEventMouseButton.new()
  event.position=b.get_global_rect().get_center()
  event.button_index=MOUSE_BUTTON_LEFT
  event.pressed=down
  get_viewport().push_input(event,true)
  await get_tree().process_frame

func snap(file):
 for i in 5:await get_tree().process_frame
 print(file," ",editor.ui.left.size," ",editor.ui.strip.size," ",get_viewport().get_visible_rect().size," ",editor.ui.left.scale)
 var box=editor.ui.left
 check(box.position.y+(box.size*box.scale).y<=get_viewport().get_visible_rect().size.y,"fits")
 if not visual:return
 await RenderingServer.frame_post_draw
 var img=get_viewport().get_texture().get_image()
 check(img.save_jpg(file+".jpg",0.95)==OK,"preview")

func _ready():
 process_mode=PROCESS_MODE_ALWAYS
 get_viewport().size=Vector2i(1600,900)
 visual=FileAccess.file_exists("back.jpg")
 if visual:
  var stage=CanvasLayer.new()
  stage.layer=2
  add_child(stage)
  var still=TextureRect.new()
  still.visibility_layer=1<<19
  still.texture=ImageTexture.create_from_image(Image.load_from_file("back.jpg"))
  still.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  still.size=Vector2(1600,900)
  stage.add_child(still)
 arena=self
 camera=Camera3D.new()
 add_child(camera)
 camera.cull_mask=17432575
 camera.look_at_from_position(Vector3(0,30,30),Vector3.ZERO)
 camera.make_current()
 soldiers=[actor("Fusilero",0),actor("Enemy",1)]
 vehicles=[actor("Leopard 2E",0),actor("Pizarro",0),actor("Tigre",0)]
 vehicles[2].heli=self
 editor=load_script("main.gd").new()
 add_child(editor)
 editor._mod_init(self)
 await get_tree().process_frame
 online=true
 key(KEY_F8,true)
 check(not editor.active,"online denied")
 online=false
 role="window"
 editor.enter()
 check(not editor.active,"split denied")
 role="both"
 Engine.time_scale=0.75
 var mask=get_viewport().canvas_cull_mask
 var mouse=Input.mouse_mode
 key(KEY_F8,true)
 var r=editor.rig
 var d=editor.director
 check(editor.active and get_tree().paused and r.lens.current,"activate")
 check(camera.cull_mask==r.lens.cull_mask,"terrain")
 check(r.candidates(self,1).size()==1 and r.candidates(self,2).size()==2 and r.candidates(self,3).size()==1,"filter")
 var eye=r.lens.global_position
 r.rotate_by(Vector2(50,0))
 check(eye.distance_to(r.lens.global_position)<0.01,"free look")
 editor.action("kind1")
 editor.action("frame0")
 editor.action("add")
 editor.action("kind3")
 editor.action("add")
 editor.action("kind2")
 editor.action("next")
 check(r.subject==vehicles[1],"cycle")
 editor.action("prev")
 editor.action("frame1")
 editor.action("motion2")
 editor.action("rate1")
 editor.action("add")
 editor.action("left")
 check(d.shots[1].unit==vehicles[0],"reorder")
 editor.action("replace")
 editor.action("cut1")
 check(d.index==1 and d.seconds==4 and d.speed==0.5,"cue")
 check(editor.locale=="es" and editor.ui.buttons.auto.button_pressed,"auto ES")
 await snap("manual")
 await click_button(editor.ui.buttons.en)
 check(editor.locale=="en" and preference=="English" and editor.ui.buttons.agent.text=="AI agent","switch to EN")
 check(editor.rig==r and d.index==1 and d.shots.size()==3 and get_tree().paused,"preserve edit")
 await snap("manual_en")
 await click_button(editor.ui.buttons.es)
 check(editor.locale=="es" and editor.ui.buttons.rate1.text=="0,5×","switch to ES")
 key(KEY_H)
 check(get_viewport().canvas_cull_mask==0 and editor.clean,"clean")
 key(KEY_ESCAPE)
 check(editor.active and not editor.clean,"back to editor")
 editor.action("remove")
 check(d.shots.size()==2,"remove")
 await click_button(editor.ui.buttons.agent)
 check(editor.ai,"actual agent button")
 if not editor.ai:editor.action("agent")
 editor.ui.brief.text="Quiero un avance de 12 segundos. Empieza con la infantería, rodea el Leopard y cierra con el Tigre."
 editor.action("share")
 await snap("agent")
 var token=editor.link.session
 var draft=editor.ui.brief.text
 await click_button(editor.ui.buttons.en)
 check(editor.ai and editor.ui.brief.text==draft and editor.link.session==token,"agent session and draft")
 var meta=JSON.parse_string(FileAccess.get_file_as_string(editor.link.DIR+"session.json"))
 check(meta.language=="en" and editor.ui.buttons.share.text=="Save brief for the agent","session EN")
 editor.ui.brief.text="Make a 12-second teaser. Open with the infantry, orbit the Leopard and finish on the Tigre."
 editor.action("share")
 await snap("agent_en")
 await click_button(editor.ui.buttons.auto)
 check(editor.locale=="es" and editor.ui.buttons.auto.button_pressed,"back to Auto")
 editor.ui.brief.text=draft
 editor.action("share")
 check(not editor.link.allow_stills,"preview opt-in")
 if visual:
  await click_button(editor.ui.buttons.permission)
  check(editor.link.allow_stills,"enable preview")
 await click_button(editor.ui.buttons.en)
 check(editor.ui.buttons.permission.button_pressed==visual and editor.link.allow_stills==visual,"permission survives switch")
 await click_button(editor.ui.buttons.es)
 check(d.load_plan([{"kind":"vehicle","frame":"action"},{"kind":"infantry","unit":str(soldiers[1].get_instance_id()),"frame":"wide"}])=="unit_unavailable" and d.shots.size()==2,"atomic reject")
 check(d.load_plan([{"kind":"free","frame":"wide","seconds":999}])=="invalid_duration","duration")
 check(d.load_plan([{"kind":"free","frame":"wide","script":"x"}])=="unknown_field","extra keys")
 check(d.load_plan([{"kind":"free","frame":"wide","speed":0}])=="invalid_speed","speed")
 FileAccess.open("mailbox.txt",FileAccess.WRITE).store_string(ProjectSettings.globalize_path(editor.link.DIR))
 for i in 1600:
  if FileAccess.file_exists("done.flag"):break
  await get_tree().process_frame
 check(FileAccess.file_exists("done.flag") and editor.link.report=="stopped","CLI end to end")
 check(editor.ui.bridge_info.text=="Reproducción detenida","localized outcome")
 editor.action("manual")
 check(not FileAccess.file_exists(editor.link.DIR+"session.json") and not FileAccess.file_exists(editor.link.DIR+"preview.jpg"),"disconnect and cleanup")
 check(d.shots.size()==2 and d.shots[1].motion==1,"AI to manual")
 editor.action("play")
 check(d.playing and not get_tree().paused,"play")
 var start=r.yaw
 d.tick(0.5)
 check(r.yaw>start,"orbit")
 d.tick(0.6)
 check(d.index==1,"cut")
 check(d.tick(1.1)=="done","end")
 editor.stop("done")
 editor.action("kind1")
 soldiers[0].dead=true
 editor._process(0)
 check(r.group==0,"lost")
 key(KEY_F8,true)
 check(camera.current and get_viewport().canvas_cull_mask==mask and not get_tree().paused and Input.mouse_mode==mouse and Engine.time_scale==0.75,"restore")
 await get_tree().process_frame
 lang="en-US"
 editor.enter()
 check(editor.locale=="es" and editor.director.shots.size()==2,"preference and retention")
 editor.action("auto")
 check(editor.locale=="en","auto EN")
 lang="de"
 editor.action("auto")
 check(editor.locale=="en","unknown game locale fallback")
 for res in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1080),Vector2i(3840,2160)]:
  get_viewport().size=res
  for code in ["es","en"]:
   editor.action(code)
   for mode in ["agent","manual"]:
    editor.action(mode)
    for i in 3:await get_tree().process_frame
    var left=editor.ui.left
    var strip=editor.ui.strip
    var visible_size=get_viewport().get_visible_rect().size
    check(left.position.x+left.size.x*left.scale.x<strip.position.x and left.position.y+left.size.y*left.scale.y<=visible_size.y and strip.position.y>0,"layout "+str(res)+code+mode)
 editor.ended()
 check(not editor.active and editor.retained.is_empty(),"match end")

 # --- Milestone 0.2 checks ---
 get_viewport().size=Vector2i(1600,900)
 soldiers[0].dead=false
 vehicles[0].dead=false
 vehicles[1].dead=false
 vehicles[2].dead=false
 vehicles[0].global_position=Vector3.ZERO
 vehicles[0].rotation=Vector3.ZERO
 vehicles[1].global_position=Vector3(16,0,0)
 vehicles[1].rotation=Vector3.ZERO
 vehicles[2].global_position=Vector3(-10,12,0)
 ground_fn=Callable()
 recover_pref="Recover"
 editor.enter()
 r=editor.rig
 d=editor.director

 # 1. Framing preservation on unit cycle
 editor.action("kind2")
 editor.action("frame0")
 editor.action("next")
 check(r.framing==0 and r.subject==vehicles[1],"cycle preserves wide framing")
 editor.action("prev")
 check(r.framing==0 and r.subject==vehicles[0],"cycle prev preserves wide framing")

 # 2. Smooth turn tracking (framerate independence 60fps vs 30fps)
 var final_yaws=[]
 for fps in [60,30]:
  vehicles[0].rotation=Vector3.ZERO
  vehicles[0].global_position=Vector3.ZERO
  d.recovery_mode="recover"
  check(d.load_plan([{"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"hold","seconds":4,"speed":1}])=="ok","turn plan "+str(fps))
  d.begin()
  var yaw0=r.yaw
  var max_step=0.0
  var prev_yaw=yaw0
  var mid_yaw=yaw0
  var dt_step=1.0/float(fps)
  for step_i in fps:
   var frac=float(step_i+1)/float(fps)
   vehicles[0].rotation.y=lerpf(0.0,PI*0.5,minf(1.0,frac*1.25))
   d.tick(dt_step)
   var d_yaw=absf(r.yaw-prev_yaw)
   if d_yaw>max_step:max_step=d_yaw
   prev_yaw=r.yaw
   if step_i==int(fps/2):mid_yaw=r.yaw
  var moved=absf(r.yaw-yaw0)
  var mid_moved=absf(mid_yaw-yaw0)
  check(moved>0.8 and mid_moved>0.05 and mid_moved<moved and max_step<deg_to_rad(15.0),"smooth turn "+str(fps)+"fps moved="+str(moved)+" max="+str(max_step))
  check(r.lens.global_transform.is_finite(),"turn transform finite "+str(fps))
  final_yaws.append(r.yaw)
 check(absf(final_yaws[0]-final_yaws[1])<0.08,"turn tracking fps consistency diff="+str(absf(final_yaws[0]-final_yaws[1])))

 # 3. Slope-aware framing & ridge sightline clearance
 ground_fn=func(p):
  var ridge=0.0
  if p.z>2.0 and p.z<10.0 and absf(p.x)<12.0:
   ridge=9.0*sin(clampf((p.z-2.0)/8.0,0.0,1.0)*PI)
  var slope=maxf(0.0,p.z*0.35)
  return ridge+slope
 vehicles[0].global_position=Vector3(0,0,0)
 vehicles[0].rotation=Vector3.ZERO
 var blocked_eye=Vector3(0,3.5,12)
 var lift=r.sightline_lift(Vector3(0,1.45,0),blocked_eye)
 check(lift>2.0,"sightline lift detects ridge lift="+str(lift))
 var chosen_yaw=r.best_slope_yaw(0.0,0.28,12.0,Vector3(0,1.45,0))
 check(absf(chosen_yaw)>0.1,"best_slope_yaw avoids uphill ridge yaw="+str(chosen_yaw))
 r.group=2
 r.subject=vehicles[0]
 r.focus=Vector3(0,1.45,0)
 r.yaw=0.0
 r.pitch=0.28
 r.distance=12.0
 r.refresh(0.0)
 var eye_pos=r.lens.global_position
 check(eye_pos.y>=ground_y(eye_pos)+0.39,"lens stays above terrain")
 var mid_pt=r.focus.lerp(eye_pos,0.5)
 check(mid_pt.y>=ground_y(mid_pt)-0.05,"midpoint clears ridge")
 r.pitch=1.505
 r.refresh(0.0)
 check(r.lens.global_transform.is_finite(),"near vertical pitch finite")
 ground_fn=Callable()

 # 4. Extended 0.2.0 JSON plan & validation
 var ext_res=d.load_plan([
  {"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"pull","seconds":2,"fov":40,"fov_end":25,"easing":"ease_out"},
  {"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"orbit","seconds":2,"orbit_dir":-1,"easing":"linear"}
 ])
 check(ext_res=="ok","load extended 0.2.0 plan")
 var d_start=d.shots[0].distance
 d.cue(0)
 d.animate(0.5,0.0)
 check(r.distance>d_start*1.2,"pull increases distance with ease_out")
 check(r.lens.fov<32.0 and r.lens.fov>25.0,"fov_end interpolates with ease_out")
 d.animate(1.0,0.0)
 check(absf(r.lens.fov-25.0)<0.05,"fov_end reaches target")
 d.cue(1)
 var orbit_start=r.yaw
 d.animate(0.5,0.0)
 check(r.yaw<orbit_start-0.2,"orbit_dir -1 decreases yaw")
 check(d.load_plan([{"kind":"free","frame":"wide","fov_end":5}])=="invalid_fov","reject invalid fov_end")
 check(d.load_plan([{"kind":"free","frame":"wide","orbit_dir":2}])=="invalid_orbit_dir","reject invalid orbit_dir")
 check(d.load_plan([{"kind":"free","frame":"wide","easing":"bounce"}])=="invalid_easing","reject invalid easing")
 check(d.load_plan([{"kind":"free","frame":"wide","script":"x"}])=="unknown_field","reject unknown field 0.2")

 # 5. Lost subject recovery (recover -> glide -> hold fallback -> stop mode)
 vehicles[0].dead=false
 vehicles[1].dead=false
 vehicles[0].global_position=Vector3.ZERO
 vehicles[1].global_position=Vector3(16,0,0)
 d.recovery_mode="recover"
 check(d.load_plan([{"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"hold","seconds":2,"speed":1}])=="ok","recovery plan")
 d.begin()
 var focus_before=r.focus
 vehicles[0].dead=true
 var rec_state=d.tick(0.016)
 check(rec_state=="playing" and d.recoveries==1 and r.subject==vehicles[1],"mid-shot recovery swaps to nearest ally")
 var gap_moved=r.focus.distance_to(focus_before)
 check(gap_moved<8.0,"mid-shot recovery glides instead of teleporting moved="+str(gap_moved))
 vehicles[1].dead=true
 rec_state=d.tick(0.016)
 check(rec_state=="playing" and d.recoveries==2 and r.group==0,"no allies left falls back to hold")
 check(d.tick(2.1)=="done","hold fallback finishes sequence cleanly")
 editor.stop("done")
 check(editor.ui.status.text.find("2")>=0,"localized recovery count in status")

 vehicles[0].dead=false
 d.recovery_mode="stop"
 check(d.load_plan([{"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"hold","seconds":2,"speed":1}])=="ok","stop mode plan")
 d.begin()
 vehicles[0].dead=true
 check(d.tick(0.016)=="lost","stop mode aborts on lost subject")
 editor.stop("lost")
 editor.leave()

 # 6. Stability: 15 enter/leave cycles without leaked nodes
 await get_tree().process_frame
 await get_tree().process_frame
 var base_children=get_child_count()
 var base_ed_children=editor.get_child_count()
 for cycle_i in 15:
  editor.enter()
  editor.action("kind2")
  editor.action("add")
  editor.leave()
 await get_tree().process_frame
 await get_tree().process_frame
 check(get_child_count()==base_children,"no leaked lens nodes after 15 cycles "+str(get_child_count())+"/"+str(base_children))
 check(editor.get_child_count()==base_ed_children,"no leaked UI nodes after 15 cycles "+str(editor.get_child_count())+"/"+str(base_ed_children))

 # 7. Performance micro-benchmark: 300 simulated playback ticks
 vehicles[0].dead=false
 vehicles[1].dead=false
 recover_pref="Recover"
 editor.enter()
 r=editor.rig
 d=editor.director
 d.load_plan([{"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"orbit","seconds":10,"speed":1}])
 editor.action("play")
 var t0=Time.get_ticks_usec()
 for frame_i in 300:
  editor._process(0.016)
 var t1=Time.get_ticks_usec()
 var avg_us=float(t1-t0)/300.0
 print("PERF tick_us=",String.num(avg_us,1))
 editor.leave()

 # 8. Pre-release deep validation checks (final-frame yaw, pre-cut recovery origin, easings, 12-shot max, unit filters, display_name, orthogonal reset)
 soldiers[0].dead=false
 vehicles[0].dead=false
 vehicles[1].dead=false
 vehicles[2].dead=false
 vehicles[0].global_position=Vector3.ZERO
 vehicles[0].rotation=Vector3.ZERO
 vehicles[1].global_position=Vector3(16,0,0)
 vehicles[2].global_position=Vector3(-10,12,0)
 recover_pref="Recover"
 editor.enter()
 r=editor.rig
 d=editor.director

 # 8a. Final-frame yaw preservation after turning vehicle in hold shot
 check(d.load_plan([{"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"hold","seconds":2,"speed":1}])=="ok","final yaw plan")
 d.begin()
 for step_i in 45:
  vehicles[0].rotation.y=lerpf(0.0,PI*0.5,minf(1.0,float(step_i+1)/35.0))
  d.tick(1.0/60.0)
 var yaw_before_end=r.yaw
 check(d.tick(2.5)=="done","final yaw shot completes")
 check(absf(r.yaw-yaw_before_end)<0.05,"final frame preserves tracked yaw diff="+str(absf(r.yaw-yaw_before_end)))

 # 8b. Pre-cut recovery searches near lost unit's real battlefield position
 vehicles[0].global_position=Vector3(100,0,0)
 vehicles[1].global_position=Vector3(105,0,0)
 var far_ally=actor("Centauro",0)
 far_ally.global_position=Vector3(2,0,0)
 vehicles.append(far_ally)
 r.focus=Vector3.ZERO
 check(d.load_plan([
  {"kind":"free","frame":"wide","motion":"hold","seconds":1,"speed":1},
  {"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"hold","seconds":1,"speed":1}
 ])=="ok","pre-cut recovery plan")
 d.begin()
 vehicles[0].dead=true
 check(d.tick(1.05)=="playing","pre-cut advances to shot 2 cleanly")
 check(d.index==1 and d.recoveries==1 and r.subject==vehicles[1],"pre-cut recovers nearest ally near lost unit")
 vehicles.erase(far_ally)
 far_ally.queue_free()
 vehicles[0].dead=false
 vehicles[0].global_position=Vector3.ZERO
 vehicles[1].global_position=Vector3(16,0,0)

 # 8c. All 4 easing curves monotonicity and curvature
 for curve in ["linear","ease_in","ease_out","smooth"]:
  var v25=d.ease_value(0.25,curve)
  var v50=d.ease_value(0.5,curve)
  var v75=d.ease_value(0.75,curve)
  check(v25>0.0 and v25<v50 and v50<v75 and v75<1.0,"easing monotonic "+curve)
 check(d.ease_value(0.5,"ease_in")<d.ease_value(0.5,"linear") and d.ease_value(0.5,"linear")<d.ease_value(0.5,"ease_out"),"easing curvature order")

 # 8d. 12-shot maximum sequence playback
 var max_plan=[]
 var moves_all=["hold","push","orbit","pull"]
 var rates_all=[0.25,0.5,1.0]
 var kinds_all=["free","infantry","vehicle","air"]
 for idx in 12:
  max_plan.append({"kind":kinds_all[idx%4],"frame":["wide","action","close"][idx%3],"motion":moves_all[idx%4],"seconds":1,"speed":rates_all[idx%3]})
 check(d.load_plan(max_plan)=="ok" and d.shots.size()==12,"load 12-shot max plan")
 check(d.begin(),"begin 12-shot plan")
 var max_state="playing"
 for cut_i in 12:
  max_state=d.tick(1.05)
 check(max_state=="done" and d.index==11,"12-shot sequence reaches done cleanly state="+max_state+" idx="+str(d.index))
 editor.stop("done")

 # 8e. Unit filtering edge cases (hp=0, destroyed, bay_hidden, Wreck_)
 var bad_hp=actor("BadHP",0)
 bad_hp.hp=0
 check(not r.valid_unit(bad_hp),"reject hp=0")
 bad_hp.queue_free()
 var bad_dest=actor("BadDest",0)
 bad_dest.destroyed=true
 check(not r.valid_unit(bad_dest),"reject destroyed=true")
 bad_dest.queue_free()
 var bad_bay=actor("BadBay",0)
 bad_bay.bay_hidden=true
 check(not r.valid_unit(bad_bay),"reject bay_hidden=true")
 bad_bay.queue_free()
 var wreck=actor("Wreck_Tank",0)
 check(not r.valid_unit(wreck),"reject Wreck_ prefix")
 wreck.queue_free()
 var meta_unit=actor("FallbackUnit",0)
 meta_unit.set_meta("es_unit_id","es_leopardo_pesado")
 check(r.display_name(meta_unit)=="Leopardo Pesado","display_name strips es_ meta prefix got="+r.display_name(meta_unit))
 meta_unit.remove_meta("es_unit_id")
 check(r.display_name(meta_unit)=="FallbackUnit","display_name falls back to node name")
 meta_unit.queue_free()

 # 8f. Orthogonal camera reset produces finite transform
 var ortho=Camera3D.new()
 ortho.projection=Camera3D.PROJECTION_ORTHOGONAL
 ortho.size=40.0
 add_child(ortho)
 ortho.look_at_from_position(Vector3(20,30,20),Vector3.ZERO)
 r.reset(ortho)
 check(r.lens.global_transform.is_finite() and r.distance>=3.0,"orthogonal camera reset finite")
 ortho.queue_free()

 # 9. Milestone 0.3.0 checks (audio plan validation, cue sheets, recorder guards)
 check(d.load_plan([{"kind":"free","frame":"wide","seconds":2}],{"music":"theme.wav","music_volume":0.8,"music_offset":1.5,"fade_in":0.5,"fade_out":1.0,"cues":[{"time":0.5,"label":"Radio, contact!","volume":1.2}]})=="ok","valid audio plan")
 check(d.audio_plan.has("music") and d.audio_plan.cues.size()==1,"audio plan stored")
 check(d.load_plan([{"kind":"free","frame":"wide","seconds":2}],{"bad_key":1})=="unknown_audio_field","reject unknown audio field")
 check(d.audio_plan.has("music"),"atomic reject preserves audio plan")
 check(d.load_plan([{"kind":"free","frame":"wide","seconds":2}],{"music_volume":5.0})=="invalid_audio","reject invalid music volume")
 check(d.load_plan([{"kind":"free","frame":"wide","seconds":2}],{"cues":[{"time":-1.0}]})=="invalid_audio","reject negative cue time")
 check(d.load_plan([{"kind":"free","frame":"wide","seconds":2}])=="ok" and d.audio_plan.is_empty(),"plain 0.1/0.2 plan clears audio")

 var test_rec=editor.modules.recorder.new()
 test_rec.configure("24","720p","PNG")
 check(test_rec.target_fps==24 and test_rec.max_height==720 and test_rec.fmt=="png","recorder configure 24/720p/PNG")
 test_rec.configure("60","Source","JPG")
 check(test_rec.target_fps==60 and test_rec.max_height==0 and test_rec.fmt=="jpg","recorder configure 60/Source/JPG")
 var sheet_dir=ProjectSettings.globalize_path("user://dtc_sheet_test")
 var sheet_meta={"version":"0.3.0","take_id":"take_test","fps":30,"format":"jpg","duration":2.0,"markers":[{"t":0.0,"sim_t":0.0,"kind":"start","shot":1,"speed":1.0,"label":"Intro, start"},{"t":1.0,"sim_t":0.5,"kind":"cut","shot":2,"speed":0.5,"label":"Slow \"mo\""}]}
 var sheet_frames=[{"file":"frame_000001.jpg","t":0.0},{"file":"frame_000002.jpg","t":0.5},{"file":"frame_000003.jpg","t":1.2}]
 check(test_rec.write_cue_sheets(sheet_dir,sheet_meta,sheet_frames),"write_cue_sheets succeeds")
 var ff_text=FileAccess.get_file_as_string(sheet_dir.path_join("frames.ffconcat"))
 check(ff_text.begins_with("ffconcat version 1.0") and ff_text.count("frame_000003.jpg")==2,"ffconcat holds final frame")
 var csv_text=FileAccess.get_file_as_string(sheet_dir.path_join("markers.csv"))
 check(csv_text.find("\"Intro, start\"")>=0 and csv_text.find("\"Slow \"\"mo\"\"\"")>=0,"csv escapes commas and quotes")
 var srt_text=FileAccess.get_file_as_string(sheet_dir.path_join("markers.srt"))
 check(srt_text.find("00:00:00,000 -->")>=0 and srt_text.find("[cut] Shot 02")>=0,"srt cue formatting")
 if not visual:
  var h_res=test_rec.start(d)
  check(not h_res.ok and h_res.error=="no_renderer","recorder denies headless capture")
 else:
  editor.stop("ready")
  editor.refresh()
  await get_tree().process_frame
  await get_tree().process_frame
  await click_button(editor.ui.buttons.rec)
  check(editor.record_armed,"rec toggle arms capture")
  await click_button(editor.ui.buttons.rec)
  check(not editor.record_armed,"rec toggle disarms capture")
  check(editor.play(true),"graphical capture starts")
  for cap_i in 12:
   editor._process(0.05)
   await RenderingServer.frame_post_draw
  editor.stop("done")
  check(not editor.recorder.active,"capture stops cleanly")
  check(int(editor.last_take.get("frames",0))>=2,"real graphical frames captured="+str(editor.last_take.get("frames",0)))
  check(int(editor.last_take.get("write_errors",1))==0,"zero frame write errors")
  check(FileAccess.file_exists(str(editor.last_take.take_dir).path_join("frames.ffconcat")),"real take ffconcat exists")
  FileAccess.open("take_dir.txt",FileAccess.WRITE).store_string(str(editor.last_take.take_dir))

 # 10. Manual JSON save/load checks (F-15)
 editor.stop("ready")
 editor.refresh()
 await get_tree().process_frame
 r=editor.rig
 d=editor.director
 check(d.sanitize_sequence_name("../bad:name?.json")=="bad_name","sanitize strips traversal and invalid chars")
 check(d.sanitize_sequence_name("   . .  ")=="","sanitize rejects dots-only name")
 soldiers[0].dead=false
 vehicles[0].dead=false
 vehicles[1].dead=false
 vehicles[0].global_position=Vector3.ZERO
 vehicles[1].global_position=Vector3(16,0,0)
 editor.action("kind0")
 r.focus=Vector3(4,1.5,-3)
 r.yaw=0.62
 r.pitch=-0.22
 r.distance=18.0
 r.framing=-1
 r.lens.fov=36.0
 editor.action("motion0")
 d.shots=[]
 d.index=-1
 editor.action("add")
 editor.action("kind2")
 editor.action("frame1")
 editor.action("motion2")
 editor.action("add")
 d.audio_plan={"music":"theme.wav","music_volume":0.7,"fade_in":0.2,"fade_out":0.3,"cues":[{"time":0.5,"label":"Cue1","volume":1.0}]}
 editor.ui.file_name.text="Misión 01"
 editor.action("save_seq")
 check(d.list_sequences().has("Misión 01"),"save_seq creates Unicode json file")
 check(editor.ui.status.text.find("Misión 01.json")>=0,"save_seq status shows filename")
 editor.ui.file_name.grab_focus()
 await get_tree().process_frame
 var focus_before_type=r.focus
 editor._process(0.016)
 check(r.focus.distance_to(focus_before_type)<0.001,"file_name focus blocks camera drift")
 key(KEY_ESCAPE)
 await get_tree().process_frame
 check(get_viewport().gui_get_focus_owner()!=editor.ui.file_name,"Escape releases file_name focus")
 editor.action("en")
 check(editor.ui.file_name.text=="Misión 01","language switch preserves file_name text")
 editor.action("es")
 d.shots=[]
 d.index=-1
 d.audio_plan={}
 editor.ui.file_name.text=""
 editor.action("file_next")
 check(editor.ui.file_name.text=="Misión 01","file_next cycles to saved sequence")
 editor.action("load_seq")
 check(d.shots.size()==2 and d.shots[0].frame==-1,"load_seq restores custom shot frame")
 check(absf(d.shots[0].yaw-0.62)<0.001 and absf(d.shots[0].fov-36.0)<0.01 and d.shots[0].focus.distance_to(Vector3(4,1.5,-3))<0.01,"load_seq restores custom pose and focus")
 check(d.shots[1].motion==2 and d.shots[1].unit==vehicles[0],"load_seq restores vehicle shot and unit")
 check(d.audio_plan.has("music") and d.audio_plan.cues.size()==1,"load_seq restores audio_plan")
 vehicles[0].dead=true
 editor.action("load_seq")
 check(d.shots[1].unit==vehicles[1] and editor.ui.status.text.find("1")>=0,"load_seq reassigns missing unit to live ally")
 vehicles[1].dead=true
 editor.action("load_seq")
 check(d.shots[1].kind==0 and editor.ui.status.text.find("1")>=0,"load_seq falls back to free shot when no allies left")
 vehicles[0].dead=false
 vehicles[1].dead=false
 var seq_dir=ProjectSettings.globalize_path(d.SEQUENCES_DIR)
 FileAccess.open(seq_dir.path_join("plain_example.json"),FileAccess.WRITE).store_string('{"shots":[{"kind":"vehicle","frame":"wide","motion":"push","seconds":3}]}')
 editor.ui.file_name.text="plain_example"
 editor.action("load_seq")
 check(d.shots.size()==1 and d.shots[0].kind==2 and d.shots[0].motion==1,"load_seq accepts plain example.json format")
 FileAccess.open(seq_dir.path_join("broken.json"),FileAccess.WRITE).store_string("{not valid json")
 editor.ui.file_name.text="broken"
 editor.action("load_seq")
 check(d.shots.size()==1 and d.shots[0].kind==2,"load_seq rejects malformed json atomically")
 var thirteen_seq=[]
 for idx in 13:thirteen_seq.append({"kind":"free","frame":"wide","seconds":1})
 FileAccess.open(seq_dir.path_join("too_many.json"),FileAccess.WRITE).store_string(JSON.stringify({"shots":thirteen_seq}))
 editor.ui.file_name.text="too_many"
 editor.action("load_seq")
 check(d.shots.size()==1 and editor.ui.status.text==editor.words.expected_1_to_12_shots,"load_seq rejects 13-shot file atomically")

 # 11. Opt-in building/prop occlusion raycast checks (F-14)
 get_tree().paused=false
 var wall=StaticBody3D.new()
 wall.name="TestBuildingWall"
 var wall_shape=CollisionShape3D.new()
 var wall_box=BoxShape3D.new()
 wall_box.size=Vector3(20,12,1)
 wall_shape.shape=wall_box
 wall.add_child(wall_shape)
 wall.position=Vector3(0,5,6)
 add_child(wall)
 await get_tree().physics_frame
 await get_tree().physics_frame
 vehicles[0].global_position=Vector3.ZERO
 vehicles[0].rotation=Vector3.ZERO
 r.subject=vehicles[0]
 r.group=2
 r.focus=Vector3(0,1.45,0)
 r.yaw=0.0
 r.pitch=0.18
 r.distance=12.0
 r.avoid_occlusion=false
 avoid_occlusion_pref="Off"
 r.refresh(0.0)
 check(r.occlusion_distance(r.focus,r.lens.global_position)<0.0,"occlusion disabled by default")
 check(r.lens.global_position.z>10.0,"camera remains behind wall when opt-in is off")
 avoid_occlusion_pref="On"
 r.avoid_occlusion=true
 var hit_d=r.occlusion_distance(r.focus,Vector3(0,3.6,11.8))
 check(hit_d>4.5 and hit_d<6.5,"occlusion detects building wall dist="+str(hit_d))
 r.refresh(0.0)
 check(r.lens.global_position.z<5.6 and r.lens.global_transform.is_finite(),"occlusion pulls camera in front of wall z="+str(r.lens.global_position.z))
 var own_col=StaticBody3D.new()
 var own_shape=CollisionShape3D.new()
 var own_box=BoxShape3D.new()
 own_box.size=Vector3(3,3,3)
 own_shape.shape=own_box
 own_col.add_child(own_shape)
 vehicles[0].add_child(own_col)
 r._subject_rids_for=0
 wall.position=Vector3(0,5,40)
 await get_tree().physics_frame
 await get_tree().physics_frame
 check(r.occlusion_distance(r.focus,Vector3(0,3.6,11.8))<0.0,"subject own collider is ignored")
 own_col.queue_free()
 r._subject_rids_for=0
 var passer=CharacterBody3D.new()
 var passer_shape=CollisionShape3D.new()
 var passer_box=BoxShape3D.new()
 passer_box.size=Vector3(2,2,2)
 passer_shape.shape=passer_box
 passer.add_child(passer_shape)
 passer.position=Vector3(0,2.2,4.0)
 add_child(passer)
 await get_tree().physics_frame
 await get_tree().physics_frame
 check(r.occlusion_distance(r.focus,Vector3(0,3.6,11.8))<0.0,"non-structure CharacterBody3D is ignored")
 wall.position=Vector3(0,5,7.0)
 await get_tree().physics_frame
 await get_tree().physics_frame
 var behind_d=r.occlusion_distance(r.focus,Vector3(0,3.6,11.8))
 check(behind_d>5.5 and behind_d<7.5,"structure behind unit is detected on 2nd ray iteration dist="+str(behind_d))
 passer.queue_free()
 wall.position=Vector3(0,5,6.0)
 await get_tree().physics_frame
 await get_tree().physics_frame
 r.refresh(0.0)
 var pulled_frac=r._occlusion_frac
 wall.queue_free()
 await get_tree().physics_frame
 await get_tree().physics_frame
 r.refresh(0.016)
 check(r._occlusion_frac>pulled_frac and r._occlusion_frac<0.95,"occlusion eases out smoothly frac="+str(r._occlusion_frac))
 for ease_i in 90:
  r.refresh(0.016)
 check(r.lens.global_position.z>11.0,"camera returns near full distance after wall clears z="+str(r.lens.global_position.z))
 avoid_occlusion_pref="Off"
 r.avoid_occlusion=false
 get_tree().paused=true
 editor.leave()

 # 12. Milestone 0.4.0 checks: Camera keyframes & splines (Catmull-Rom / Bezier / Linear)
 soldiers[0].dead=false
 vehicles[0].dead=false
 vehicles[1].dead=false
 vehicles[0].global_position=Vector3.ZERO
 vehicles[0].rotation=Vector3.ZERO
 vehicles[1].global_position=Vector3(16,0,0)
 ground_fn=Callable()
 recover_pref="Recover"
 avoid_occlusion_pref="Off"
 editor.enter()
 r=editor.rig
 d=editor.director
 var sp=editor.modules.spline

 # 12a. Pure spline evaluator math
 var kfs_3=[
  {"eye":Vector3(0,4,10),"focus":Vector3(0,1,0),"fov":40.0,"speed":1.0,"t":0.0},
  {"eye":Vector3(12,6,4),"focus":Vector3(2,1,0),"fov":32.0,"speed":0.5,"t":0.5},
  {"eye":Vector3(4,3,-12),"focus":Vector3(0,1,0),"fov":26.0,"speed":0.25,"t":1.0}
 ]
 var s0=sp.sample(kfs_3,"catmull_rom",0.0)
 var s5=sp.sample(kfs_3,"catmull_rom",0.5)
 var s10=sp.sample(kfs_3,"catmull_rom",1.0)
 check(s0.eye.distance_to(kfs_3[0].eye)<0.01 and s5.eye.distance_to(kfs_3[1].eye)<0.01 and s10.eye.distance_to(kfs_3[2].eye)<0.01,"catmull_rom passes through all keyframes")
 var s25_cr=sp.sample(kfs_3,"catmull_rom",0.25)
 var s25_lin=sp.sample(kfs_3,"linear",0.25)
 check(s25_lin.eye.distance_to(kfs_3[0].eye.lerp(kfs_3[1].eye,0.5))<0.01,"linear matches exact lerp")
 check(s25_cr.eye.distance_to(s25_lin.eye)>0.2,"catmull_rom curves smoothly away from linear chord")
 check(s25_cr.speed>0.5 and s25_cr.speed<1.0 and s25_cr.fov>32.0 and s25_cr.fov<40.0,"spline interpolates speed and fov")

 var kfs_uneven=[
  {"eye":Vector3(0,2,0),"focus":Vector3.ZERO,"fov":45.0,"speed":1.0,"t":0.0},
  {"eye":Vector3(1,2,0),"focus":Vector3.ZERO,"fov":45.0,"speed":1.0,"t":0.33},
  {"eye":Vector3(1,2,0),"focus":Vector3.ZERO,"fov":45.0,"speed":1.0,"t":0.66},
  {"eye":Vector3(120,2,0),"focus":Vector3.ZERO,"fov":45.0,"speed":1.0,"t":1.0}
 ]
 var safe_pt=sp.sample(kfs_uneven,"catmull_rom",0.5)
 check(safe_pt.eye.is_finite(),"centripetal catmull_rom finite on uneven and coincident points")

 var kfs_bez_auto=[
  {"eye":Vector3(0,4,10),"focus":Vector3.ZERO,"fov":40.0,"speed":1.0,"t":0.0},
  {"eye":Vector3(10,4,0),"focus":Vector3.ZERO,"fov":30.0,"speed":0.5,"t":1.0}
 ]
 var kfs_bez_exp=[
  {"eye":Vector3(0,4,10),"focus":Vector3.ZERO,"fov":40.0,"speed":1.0,"t":0.0,"handle_out":Vector3(0,12,20)},
  {"eye":Vector3(10,4,0),"focus":Vector3.ZERO,"fov":30.0,"speed":0.5,"t":1.0,"handle_in":Vector3(20,12,0)}
 ]
 var b_auto=sp.sample(kfs_bez_auto,"bezier",0.5)
 var b_exp=sp.sample(kfs_bez_exp,"bezier",0.5)
 check(b_auto.eye.is_finite() and b_exp.eye.distance_to(b_auto.eye)>2.0,"bezier explicit handles shift curve")

 var kfs_nonuni=[
  {"eye":Vector3(0,3,0),"focus":Vector3.ZERO,"fov":45.0,"speed":1.0,"t":0.0},
  {"eye":Vector3(10,3,0),"focus":Vector3.ZERO,"fov":30.0,"speed":0.5,"t":0.2},
  {"eye":Vector3(20,3,0),"focus":Vector3.ZERO,"fov":25.0,"speed":0.25,"t":1.0}
 ]
 var nu_pt=sp.sample(kfs_nonuni,"linear",0.2)
 check(nu_pt.eye.distance_to(Vector3(10,3,0))<0.02 and absf(nu_pt.fov-30.0)<0.05,"non-uniform t hits keyframe accurately")

 # 12b. Free-camera spline playback + terrain clearance
 ground_fn=func(p):return 6.0 if p.x>4.0 and p.x<8.0 else 0.0
 var free_path=[{
  "kind":"free","frame":"wide","motion":"path","spline":"catmull_rom","seconds":3,"speed":1.0,"easing":"linear",
  "keyframes":[
   {"eye":[0,4,10],"focus":[0,1,0],"fov":45,"speed":1.0},
   {"eye":[6,1,6],"focus":[6,1,0],"fov":35,"speed":0.5},
   {"eye":[12,5,-8],"focus":[12,1,0],"fov":28,"speed":0.25}
  ]
 }]
 check(d.load_plan(free_path)=="ok","load free catmull_rom path plan")
 d.begin()
 d.tick(1.5)
 check(r.lens.global_position.y>=ground_y(r.lens.global_position)+0.39,"spline respects terrain clearance")
 check(absf(r.lens.fov-35.0)<1.5 and absf(d.speed-0.5)<0.05,"spline playback interpolates fov and speed")
 check(d.tick(1.6)=="done","free path completes cleanly")
 ground_fn=Callable()

 # 12c. Tracked vehicle bezier spline playback + mid-shot recovery
 var veh_path=[{
  "kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","spline":"bezier","seconds":4,"speed":1.0,"easing":"linear",
  "keyframes":[
   {"eye":[0,4,10],"focus":[0,0,0],"fov":42,"speed":1.0},
   {"eye":[10,5,0],"focus":[0,0,0],"fov":34,"speed":0.5},
   {"eye":[0,6,-10],"focus":[0,0,0],"fov":28,"speed":0.25}
  ]
 }]
 check(d.load_plan(veh_path)=="ok" and d.shots[0].motion==4,"load tracked vehicle bezier path (auto motion=path)")
 d.begin()
 vehicles[0].global_position=Vector3(20,0,0)
 for move_i in 30:d.tick(0.033)
 check(r.lens.global_position.x>15.0,"vehicle spline tracks moving unit")
 vehicles[0].dead=true
 var p_rec=d.tick(0.016)
 check(p_rec=="playing" and d.recoveries==1 and r.subject==vehicles[1],"vehicle spline recovers smoothly on unit loss")
 vehicles[0].dead=false
 vehicles[0].global_position=Vector3.ZERO

 # 12d. Atomic validation rejection
 check(d.load_plan([{"kind":"free","frame":"wide","motion":"path"}])=="invalid_keyframes","reject path without keyframes")
 check(d.load_plan([{"kind":"free","frame":"wide","motion":"orbit","keyframes":[{"eye":[0,4,10]},{"eye":[5,4,10]}]}])=="invalid_preset","reject keyframes with non-path motion")
 check(d.load_plan([{"kind":"free","frame":"wide","spline":"cubic","keyframes":[{"eye":[0,4,10]},{"eye":[5,4,10]}]}])=="invalid_spline","reject invalid spline mode")
 check(d.load_plan([{"kind":"free","frame":"wide","keyframes":[{"eye":[0,4,10]}]}])=="invalid_keyframes","reject <2 keyframes")
 var nine_kfs=[]
 for ki in 9:nine_kfs.append({"eye":[float(ki)*2.0,4.0,10.0]})
 check(d.load_plan([{"kind":"free","frame":"wide","keyframes":nine_kfs}])=="invalid_keyframes","reject >8 keyframes")
 check(d.load_plan([{"kind":"free","frame":"wide","keyframes":[{"eye":[0,4,10],"bogus":1},{"eye":[5,4,10]}]}])=="unknown_keyframe_field","reject unknown keyframe field")
 check(d.load_plan([{"kind":"free","frame":"wide","keyframes":[{"eye":[0,4,10],"t":0.0},{"eye":[5,4,10],"t":0.5},{"eye":[9,4,10],"t":0.3}]}])=="invalid_keyframes","reject non-monotonic t")
 check(d.shots.size()==1 and d.shots[0].motion==4,"atomic reject preserves prior path shot")

 # 12e. Manual UI keyframe editing & JSON save/load round-trip
 editor.action("kind0")
 r.apply_pose(Vector3(0,4,12),Vector3(0,1,0),45.0,0.0)
 d.shots=[]
 d.index=-1
 editor.action("add")
 r.apply_pose(Vector3(8,6,8),Vector3(1,1,0),35.0,0.0)
 editor.action("kf_add")
 check(d.shots[0].keyframes.size()==2 and d.shots[0].motion==4,"kf_add auto-seeds KF1 and adds KF2")
 r.apply_pose(Vector3(12,5,-4),Vector3(0,1,0),28.0,0.0)
 editor.action("kf_add")
 check(d.shots[0].keyframes.size()==3,"kf_add appends KF3")
 editor.action("spline_mode")
 check(d.shots[0].spline=="bezier","spline_mode cycles to bezier")
 editor.action("spline_mode")
 check(d.shots[0].spline=="linear","spline_mode cycles to linear")
 editor.action("spline_mode")
 check(d.shots[0].spline=="catmull_rom","spline_mode wraps to catmull_rom")
 editor.action("spline_mode")
 editor.ui.file_name.text="spline_test"
 editor.action("save_seq")
 d.shots=[]
 d.index=-1
 editor.action("load_seq")
 check(d.shots.size()==1 and d.shots[0].motion==4 and d.shots[0].spline=="bezier" and d.shots[0].keyframes.size()==3,"save/load round-trips bezier 3-keyframe path")
 check(absf(d.shots[0].keyframes[2].fov-28.0)<0.05,"save/load preserves keyframe fov")
 editor.action("kf_pop")
 check(d.shots[0].keyframes.size()==2,"kf_pop removes last keyframe")
 editor.action("kf_clear")
 check(d.shots[0].keyframes.is_empty() and d.shots[0].motion==0,"kf_clear resets shot to hold")

 # 12f. 300-tick spline playback micro-benchmark
 check(d.load_plan(free_path)=="ok","benchmark spline plan")
 editor.action("play")
 var st0=Time.get_ticks_usec()
 for frame_i in 300:
  editor._process(0.016)
 var st1=Time.get_ticks_usec()
 var avg_spline_us=float(st1-st0)/300.0
 print("PERF_SPLINE tick_us=",String.num(avg_spline_us,1))
 editor.leave()

 # 13. Milestone 0.5.0 checks: Battle-event director & hysteresis
 soldiers[0].dead=false
 soldiers[0].firing=false
 soldiers[0].ammo=10
 vehicles[0].dead=false
 vehicles[0].firing=false
 vehicles[0].ammo=10
 vehicles[1].dead=false
 vehicles[1].firing=false
 vehicles[1].ammo=10
 vehicles[2].dead=false
 vehicles[0].global_position=Vector3.ZERO
 vehicles[1].global_position=Vector3(16,0,0)
 vehicles[2].global_position=Vector3(-10,12,0)
 ground_fn=Callable()
 recover_pref="Recover"
 avoid_occlusion_pref="Off"
 event_director_pref="Off"
 event_hold_pref="3s"
 editor.enter()
 r=editor.rig
 d=editor.director

 # 13a. Pure events.gd detection (firing, destruction, flyover, arrival)
 var evm=editor.modules.events.new()
 evm.configure(true,2.0,4.0,["firing","destruction","arrival","flyover"])
 evm.reset(self,r)
 evm.note_manual_cut()
 vehicles[0].firing=true
 evm.observe(0.12,self,r)
 vehicles[0].firing=false
 var firing_inside=evm.consume("firing")
 check(firing_inside.is_empty(),"hysteresis blocks event inside min_hold")
 evm.observe(2.1,self,r)
 check(evm.consume("firing").is_empty(),"stale event past EVENT_TTL expires")
 soldiers[0].ammo=8
 evm.observe(0.12,self,r)
 var ammo_ev=evm.consume("firing")
 check(not ammo_ev.is_empty() and ammo_ev.type=="firing" and ammo_ev.unit==soldiers[0],"ammo drop triggers firing event")
 vehicles[1].ammo=9
 evm.observe(0.12,self,r)
 check(evm.consume("firing").is_empty(),"type cooldown blocks immediate re-trigger")

 evm.reset(self,r)
 evm.note_manual_cut()
 vehicles[2].global_position=Vector3(10,12,0)
 evm.observe(0.15,self,r)
 evm.observe(2.1,self,r)
 vehicles[2].global_position=Vector3(18,12,0)
 evm.observe(0.15,self,r)
 var fly_ev=evm.consume("flyover")
 check(not fly_ev.is_empty() and fly_ev.type=="flyover" and fly_ev.unit==vehicles[2],"fast helicopter triggers flyover")

 evm.reset(self,r)
 evm.note_manual_cut()
 var spawned=actor("Reinforcement",0)
 spawned.global_position=Vector3(24,0,0)
 soldiers.append(spawned)
 evm.observe(0.15,self,r)
 var arr_ev=evm.consume("arrival")
 check(arr_ev.is_empty(),"arrival held inside min_hold")
 evm.observe(0.3,self,r)
 # Priority preemption: destruction (100) vs arrival (60) after 0.75s, not at 0.3s
 evm.reset(self,r)
 evm.note_manual_cut()
 evm.push_event("arrival",vehicles[1],vehicles[1].global_position,2,"Arr")
 evm._last_cut_time=evm._sim_clock-0.3
 evm._active_priority=60
 evm.push_event("destruction",null,Vector3(5,0,0),2,"Boom")
 check(evm.consume("").is_empty(),"no preemption before MIN_PREEMPT_SEC")
 evm._last_cut_time=evm._sim_clock-0.8
 var pre_ev=evm.consume("")
 check(not pre_ev.is_empty() and pre_ev.type=="destruction","destruction preempts arrival after MIN_PREEMPT_SEC")
 soldiers.erase(spawned)
 spawned.queue_free()

 # 13b. Triggered-shot coordination & unit auto-binding
 vehicles[2].global_position=Vector3(-10,12,0)
 var trig_plan=[
  {"kind":"vehicle","unit":str(vehicles[0].get_instance_id()),"frame":"action","motion":"hold","seconds":5},
  {"kind":"air","frame":"wide","motion":"orbit","seconds":4,"trigger":"flyover"}
 ]
 check(d.load_plan(trig_plan)=="ok","load triggered shot plan")
 check(d.begin(),"begin triggered shot plan")
 d.tick(3.1)
 vehicles[2].global_position=Vector3(8,12,0)
 d.tick(0.15)
 check(d.index==1 and d.event_cuts==1 and d.shots[1].unit==vehicles[2],"flyover trigger cuts to shot 2 and binds helicopter")
 editor.stop("stopped")

 # 13c. Reactive overlay mode (non-destructive cut -> return -> done)
 vehicles[0].dead=false
 vehicles[1].dead=false
 vehicles[2].global_position=Vector3(-10,12,0)
 var react_plan=[
  {"kind":"free","frame":"wide","motion":"hold","seconds":2}
 ]
 var react_cfg={"enabled":true,"min_hold":1.0,"cooldown":4.0,"types":["destruction","firing","flyover","arrival"]}
 check(d.load_plan(react_plan,null,react_cfg)=="ok","load reactive events plan")
 check(d.begin(),"begin reactive events plan")
 d.tick(1.1)
 vehicles[1].dead=true
 d.tick(0.15)
 check(d.event_cuts>=1 and not d._reaction.is_empty() and d.last_event.type=="destruction","reactive destruction starts overlay cut")
 check(d.shots.size()==1 and d.shots[0].kind==0,"reactive overlay preserves original shots")
 d.tick(3.1)
 check(d._reaction.is_empty(),"reactive overlay returns to sequence")
 check(d.tick(2.1)=="done","reactive sequence finishes cleanly")
 editor.stop("done")
 check(editor.ui.status.text.find("1")>=0,"done status reports event cut count")
 vehicles[1].dead=false

 # 13d. Atomic validation rejection
 check(d.load_plan([{"kind":"free","frame":"wide","trigger":"explode"}])=="invalid_trigger","reject invalid trigger")
 check(d.load_plan([{"kind":"free","frame":"wide"}],null,{"bogus":true})=="unknown_events_field","reject unknown events field")
 check(d.load_plan([{"kind":"free","frame":"wide"}],null,{"min_hold":0.1})=="invalid_events","reject invalid min_hold")
 check(d.load_plan([{"kind":"free","frame":"wide"}],null,{"cooldown":99})=="invalid_events","reject invalid cooldown")
 check(d.load_plan([{"kind":"free","frame":"wide"}],null,{"types":["invalid"]})=="invalid_events","reject invalid event types")
 check(d.events_plan.get("enabled",false)==true and d.shots.size()==1,"atomic reject preserves prior events_plan")

 # 13e. Manual UI & JSON save/load round-trip
 await get_tree().process_frame
 await get_tree().process_frame
 await click_button(editor.ui.buttons.ev_toggle)
 check(d.events_armed,"ev_toggle arms reactive events")
 editor.action("ev_trigger")
 check(d.shots[0].trigger=="any","ev_trigger cycles to any")
 editor.action("ev_trigger")
 check(d.shots[0].trigger=="firing","ev_trigger cycles to firing")
 editor.ui.file_name.text="events_test"
 editor.action("save_seq")
 d.shots=[]
 d.index=-1
 d.events_plan={}
 editor.action("load_seq")
 check(d.shots.size()==1 and d.shots[0].trigger=="firing" and d.events_plan.get("enabled",false)==true,"save/load preserves trigger and events_plan")
 await click_button(editor.ui.buttons.ev_toggle)
 check(not d.events_armed,"ev_toggle disarms reactive events")

 # 13f. 300-tick event-director playback micro-benchmark
 check(d.load_plan(trig_plan,null,react_cfg)=="ok","benchmark events plan")
 editor.action("play")
 var et0=Time.get_ticks_usec()
 for frame_i in 300:
  editor._process(0.016)
 var et1=Time.get_ticks_usec()
 var avg_ev_us=float(et1-et0)/300.0
 print("PERF_EVENTS tick_us=",String.num(avg_ev_us,1))
 editor.leave()

 print("QA ",checks," checks, failures=",failed)
 if failed==0:print("DTC PASS")
 get_tree().quit(failed)
