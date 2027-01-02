extends RefCounted

# Lightweight battle-event detector with priority queue, cooldowns, and hysteresis.
# Observes unit state deltas (firing, destruction, arrivals, flyovers) without altering battle state.
const TYPES = ["firing", "destruction", "arrival", "flyover"]
const TRIGGERS = ["", "any", "firing", "destruction", "arrival", "flyover"]
const PRIORITIES = {"destruction": 100, "firing": 80, "flyover": 70, "arrival": 60}
const TYPE_COOLDOWN = {"destruction": 1.5, "firing": 3.0, "flyover": 3.5, "arrival": 3.5}
const PREEMPT_MARGIN = 20
const MIN_PREEMPT_SEC = 0.75
const EVENT_TTL = 1.8
const POLL_INTERVAL = 0.1
const MAX_QUEUE = 16

var enabled := false
var min_hold := 3.0
var unit_cooldown := 6.0
var allowed_types := ["firing", "destruction", "arrival", "flyover"]

var _sim_clock := 0.0
var _poll_accum := 0.0
var _last_cut_time := -100.0
var _active_priority := 0
var _known := {}
var _seeded := false
var _unit_cd := {}
var _type_cd := {}
var _queue := []

func configure(is_enabled: bool, hold_sec: float, cd_sec: float, types_list: Array):
 enabled = is_enabled
 min_hold = clampf(hold_sec, 1.0, 10.0)
 unit_cooldown = clampf(cd_sec, 1.0, 20.0)
 var filtered := []
 for t in types_list:
  var name = str(t).strip_edges().to_lower()
  if name in TYPES and not name in filtered:
   filtered.append(name)
 allowed_types = filtered if not filtered.is_empty() else TYPES.duplicate()

func reset(api = null, rig = null):
 _sim_clock = 0.0
 _poll_accum = 0.0
 _last_cut_time = -100.0
 _active_priority = 0
 _known = {}
 _seeded = false
 _unit_cd = {}
 _type_cd = {}
 _queue = []
 if api != null and rig != null:
  _scan(api, rig, 0.0)
  _seeded = true

func note_manual_cut():
 _last_cut_time = _sim_clock
 _active_priority = 0

func _is_cooling(ev_type: String, unit_id: int) -> bool:
 var last_t = float(_type_cd.get(ev_type, -100.0))
 if _sim_clock - last_t < float(TYPE_COOLDOWN.get(ev_type, 2.0)):
  return true
 if unit_id != 0:
  var key = "%s:%d" % [ev_type, unit_id]
  var last_u = float(_unit_cd.get(key, -100.0))
  if _sim_clock - last_u < unit_cooldown:
   return true
 return false

func _prune_queue():
 var kept := []
 for ev in _queue:
  if _sim_clock - float(ev.t) <= EVENT_TTL:
   kept.append(ev)
 _queue = kept

func _read_ammo(u) -> float:
 var a = u.get("ammo")
 if a is int or a is float:
  return float(a)
 return -1.0

func _read_hp(u) -> float:
 var h = u.get("hp")
 if h is int or h is float:
  return float(h)
 return 1.0

func _is_firing(u) -> bool:
 return u.get("firing") == true or u.get("is_firing") == true or u.get("shooting") == true or u.get("muzzle_flash") == true

func push_event(ev_type: String, unit, pos: Vector3, kind: int = 0, label: String = "") -> bool:
 if not ev_type in allowed_types:
  return false
 var uid = unit.get_instance_id() if is_instance_valid(unit) else 0
 if _is_cooling(ev_type, uid):
  return false
 var prio = int(PRIORITIES.get(ev_type, 50))
 var ev = {
  "type": ev_type,
  "priority": prio,
  "unit": unit if is_instance_valid(unit) else null,
  "unit_id": uid,
  "kind": kind,
  "pos": pos,
  "label": label,
  "t": _sim_clock
 }
 _prune_queue()
 if _queue.size() >= MAX_QUEUE:
  var drop_idx = -1
  var drop_prio = 9999
  for i in _queue.size():
   var p = int(_queue[i].priority)
   if p < drop_prio:
    drop_prio = p
    drop_idx = i
  if drop_idx >= 0 and prio >= drop_prio:
   _queue.remove_at(drop_idx)
  else:
   return false
 _queue.append(ev)
 return true

