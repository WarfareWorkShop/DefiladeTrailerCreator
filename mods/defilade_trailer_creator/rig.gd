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
const OCCLUSION_MARGIN = 0.55
const MIN_OCCLUSION_DIST = 1.6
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
var avoid_occlusion := false
var _target_focus := Vector3.ZERO
var _anchor := Vector3.ZERO
var _tracked_heading := 0.0
var _has_heading := false
var _eye_lift := 0.0
var _recovery_blend := 0.0
var _occlusion_frac := 1.0
var _ray_query: PhysicsRayQueryParameters3D
var _subject_rids := []
var _subject_rids_for := 0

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

func _reset_tracking_state():
 _has_heading=false
 _eye_lift=0.0
 _recovery_blend=0.0
 _occlusion_frac=1.0

func _unit_heading(u: Node3D) -> float:
 if not is_instance_valid(u):return NAN
 var f=-u.global_basis.z
 var flat=Vector2(f.x,f.z)
 if flat.length_squared()<=0.0004:return NAN
 return atan2(flat.x,flat.y)

func _sync_heading():
 if group==0 or not valid_unit(subject):
  _has_heading=false
  return
 var h=_unit_heading(subject)
 if is_finite(h):
  _tracked_heading=h
  _has_heading=true
 else:
  _has_heading=false

func reset(original: Camera3D):
 subject=null
 group=0
 framing=0
 velocity=Vector3.ZERO
 _reset_tracking_state()
 var dir=-original.global_basis.z.normalized()
 var eye=original.global_position
 focus=eye+dir*clampf((eye.y-ground(eye))/maxf(0.1,-dir.y),5,650)
 _target_focus=focus
 lens.fov=45
 if original.projection==Camera3D.PROJECTION_ORTHOGONAL:
  eye=focus-dir*maxf(3.0,original.size/(2*tan(deg_to_rad(22.5))))
 _pose(eye-focus)

func _pose(offset: Vector3, update_now: bool = true):
 distance=maxf(0.5,offset.length())
 yaw=atan2(offset.x,offset.z)
 pitch=clampf(asin(clampf(offset.y/distance,-1,1)),-1.51,1.51)
 if update_now:refresh(0.0)

func sightline_lift(from_pos: Vector3, eye_pos: Vector3) -> float:
 var req_y=maxf(eye_pos.y,ground(eye_pos)+0.45)
 for t in [0.25,0.5,0.75]:
  var p=from_pos.lerp(eye_pos,t)
  var g=ground(p)+0.25
  if g>from_pos.y+(req_y-from_pos.y)*t:
   req_y=maxf(req_y,from_pos.y+(g-from_pos.y)/t)
 return clampf(req_y-eye_pos.y,0.0,distance*1.5+8.0)

func best_slope_yaw(base_yaw: float, base_pitch: float, dist: float, target_focus: Vector3) -> float:
 var cp=cos(base_pitch)
 var sp=sin(base_pitch)
 var base_eye=target_focus+Vector3(sin(base_yaw)*cp,sp,cos(base_yaw)*cp)*dist
 var base_lift=sightline_lift(target_focus,base_eye)
 if base_lift<=0.35:return base_yaw
 var best_delta=0.0
 var best_score=base_lift
 for delta in [PI*0.25,-PI*0.25,PI*0.5,-PI*0.5,PI*0.75,-PI*0.75,PI]:
  var candidate_yaw=base_yaw+delta
  var eye=target_focus+Vector3(sin(candidate_yaw)*cp,sp,cos(candidate_yaw)*cp)*dist
  var score=sightline_lift(target_focus,eye)+0.15*absf(delta)
  if score<best_score:
   best_score=score
   best_delta=delta
 return base_yaw+best_delta

func frame(index: int):
 framing=index
 velocity=Vector3.ZERO
 var preset=SHOTS[group][index]
 lens.fov=preset[1]
 _pose(preset[0],false)
 if group!=0:
  yaw=best_slope_yaw(yaw,pitch,distance,focus)
 refresh(0.0)

