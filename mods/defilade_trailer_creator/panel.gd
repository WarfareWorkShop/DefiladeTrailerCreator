extends CanvasLayer

signal action(id)
const MASK=1<<19
const GOLD=Color("#ffc457")
const TEXT=Color("#f4f6f7")
const MUTED=Color("#b0bec9")
const INK=Color("#121b23")
var words
var buttons={}
var left
var strip
var manual
var agent
var brief
var file_name
var status
var focus_name
var fov
var length_label
var summary
var details
var kf_info
var ev_info
var names
var frames
var moves
var bridge_info
var boxes={}

func skin(color,radius=5,pad=0):
 var s=StyleBoxFlat.new()
 s.bg_color=color
 s.set_corner_radius_all(radius)
 s.set_content_margin_all(pad)
 return s

func card(width):
 var p=PanelContainer.new()
 var bg=skin(Color("#101922f7"),10,17)
 bg.border_color=Color("#41505a")
 bg.set_border_width_all(1)
 bg.shadow_size=8
 bg.shadow_color=Color(0,0,0,0.3)
 p.add_theme_stylebox_override("panel",bg)
 p.custom_minimum_size.x=width
 add_child(p)
 return p

func stack(parent,space=8):
 var v=VBoxContainer.new()
 v.add_theme_constant_override("separation",space)
 parent.add_child(v)
 return v

func row(parent):
 var h=HBoxContainer.new()
 h.add_theme_constant_override("separation",6)
 parent.add_child(h)
 return h

func caption(parent,value,size=14,color=TEXT,flex=false):
 var l=Label.new()
 l.text=value
 l.add_theme_color_override("font_color",color)
 l.add_theme_font_size_override("font_size",size)
 if flex:
  l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  l.clip_text=true
 parent.add_child(l)
 return l

func button(parent,id,title,width=0,toggle=false,primary=false):
 var b=Button.new()
 b.text=title
 b.tooltip_text=words.get('hint_'+id,'')
 b.focus_mode=Control.FOCUS_NONE
 b.custom_minimum_size=Vector2(width,34)
 if width==0:b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 b.toggle_mode=toggle
 for state in boxes:
  b.add_theme_stylebox_override(state,boxes["pressed"] if primary and state!="disabled" else boxes[state])
 for state in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_disabled_color"]:
  b.add_theme_color_override(state,Color("#81909a") if state=="font_disabled_color" else (INK if primary or "pressed" in state else TEXT))
 b.add_theme_font_size_override("font_size",14)
 b.pressed.connect(func():action.emit(id))
 parent.add_child(b)
 buttons[id]=b
 return b

func section(parent,num,title):
 var h=row(parent)
 h.custom_minimum_size.y=30
 caption(h,num+"  ",13,GOLD)
 caption(h,title,17)

func mark(node):
 if node is CanvasItem:node.visibility_layer=MASK
 for child in node.get_children():mark(child)

