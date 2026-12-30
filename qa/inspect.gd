extends Node

class Actor extends Node3D:
 var team=0
 var dead=false
 var heli=null
 var hp=10
 var kind="APC"

var camera
var arena
var online=false
var lang="es-ES"
var preference="Auto"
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
func ground_y(_p):return 0.0
func register_setting(_key,_spec):pass
func get_setting(_key,_fallback):return preference
func set_setting(_key,value):preference=value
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
 print("QA ",checks," checks, failures=",failed)
 if failed==0:print("DTC PASS")
 get_tree().quit(failed)