func choose(unit: Node3D,kind: int):
 var was_free=(group==0)
 subject=unit
 group=kind
 focus=unit.global_position+Vector3.UP*HEIGHTS[kind]
 _target_focus=focus
 _anchor=focus
 _reset_tracking_state()
 _sync_heading()
 frame(1 if was_free or framing<0 else framing)

func recover_to(unit: Node3D,kind: int):
 subject=unit
 group=kind
 _target_focus=unit.global_position+Vector3.UP*HEIGHTS[kind]
 _sync_heading()
 _recovery_blend=0.85

func track_anchor(dt: float) -> Vector3:
 if group==0 or not valid_unit(subject):return _anchor
 var goal=subject.global_position+Vector3.UP*HEIGHTS[group]
 _target_focus=goal
 if dt<=0.0:
  _anchor=goal
  _recovery_blend=0.0
 else:
  var track_rate=4.5 if _recovery_blend>0.0 else 10.0
  if _recovery_blend>0.0:_recovery_blend=maxf(0.0,_recovery_blend-dt)
  _anchor=_anchor.lerp(goal,1.0-exp(-track_rate*dt))
 return _anchor

func apply_pose(target_eye: Vector3, target_focus: Vector3, target_fov: float, dt: float = 0.0):
 focus=target_focus
 _target_focus=target_focus
 lens.fov=clampf(target_fov,20.0,85.0)
 var offset=target_eye-target_focus
 distance=maxf(0.5,offset.length())
 yaw=atan2(offset.x,offset.z)
 pitch=clampf(asin(clampf(offset.y/distance,-1.0,1.0)),-1.51,1.51)
 refresh(dt)

func detach():
 subject=null
 group=0
 framing=-1
 _has_heading=false
 _recovery_blend=0.0

func detach_hold(at_focus: Vector3):
 subject=null
 group=0
 framing=-1
 _has_heading=false
 _recovery_blend=0.0
 focus=at_focus
 _target_focus=at_focus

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

func find_replacement(api,kind: int,near_pos: Vector3) -> Node3D:
 var best: Node3D=null
 var best_d2=INF
 for u in candidates(api,kind):
  var d2=u.global_position.distance_squared_to(near_pos)
  if d2<best_d2:
   best_d2=d2
   best=u
 return best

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

func _collect_rids(node: Node, out: Array):
 if node==null or out.size()>=16:return
 if node is CollisionObject3D:
  var rid: RID=node.get_rid()
  if rid.is_valid() and not out.has(rid):
   out.append(rid)
 for child in node.get_children():
  if out.size()>=16:break
  _collect_rids(child,out)

func _ensure_subject_rids():
 if not is_instance_valid(subject):
  if _subject_rids_for!=0:
   _subject_rids=[]
   _subject_rids_for=0
  return
 var sid=subject.get_instance_id()
 if sid==_subject_rids_for:return
 _subject_rids=[]
 _subject_rids_for=sid
 _collect_rids(subject,_subject_rids)
 var parent=subject.get_parent()
 if parent is CollisionObject3D and _subject_rids.size()<16:
  var prid: RID=parent.get_rid()
  if prid.is_valid() and not _subject_rids.has(prid):
   _subject_rids.append(prid)

func _is_structure_collider(collider) -> bool:
 if not is_instance_valid(collider) or collider==subject:return false
 if collider.get("team")!=null:return false
 return collider is StaticBody3D or collider is AnimatableBody3D or collider is CSGShape3D

func occlusion_distance(from_pos: Vector3, eye_pos: Vector3) -> float:
 if not avoid_occlusion or not is_instance_valid(lens) or not lens.is_inside_tree():return -1.0
 if from_pos.distance_to(eye_pos)<=MIN_OCCLUSION_DIST:return -1.0
 var world=lens.get_world_3d()
 if world==null:return -1.0
 var space=world.direct_space_state
 if space==null:return -1.0
 if _ray_query==null:
  _ray_query=PhysicsRayQueryParameters3D.new()
  _ray_query.collide_with_areas=false
  _ray_query.collide_with_bodies=true
  _ray_query.hit_from_inside=false
  _ray_query.hit_back_faces=false
 _ensure_subject_rids()
 var exclude: Array[RID]=[]
 for rid in _subject_rids:exclude.append(rid)
 _ray_query.from=from_pos
 _ray_query.to=eye_pos
 for attempt in 2:
  _ray_query.exclude=exclude
  var hit=space.intersect_ray(_ray_query)
  if hit.is_empty():return -1.0
  var collider=hit.get("collider")
  if _is_structure_collider(collider):
   return from_pos.distance_to(hit.get("position",eye_pos))
  var hrid=hit.get("rid")
  if hrid is RID and hrid.is_valid() and not exclude.has(hrid):
   exclude.append(hrid)
  else:
   return -1.0
 return -1.0

