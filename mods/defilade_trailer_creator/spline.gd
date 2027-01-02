extends RefCounted

# Pure spline evaluator for 0.4.0 keyframed camera paths.
# Supports centripetal Catmull-Rom, cubic Bezier, and linear interpolation.
const MODES = ["catmull_rom", "bezier", "linear"]
const MIN_KEYFRAMES = 2
const MAX_KEYFRAMES = 8

static func _safe_knot(prev: float, a: Vector3, b: Vector3) -> float:
 var d = a.distance_to(b)
 return prev + maxf(0.001, sqrt(d))

static func centripetal_catmull_rom(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, u: float) -> Vector3:
 var t0 = 0.0
 var t1 = _safe_knot(t0, p0, p1)
 var t2 = _safe_knot(t1, p1, p2)
 var t3 = _safe_knot(t2, p2, p3)
 var t = lerpf(t1, t2, clampf(u, 0.0, 1.0))
 var d10 = maxf(0.0001, t1 - t0)
 var d21 = maxf(0.0001, t2 - t1)
 var d32 = maxf(0.0001, t3 - t2)
 var d20 = maxf(0.0001, t2 - t0)
 var d31 = maxf(0.0001, t3 - t1)
 var a1 = p0 * ((t1 - t) / d10) + p1 * ((t - t0) / d10)
 var a2 = p1 * ((t2 - t) / d21) + p2 * ((t - t1) / d21)
 var a3 = p2 * ((t3 - t) / d32) + p3 * ((t - t2) / d32)
 var b1 = a1 * ((t2 - t) / d20) + a2 * ((t - t0) / d20)
 var b2 = a2 * ((t3 - t) / d31) + a3 * ((t - t1) / d31)
 return b1 * ((t2 - t) / d21) + b2 * ((t - t1) / d21)

static func cubic_bezier(p0: Vector3, c1: Vector3, c2: Vector3, p3: Vector3, u: float) -> Vector3:
 var s = clampf(u, 0.0, 1.0)
 var inv = 1.0 - s
 var inv2 = inv * inv
 var s2 = s * s
 return p0 * (inv2 * inv) + c1 * (3.0 * inv2 * s) + c2 * (3.0 * inv * s2) + p3 * (s2 * s)

static func _auto_tangent(points: Array, idx: int) -> Vector3:
 var n = points.size()
 if n < 2:
  return Vector3.ZERO
 if idx <= 0:
  return points[1] - points[0]
 if idx >= n - 1:
  return points[n - 1] - points[n - 2]
 return (points[idx + 1] - points[idx - 1]) * 0.5

static func eval_vec3(points: Array, mode: String, seg: int, u: float, handles_out: Array = [], handles_in: Array = []) -> Vector3:
 var n = points.size()
 if n == 0:
  return Vector3.ZERO
 if n == 1:
  return points[0]
 var i = clampi(seg, 0, n - 2)
 var p1: Vector3 = points[i]
 var p2: Vector3 = points[i + 1]
 var s = clampf(u, 0.0, 1.0)
 if mode == "linear":
  return p1.lerp(p2, s)
 if mode == "bezier":
  var c1: Vector3
  if i < handles_out.size() and handles_out[i] is Vector3:
   c1 = handles_out[i]
  else:
   c1 = p1 + _auto_tangent(points, i) / 3.0
  var c2: Vector3
  if i + 1 < handles_in.size() and handles_in[i + 1] is Vector3:
   c2 = handles_in[i + 1]
  else:
   c2 = p2 - _auto_tangent(points, i + 1) / 3.0
  return cubic_bezier(p1, c1, c2, p2, s)
 var p0: Vector3 = (p1 * 2.0 - p2) if i == 0 else points[i - 1]
 var p3: Vector3 = (p2 * 2.0 - p1) if i + 1 >= n - 1 else points[i + 2]
 return centripetal_catmull_rom(p0, p1, p2, p3, s)

static func _scalar_tangent(values: Array, idx: int) -> float:
 var n = values.size()
 if n < 2:
  return 0.0
 if idx <= 0:
  return float(values[1]) - float(values[0])
 if idx >= n - 1:
  return float(values[n - 1]) - float(values[n - 2])
 return (float(values[idx + 1]) - float(values[idx - 1])) * 0.5

static func eval_scalar(values: Array, mode: String, seg: int, u: float) -> float:
 var n = values.size()
 if n == 0:
  return 0.0
 if n == 1:
  return float(values[0])
 var i = clampi(seg, 0, n - 2)
 var v1 = float(values[i])
 var v2 = float(values[i + 1])
 var s = clampf(u, 0.0, 1.0)
 if mode == "linear":
  return lerpf(v1, v2, s)
 var m1 = _scalar_tangent(values, i)
 var m2 = _scalar_tangent(values, i + 1)
 var s2 = s * s
 var s3 = s2 * s
 var h00 = 2.0 * s3 - 3.0 * s2 + 1.0
 var h10 = s3 - 2.0 * s2 + s
 var h01 = -2.0 * s3 + 3.0 * s2
 var h11 = s3 - s2
 var val = h00 * v1 + h10 * m1 + h01 * v2 + h11 * m2
 return clampf(val, minf(v1, v2) - 4.0, maxf(v1, v2) + 4.0)

static func sample(keyframes: Array, mode: String, t: float) -> Dictionary:
 var n = keyframes.size()
 if n == 0:
  return {"eye": Vector3.ZERO, "focus": Vector3.ZERO, "fov": 45.0, "speed": 1.0, "segment": 0}
 if n == 1:
  var k0 = keyframes[0]
  return {
   "eye": k0.get("eye", Vector3.ZERO),
   "focus": k0.get("focus", Vector3.ZERO),
   "fov": clampf(float(k0.get("fov", 45.0)), 20.0, 85.0),
   "speed": clampf(float(k0.get("speed", 1.0)), 0.25, 1.0),
   "segment": 0
  }
 var clamped = clampf(t, 0.0, 1.0)
 var times := []
 var eyes := []
 var focuses := []
 var fovs := []
 var speeds := []
 var handles_out := []
 var handles_in := []
 for idx in n:
  var kf = keyframes[idx]
  times.append(float(kf.get("t", float(idx) / float(n - 1))))
  eyes.append(kf.get("eye", Vector3.ZERO))
  focuses.append(kf.get("focus", Vector3.ZERO))
  fovs.append(float(kf.get("fov", 45.0)))
  speeds.append(float(kf.get("speed", 1.0)))
  handles_out.append(kf.get("handle_out", null))
  handles_in.append(kf.get("handle_in", null))
 var seg = 0
 for idx in n - 1:
  if clamped <= times[idx + 1] or idx == n - 2:
   seg = idx
   break
 var t0 = float(times[seg])
 var t1 = float(times[seg + 1])
 var u = clampf((clamped - t0) / maxf(0.0001, t1 - t0), 0.0, 1.0)
 var eff_mode = mode if mode in MODES else "catmull_rom"
 var eye = eval_vec3(eyes, eff_mode, seg, u, handles_out, handles_in)
 var focus = eval_vec3(focuses, eff_mode, seg, u)
 var fov = clampf(eval_scalar(fovs, eff_mode, seg, u), 20.0, 85.0)
 var spd = clampf(lerpf(float(speeds[seg]), float(speeds[seg + 1]), smoothstep(0.0, 1.0, u)), 0.25, 1.0)
 return {"eye": eye, "focus": focus, "fov": fov, "speed": spd, "segment": seg}