func setup(strings,preference):
 auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED
 words=strings
 layer=110
 boxes={"normal":skin(Color("#263440")),"hover":skin(Color("#405464")),
  "pressed":skin(GOLD),"hover_pressed":skin(Color("#ffd37c")),"disabled":skin(Color("#1b2731"))}
 names=[words.free,words.infantry,words.vehicle,words.air]
 frames=[words.wide,words.action,words.close]
 moves=[words.hold,words.push,words.orbit,words.pull,words.path]
 left=card(368)
 var v=stack(left,9)
 var h=row(v)
 caption(h,"DEFILADE",16,GOLD)
 caption(h,"TRAILER CREATOR",16)
 caption(h,"  0.5.0",12,MUTED,true)
 button(h,"exit","×",34)
 h=row(v)
 caption(h,words.language,14,MUTED,true)
 for option in [["auto","Auto","Auto"],["en","EN","English"],["es","ES","Español"]]:
  var choice=button(h,option[0],option[1],66,true)
  choice.set_pressed_no_signal(preference==option[2])
 h=row(v)
 button(h,"manual",words.manual,0,true)
 button(h,"agent",words.ai,0,true)
 manual=stack(v)
 section(manual,"01",words.subject)
 for i in 4:
  if i%2==0:h=row(manual)
  button(h,"kind"+str(i),names[i],0,true)
 h=row(manual)
 button(h,"prev","‹",36)
 focus_name=caption(h,"",14,MUTED,true)
 focus_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 button(h,"next","›",36)
 section(manual,"02",words.framing)
 h=row(manual)
 for i in 3:button(h,"frame"+str(i),frames[i],0,true)
 h=row(manual)
 button(h,"out","−",36)
 fov=caption(h,"",14,TEXT,true)
 fov.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 button(h,"in","+",36)
 button(h,"reset",words.reset_view,112)
 h=row(manual)
 for i in 4:button(h,"motion"+str(i),moves[i],0,true)
 section(manual,"03",words.timing)
 h=row(manual)
 button(h,"pause",words.pause,0,true)
 for i in 3:button(h,"rate"+str(i),[words.rate_slow,words.rate_half,"1×"][i],0,true)
 h=row(manual)
 button(h,"short","−",36)
 length_label=caption(h,"",15,TEXT,true)
 length_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 button(h,"long","+",36)
 button(h,"add",words.add_shot,166,false,true)
 caption(manual,words.motion_help,13,MUTED)
 caption(manual,words.mouse_help,13,MUTED)
 agent=stack(v,11)
 section(agent,"01",words.describe)
 brief=TextEdit.new()
 brief.custom_minimum_size=Vector2(310,117)
 brief.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
 brief.placeholder_text=words.placeholder
 brief.add_theme_font_size_override("font_size",15)
 brief.add_theme_stylebox_override("normal",skin(Color("#263440"),5,9))
 agent.add_child(brief)
 button(agent,"share",words.share,0,false,true)
 section(agent,"02",words.direction)
 for line in [words.external1,
  words.external2,
  words.external3,
  words.disconnect]:
  caption(agent,line,14,MUTED)
 button(agent,"permission",words.allow_no,0,true)
 bridge_info=caption(agent,"",14,GOLD,true)
 agent.hide()
 status=caption(v,"",14,GOLD,true)
 button(v,"clean",words.clean)
 strip=card(546)
 v=stack(strip,8)
 h=row(v)
 caption(h,words.sequence,14,GOLD)
 summary=caption(h,"",14,TEXT,true)
 button(h,"rec",words.rec,76,true)
 button(h,"play",words.play,126,false,true)
 h=row(v)
 for i in 12:button(h,"cut"+str(i),"%02d"%(i+1),0,true)
 h=row(v)
 details=caption(h,"",14,MUTED,true)
 button(h,"left","‹",32)
 button(h,"right","›",32)
 button(h,"replace",words.update_shot,88)
 button(h,"remove",words.delete_shot,65)
 h=row(v)
 kf_info=caption(h,"",13,MUTED,true)
 button(h,"spline_mode",words.spline_catmull,102)
 button(h,"kf_add",words.kf_add,98)
 button(h,"kf_pop",words.kf_pop,74)
 button(h,"kf_clear","×",34)
 h=row(v)
 ev_info=caption(h,"",13,MUTED,true)
 button(h,"ev_toggle",words.events_btn,98,true)
 button(h,"ev_trigger",words.trig_none,146)
 h=row(v)
 button(h,"file_prev","‹",32)
 file_name=LineEdit.new()
 file_name.placeholder_text=words.seq_placeholder
 file_name.max_length=48
 file_name.custom_minimum_size=Vector2(120,34)
 file_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 file_name.add_theme_font_size_override("font_size",14)
 file_name.add_theme_color_override("font_color",TEXT)
 file_name.add_theme_color_override("font_placeholder_color",MUTED)
 file_name.add_theme_stylebox_override("normal",skin(Color("#263440"),5,8))
 file_name.add_theme_stylebox_override("focus",skin(Color("#304250"),5,8))
 file_name.add_theme_stylebox_override("read_only",skin(Color("#1b2731"),5,8))
 file_name.text_submitted.connect(func(_t):file_name.release_focus())
 h.add_child(file_name)
 button(h,"file_next","›",32)
 button(h,"save_seq",words.save_seq,94)
 button(h,"load_seq",words.load_seq,94)
 mark(self)
 left.minimum_size_changed.connect(layout,CONNECT_DEFERRED)
 strip.minimum_size_changed.connect(layout,CONNECT_DEFERRED)
 get_viewport().size_changed.connect(layout)
 layout()

func layout():
 var size=get_viewport().get_visible_rect().size
 left.size=left.get_combined_minimum_size()
 strip.size=strip.get_combined_minimum_size()
 var zoom=minf(size.y/maxf(810.0,left.size.y+40),size.x/(left.size.x+strip.size.x+60))
 zoom=clampf(zoom,0.25,1.65)
 left.scale=Vector2.ONE*zoom
 strip.scale=left.scale
 left.position=Vector2.ONE*20*zoom
 strip.position=size-(strip.size+Vector2.ONE*20)*zoom

