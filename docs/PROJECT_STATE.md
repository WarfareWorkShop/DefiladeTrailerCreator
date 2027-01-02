# Defilade Trailer Creator — Project State

- **Current version**: `0.5.0` (`main` / `v0.5.0`).
- **Repository**: `https://github.com/WarfareWorkShop/DefiladeTrailerCreator`
- **Author**: Warfare WorkShop (special thanks to P3LAY for DefiladeSE).
- **License**: MIT.
- **Mod UI languages**: English (`en`) and Spanish (`es`) with verified key parity and `Auto` / `EN` / `ES` selection.
- **Repository documentation language**: English only.
- **Scope**: General-purpose cinematic direction and capture toolkit for single-process local **Defilade** skirmishes (requires DefiladeSE; **Spanish Army is optional**).

## Verified status

- **Implemented and verified in Godot `4.4.1` + real FFmpeg/`ffprobe`**:
  - `0.2.0` camera suite: smooth turn tracking, slope/ridge framing (`sightline_lift`, `best_slope_yaw`), lost-subject recovery (`Recover`/`Hold`/`Stop`), `Wide` preservation on cycle, `pull`, `fov_end`, `orbit_dir`, `easing`, Windows PowerShell 5.1+ compatibility, and privacy/integrity CI.
  - `0.3.0` capture & export pipeline: asynchronous frame capture (`recorder.gd`), NLE cue sheets (`frames.ffconcat`, `take.json`, `markers.csv`, `markers.srt`), optional backward-compatible `audio` plan (`director.gd`), `● Rec` / `● Grabar` UI toggle, `record` and `export` commands (`Director.ps1` + `Export.ps1`), and verified MP4 output (`h264` + `aac`, mixed music + delayed cue, Unicode filename).
  - `0.3.x` P1 additions: manual JSON save/load directly from the sequence strip (`user://defilade_trailer_creator/sequences/*.json`) and opt-in F9 building/prop occlusion raycast (`avoid_occlusion`).
  - `0.4.0` keyframes & splines: `spline.gd` (centripetal Catmull-Rom, cubic Bézier with auto/explicit handles, linear), `motion: "path"` with `2–8` keyframes per shot (per-keyframe `fov`/`speed`, optional non-uniform `t`), anchor-relative tracked-unit paths with recovery, inline sequence-strip editor row, speed-marker throttling in `recorder.gd`, and `Director.ps1` / manual JSON round-trip.
  - `0.5.0` battle-event director: `events.gd` (`firing`, `destruction`, `arrival`, `flyover` detection, priority queue, cooldowns, TTL expiry, hysteresis preemption), per-shot `trigger` with auto-binding, non-destructive reactive overlays, inline Events row, F9 settings (`event_director`, `event_hold`), event marker logging in `recorder.gd`, and `Director.ps1` / manual JSON round-trip.
  - QA suite: **216 headless checks** (`PERF_EVENTS tick_us=34.4`), **227 graphical checks** (`PERF_EVENTS tick_us=33.1`), `failures=0`, 0 stderr errors (plus prior `0.3.0` **`EXPORT_QA=PASS`** with real FFmpeg/`ffprobe`).
- **Pending live validation**:
  - Live skirmish testing in **Defilade `0.1.283` + DefiladeSE `1.3.2`**.

## Next objective

1. Validate `0.5.0` (plus `0.3.0` capture/occlusion and `0.4.0` splines) in a live local skirmish (Defilade + DefiladeSE, with and without Spanish Army) using [TEST_PLAN.md](TEST_PLAN.md).
2. Merge/release `v0.5.0` when approved.
