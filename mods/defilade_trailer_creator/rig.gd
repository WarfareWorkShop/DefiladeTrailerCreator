extends RefCounted

# Eye offsets and vertical FOV from the original desert shoot.
# Rows are free view, infantry, armour and aircraft. Columns are wide, action and close.
const SHOTS = [
 [[Vector3(10,55,49),48],[Vector3(13,10,19),43],[Vector3(6,2.4,8),39]],
 [[Vector3(5,2.4,6.1),37],[Vector3(-3,1.26,6.6),31],[Vector3(-2,1.5,2.4),30]],
 [[Vector3(-19,23,26),41],[Vector3(10,4.7,12),30],[Vector3(6,1.8,5.2),30]],
 [[Vector3(10,8,-20),35],[Vector3(18,3,-19),32],[Vector3(12,2,8),31]]
]
const HEIGHTS = [0.0,1.1,1.45,1.2]
var lens: Camera3D
var arena
var subject: Node3D
var focus: Vector3
var group := 0
var framing := 0
var distance := 1.0
var yaw := 0.0
var pitch := 0.0
var velocity := Vector3.ZERO

func start(game,original: Camera3D):
 arena=game.get("arena")
 lens=Camera3D.new()
 lens.name="TrailerCreatorLens"
 lens.near=0.075
 lens.far=maxf(1900.0,original.far)
 # The default Godot mask omits Defilade's terrain.
 lens.cull_mask=original.cull_mask
 game.add_child(lens)
 lens.make_current()
 reset(original)

func ground(p: Vector3) -> float:
 if is_instance_valid(arena) and arena.has_method("ground_y"):
  var y: float=arena.ground_y(p)
  if is_finite(y): return y
 return 0.0

func reset(original: Camera3D):
 subject=null
 group=0
 framing=0
 velocity=Vector3.ZERO
 var dir=-original.global_basis.z.normalized()
 var eye=original.global_position
 focus=eye+dir*clampf((eye.y-ground(eye))/maxf(0.1,-dir.y),5,650)
 lens.fov=45
 if original.projection==Camera3D.PROJECTION_ORTHOGONAL:
  eye=focus-dir*maxf(3.0,original.size/(2*tan(deg_to_rad(22.5))))
 _pose(eye-focus)

func _pose(offset: Vector3):
 distance=maxf(0.5,offset.length())
 yaw=atan2(offset.x,offset.z)
 pitch=clampf(asin(clampf(offset.y/distance,-1,1)),-1.51,1.51)
 refresh()

func frame(index: int):
 framing=index
 velocity=Vector3.ZERO
 var preset=SHOTS[group][index]
 lens.fov=preset[1]
 _pose(preset[0])

func choose(unit: Node3D,kind: int):
 subject=unit
 group=kind
 focus=unit.global_position+Vector3.UP*HEIGHTS[kind]
 frame(1 if framing<0 or framing==0 else framing)

func detach():
 subject=null
 group=0
 framing=-1

func valid_unit(unit) -> bool:
 if not is_instance_valid(unit) or not unit is Node3D or not unit.is_inside_tree() or unit.is_queued_for_deletion():return false
 if unit.get("dead")==true or unit.get("bay_hidden")==true or unit.get("destroyed")==true:return false
 var hp=unit.get("hp")
 if (hp is int or hp is float) and hp<=0:return false
 return not str(unit.name).begins_with("Wreck")

func kind_of(unit) -> int:
 var heli=unit.get("heli")
 return 3 if (heli is Object and is_instance_valid(heli)) or (heli is bool and heli) else 2

func candidates(api,kind: int) -> Array:
 var result=[]
 var team=api.get_player_team()
 var list=api.get_soldiers() if kind==1 else api.get_vehicles()
 for unit in list:
  if not valid_unit(unit):continue
  if team>=0 and unit.get("team")!=team:continue
  if kind!=1 and kind_of(unit)!=kind:continue
  result.append(unit)
 return result

func pick(api,pixel: Vector2) -> bool:
 var best=null
 var radius=clampf(lens.get_viewport().get_visible_rect().size.y*0.04,30,90)
 var kind=0
 for k in [1,2,3]:
  for u in candidates(api,k):
   var at=u.global_position+Vector3.UP*HEIGHTS[k]
   if lens.is_position_behind(at):continue
   var d=pixel.distance_to(lens.unproject_position(at))
   if d<radius:
    best=u
    radius=d
    kind=k
 if best==null:return false
 choose(best,kind)
 return true

func rotate_by(delta: Vector2):
 yaw-=delta.x*0.004
 pitch=clampf(pitch+delta.y*0.004,-1.49,1.49)
 framing=-1
 if group==0:
  focus=lens.global_position-Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*distance
 refresh()

func refresh():
 var offset=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*distance
 var eye=focus+offset
 eye.y=maxf(ground(eye)+0.4,eye.y)
 if eye.distance_squared_to(focus)>0.001:
  lens.look_at_from_position(eye,focus,Vector3.UP)

func advance(dt: float,axis: Vector3,fast: bool):
 if group!=0:
  if not valid_unit(subject):
   detach()
   return false
  focus=subject.global_position+Vector3.UP*HEIGHTS[group]
 if not axis.is_zero_approx() and group!=0:detach()
 var direction=Basis(Vector3.UP,yaw)*axis.limit_length()
 var rate=clampf(distance*0.6,3,44)*(3.0 if fast else 1.0)
 velocity=velocity.lerp(direction*rate,1-exp(-14*dt))
 if velocity.length_squared()>0.0001:
  focus+=velocity*dt
  framing=-1
 refresh()
 return true

func display_name(u):
 for field in ["es_unit_id","unit_id","display_name"]:
  if u.has_meta(field):
   var label=str(u.get_meta(field)).trim_prefix("es_").replace("_"," ")
   if not label.is_empty():return label.capitalize().left(64)
 return str(u.name).left(64)