func contains(point):
 for c in [left,strip]:
  if visible and Rect2(c.position,c.size*c.scale).has_point(point):return true
 return false

func select(prefix,count,choice):
 for i in count:buttons[prefix+str(i)].set_pressed_no_signal(i==choice)

func update_view(d,ai,paused,note,rec_armed=false):
 var r=d.rig
 manual.visible=not ai
 agent.visible=ai
 buttons.manual.set_pressed_no_signal(not ai)
 buttons.agent.set_pressed_no_signal(ai)
 select("kind",4,r.group)
 select("frame",3,r.framing)
 select("motion",4,d.motion)
 select("rate",3,d.RATES.find(d.speed))
 buttons.pause.set_pressed_no_signal(paused)
 buttons.prev.disabled=r.group==0
 buttons.next.disabled=r.group==0
 focus_name.text=words.pick if r.group==0 else r.display_name(r.subject) if r.valid_unit(r.subject) else "—"
 fov.text=words.zoom%roundi(r.lens.fov)
 length_label.text="%d s"%d.seconds
 buttons.short.disabled=d.seconds<=1
 buttons.long.disabled=d.seconds>=15
 buttons.add.disabled=d.shots.size()>=12
 status.text=note
 var total=0
 for s in d.shots:total+=s.seconds
 summary.text="   %02d / 12     %02d:%02d"%[d.shots.size(),int(total/60.0),total%60]
 var idx=d.index
 select("cut",12,idx)
 for i in 12:buttons["cut"+str(i)].disabled=i>=d.shots.size()
 buttons.left.disabled=ai or idx<=0
 buttons.right.disabled=ai or idx<0 or idx>=d.shots.size()-1
 buttons.replace.disabled=ai or idx<0
 buttons.remove.disabled=ai or idx<0
 buttons.rec.disabled=ai or idx<0
 buttons.rec.set_pressed_no_signal(rec_armed)
 buttons.play.disabled=idx<0
 file_name.editable=not ai
 buttons.file_prev.disabled=ai
 buttons.file_next.disabled=ai
 buttons.save_seq.disabled=ai or d.shots.is_empty()
 buttons.load_seq.disabled=ai
 if idx<0:
  details.text=words.first_shot
  kf_info.text=words.kf_status%0
  kf_info.add_theme_color_override("font_color",MUTED)
  buttons.spline_mode.text=words.spline_catmull
  buttons.spline_mode.disabled=true
  buttons.kf_add.disabled=true
  buttons.kf_pop.disabled=true
  buttons.kf_clear.disabled=true
 else:
  var s=d.shots[idx]
  var kfs: Array=s.get("keyframes",[])
  var sp=str(s.get("spline","catmull_rom"))
  kf_info.text=words.kf_status%kfs.size()
  kf_info.add_theme_color_override("font_color",GOLD if kfs.size()>=2 else MUTED)
  buttons.spline_mode.text=words.spline_bezier if sp=="bezier" else (words.spline_linear if sp=="linear" else words.spline_catmull)
  buttons.spline_mode.disabled=ai
  buttons.kf_add.disabled=ai or kfs.size()>=8
  buttons.kf_pop.disabled=ai or kfs.is_empty()
  buttons.kf_clear.disabled=ai or kfs.is_empty()
  if s.motion==4:
   details.text="%s  ·  %s (%d)  ·  %d s"%[names[s.kind],moves[4],kfs.size(),s.seconds]
  else:
   details.text="%s  ·  %s  ·  %d s"%[names[s.kind],moves[s.motion],s.seconds]
 var ev_on=d.events_armed or bool(d.events_plan.get("enabled",false))
 ev_info.text=words.events_on%d.event_cuts if ev_on else words.events_off
 ev_info.add_theme_color_override("font_color",GOLD if ev_on else MUTED)
 buttons.ev_toggle.disabled=ai
 buttons.ev_toggle.set_pressed_no_signal(d.events_armed)
 var trig_key="trig_none"
 if idx>=0:
  var tname=str(d.shots[idx].get("trigger",""))
  if not tname.is_empty():trig_key="trig_"+tname
 buttons.ev_trigger.text=words.get(trig_key,words.trig_none)
 buttons.ev_trigger.disabled=ai or idx<0
 layout()