func refresh(dt: float = 0.0):
 var offset=Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*distance
 var raw_eye=focus+offset
 var target_lift=sightline_lift(focus,raw_eye)
 if dt<=0.0:_eye_lift=target_lift
 else:_eye_lift=lerpf(_eye_lift,target_lift,1.0-exp(-8.0*dt))
 var eye=raw_eye
 eye.y+=_eye_lift
 eye.y=maxf(ground(eye)+0.4,eye.y)
 if avoid_occlusion:
  var total_dist=focus.distance_to(eye)
  var target_frac=1.0
  if total_dist>MIN_OCCLUSION_DIST:
   var hit_dist=occlusion_distance(focus,eye)
   if hit_dist>=0.0:
    var safe_dist=clampf(hit_dist-OCCLUSION_MARGIN,minf(total_dist,MIN_OCCLUSION_DIST),total_dist)
    target_frac=clampf(safe_dist/total_dist,0.05,1.0)
  if dt<=0.0:
   _occlusion_frac=target_frac
  else:
   var rate=18.0 if target_frac<_occlusion_frac else 5.0
   _occlusion_frac=lerpf(_occlusion_frac,target_frac,1.0-exp(-rate*dt))
  if _occlusion_frac<0.999:
   eye=focus.lerp(eye,_occlusion_frac)
   eye.y=maxf(ground(eye)+0.4,eye.y)
 else:
  _occlusion_frac=1.0
 var dir=focus-eye
 if dir.length_squared()>0.001:
  var up=Vector3.UP
  if absf(dir.normalized().dot(Vector3.UP))>0.995:
   up=Vector3(sin(yaw),0.0,cos(yaw))
   if up.length_squared()<0.001:up=Vector3.FORWARD
  lens.look_at_from_position(eye,focus,up.normalized())

func advance(dt: float,axis: Vector3,fast: bool,follow_heading: bool = false):
 if group!=0:
  if not valid_unit(subject):
   detach()
   return false
  var goal=subject.global_position+Vector3.UP*HEIGHTS[group]
  _target_focus=goal
  if dt<=0.0:
   focus=goal
   _recovery_blend=0.0
   _sync_heading()
  else:
   var track_rate=4.5 if _recovery_blend>0.0 else 10.0
   if _recovery_blend>0.0:_recovery_blend=maxf(0.0,_recovery_blend-dt)
   focus=focus.lerp(goal,1.0-exp(-track_rate*dt))
   if follow_heading:
    var h=_unit_heading(subject)
    if is_finite(h):
     if not _has_heading:
      _tracked_heading=h
      _has_heading=true
     else:
      var prev=_tracked_heading
      var delta_h=wrapf(h-prev,-PI,PI)
      if absf(delta_h)>0.002:
       var step=delta_h*(1.0-exp(-3.5*dt))
       _tracked_heading=wrapf(prev+step,-PI,PI)
       yaw+=step
 if not axis.is_zero_approx() and group!=0:detach()
 var direction=Basis(Vector3.UP,yaw)*axis.limit_length()
 var rate=clampf(distance*0.6,3,44)*(3.0 if fast else 1.0)
 velocity=velocity.lerp(direction*rate,1-exp(-14*dt))
 if velocity.length_squared()>0.0001:
  focus+=velocity*dt
  _target_focus=focus
  framing=-1
 refresh(dt)
 return true

func display_name(u):
 for field in ["es_unit_id","unit_id","display_name"]:
  if u.has_meta(field):
   var label=str(u.get_meta(field)).trim_prefix("es_").replace("_"," ")
   if not label.is_empty():return label.capitalize().left(64)
 return str(u.name).left(64)