func _scan(api, rig, dt_obs: float):
 if api == null or rig == null:
  return
 var team = api.get_player_team()
 var focus_pos = rig.focus
 var seen := {}
 var moving_vehicles := []
 for group_idx in 2:
  var list = api.get_soldiers() if group_idx == 0 else api.get_vehicles()
  if not list is Array:
   continue
  for u in list:
   if not is_instance_valid(u) or not u is Node3D or not u.is_inside_tree():
    continue
   var uid = u.get_instance_id()
   seen[uid] = true
   var ut = u.get("team")
   var is_friendly = (team < 0 or ut == team)
   var k = 1 if group_idx == 0 else rig.kind_of(u)
   var valid = rig.valid_unit(u)
   var pos = u.global_position
   var hp = _read_hp(u)
   var ammo = _read_ammo(u)
   var label = rig.display_name(u)
   if _known.has(uid):
    var prev = _known[uid]
    var prev_valid = bool(prev.valid)
    if prev_valid and not valid:
     if is_friendly or pos.distance_to(focus_pos) <= 140.0:
      push_event("destruction", null, prev.pos, int(prev.kind), label)
    elif _seeded and valid and is_friendly:
     var firing_now = _is_firing(u) or (ammo >= 0.0 and float(prev.ammo) >= 0.0 and ammo < float(prev.ammo))
     if firing_now:
      push_event("firing", u, pos, k, label)
     var spd = pos.distance_to(prev.pos) / maxf(0.01, dt_obs) if dt_obs > 0.001 else 0.0
     if k == 3 and spd >= 10.0 and pos.distance_to(focus_pos) <= 140.0:
      push_event("flyover", u, pos, k, label)
     elif k == 2 and spd >= 3.5 and pos.distance_to(focus_pos) <= 90.0:
      moving_vehicles.append({"unit": u, "pos": pos, "kind": k, "label": label})
   elif _seeded and valid and is_friendly:
    push_event("arrival", u, pos, k, label)
   _known[uid] = {
    "pos": pos,
    "hp": hp,
    "ammo": ammo,
    "kind": k,
    "team": ut if ut is int else -1,
    "valid": valid,
    "label": label,
    "t": _sim_clock
   }
 if _seeded:
  for uid in _known.keys():
   if not seen.has(uid):
    var prev = _known[uid]
    if bool(prev.valid):
     if team < 0 or int(prev.team) == team or prev.pos.distance_to(focus_pos) <= 140.0:
      push_event("destruction", null, prev.pos, int(prev.kind), str(prev.label))
    _known.erase(uid)
  if moving_vehicles.size() >= 2:
   var lead = moving_vehicles[0]
   push_event("arrival", lead.unit, lead.pos, int(lead.kind), str(lead.label))

func observe(dt: float, api, rig):
 var step_dt = maxf(0.0, dt)
 _sim_clock += step_dt
 _prune_queue()
 if not _seeded:
  _scan(api, rig, 0.0)
  _seeded = true
  _poll_accum = 0.0
  return
 _poll_accum += step_dt
 if _poll_accum >= POLL_INTERVAL:
  var obs_dt = _poll_accum
  _poll_accum = 0.0
  _scan(api, rig, obs_dt)

func can_cut(ev_priority: int) -> bool:
 var elapsed_since_cut = _sim_clock - _last_cut_time
 if elapsed_since_cut >= min_hold:
  return true
 if elapsed_since_cut >= MIN_PREEMPT_SEC and ev_priority >= _active_priority + PREEMPT_MARGIN:
  return true
 return false

func consume(filter_type: String = "") -> Dictionary:
 _prune_queue()
 if _queue.is_empty():
  return {}
 var want = filter_type.strip_edges().to_lower()
 var match_any = (want.is_empty() or want == "any")
 var best_idx = -1
 var best_prio = -1
 for i in _queue.size():
  var ev = _queue[i]
  if not match_any and str(ev.type) != want:
   continue
  var p = int(ev.priority)
  if p > best_prio:
   best_prio = p
   best_idx = i
 if best_idx < 0:
  return {}
 var picked = _queue[best_idx]
 if not can_cut(int(picked.priority)):
  return {}
 _queue.remove_at(best_idx)
 _last_cut_time = _sim_clock
 _active_priority = int(picked.priority)
 var ev_type = str(picked.type)
 _type_cd[ev_type] = _sim_clock
 var uid = int(picked.get("unit_id", 0))
 if uid != 0:
  _unit_cd["%s:%d" % [ev_type, uid]] = _sim_clock
 return picked
