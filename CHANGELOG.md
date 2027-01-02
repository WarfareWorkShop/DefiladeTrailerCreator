# Changelog

## 0.5.0 — 2027-01-02 (`v0.5.0`)

### Added
- **Battle-event detector (`events.gd`)**: throttled (`0.1 s`) state-diff observer detecting `firing` (firing flags or ammo delta), `destruction` (friendly or nearby enemy loss/removal), `arrival` (newly spawned friendly unit or moving 2+ vehicle convoy), and `flyover` (fast friendly helicopter near focus). Includes priority queue (`destruction: 100`, `firing: 80`, `flyover: 70`, `arrival: 60`), per-type/per-unit cooldowns, `1.8 s` TTL expiry, `min_hold` hysteresis, and priority preemption (`+20` margin after `0.75 s`).
- **Director event coordination & reactive overlays (`director.gd`, `recorder.gd`)**: added per-shot `trigger` (`any`, `firing`, `destruction`, `arrival`, `flyover`) with automatic subject binding, optional top-level `events` plan block (`enabled`, `min_hold`, `cooldown`, `types`), non-destructive reaction overlay cuts that return cleanly to the timeline, and `"event"` marker logging in `markers.csv`/`markers.srt`.
- **UI, F9 settings & AI bridge (`panel.gd`, `main.gd`, `bridge.gd`, `Director.ps1`, `locales.json`)**: bumped version to `0.5.0`, added inline Events row (`Events · On/Off`, toggle, `Trigger` cycler) with EN/ES key parity, F9 settings `event_director` (`Off`/`On`) and `event_hold` (`2s`/`3s`/`4s`), `events` forwarding in `Director.ps1`, and `events_enabled`/`has_events`/`event_cuts` metadata in `response.json`.
- **Expanded QA suite (`qa/inspect.gd`, `qa/Test.ps1`)**: `216` headless checks and `227` graphical checks covering event detection, hysteresis, preemption, TTL expiry, triggered-shot auto-binding, non-destructive reactive overlays, atomic validation rejection, UI & JSON save/load round-trip, 300-tick `PERF_EVENTS` benchmark, and `Director.ps1` E2E event-plan loading.

### Fixed
- Instantiated `modules.events.new()` (rather than passing the script reference) inside `main.gd` `enter()`.

### Validation notes
- Verified in Godot `4.4.1` (simulated API and units): `216/216` headless (`PERF tick_us=42.2`, `PERF_SPLINE tick_us=43.8`, `PERF_EVENTS tick_us=34.4`) and `227/227` graphical (`PERF tick_us=41.5`, `PERF_SPLINE tick_us=40.7`, `PERF_EVENTS tick_us=33.1`), `0` stderr errors.
- **Pending**: live skirmish validation in **Defilade + DefiladeSE**.

## 0.4.0 — 2027-01-02 (`v0.4.0`)

### Added
- **Pure spline evaluator (`spline.gd`)**: centripetal Catmull-Rom (Barry-Goldman with safe knot clamping for uneven and coincident points), cubic Bézier (automatic centered/one-sided tangents or explicit `handle_in`/`handle_out`), linear interpolation, clamped cubic Hermite scalar curves for per-keyframe `fov`, and smooth per-keyframe `speed` ramps.
- **Keyframed `path` shots (`director.gd`, `rig.gd`)**: added `motion: "path"`, `spline` (`catmull_rom`, `bezier`, `linear`), and `2–8` `keyframes` per shot (`eye` required; optional `focus`, `fov` `20–85`, `speed` `0.25/0.5/1`, strictly increasing `t`, `handle_in`, `handle_out`). Supports world-space free camera paths and anchor-relative tracked-unit paths with terrain clearance, opt-in building occlusion, and smooth mid-shot lost-unit recovery.
- **Sequence-strip Path/Keyframe editor (`panel.gd`, `main.gd`, `locales.json`)**: inline row (`Path · N / 8`, curve cycler `Catmull`/`Bézier`/`Linear`, `+ Keyframe`/`+ Clave`, `− Key`/`− Clave`, `×`) with full EN/ES localization parity.
- **Recorder & JSON round-trip (`recorder.gd`, `director.gd`)**: throttled speed marker logging during continuous spline ramps (`> 0.05` delta), wired `spline` and `keyframes` into `load_plan()`, `plan_info()`, `export_sequence()` (`version: 0.4.0`), and `import_sequence()` with atomic validation.
- **Expanded QA suite (`qa/inspect.gd`, `qa/Test.ps1`)**: `186` headless checks and `197` graphical checks covering spline math, uneven/coincident safety, explicit Bézier handles, non-uniform `t`, terrain clearance, tracked vehicle recovery, atomic validation rejection, UI save/load round-trip, 300-tick `PERF_SPLINE` benchmark, and `Director.ps1` E2E path-plan loading.

### Fixed
- Snapped captured keyframe and shot speeds to the nearest valid rate in `RATES` inside `director.add_keyframe()` and `director.snapshot()` so shots/keyframes added after spline speed ramps always pass JSON save/load round-trip validation.

### Validation notes
- Verified in Godot `4.4.1` (simulated API and units): `186/186` headless (`PERF tick_us=42.7`, `PERF_SPLINE tick_us=107.4`) and `197/197` graphical (`PERF tick_us=32.0`, `PERF_SPLINE tick_us=69.4`), `0` stderr errors.
- **Pending**: live skirmish validation in **Defilade + DefiladeSE**.

## 0.3.0 — 2027-01-01 (`v0.3.0`)

### Added
- **Asynchronous frame capture (`recorder.gd`)**: bounded queue (`MAX_QUEUE = 8`) with background worker thread (`Thread` + `Mutex` + `Semaphore`), F9 settings (`capture_fps`: `24/30/60`, `capture_height`: `Source/1080p/720p`, `capture_format`: `JPG/PNG`), and even-dimension scaling.
- **NLE cue sheets and audio sync**: each recorded take writes `frames.ffconcat` (repeating the final frame per FFmpeg concat specification), `take.json`, `markers.csv` (RFC 4180), and `markers.srt`.
- **Optional backward-compatible audio plan (`director.gd`)**: atomic validation of top-level `audio` (`music`, `music_volume`, `music_offset`, `fade_in`, `fade_out`, and up to 32 timed `cues`).
- **Local FFmpeg MP4 export (`Export.ps1`)**: auto-detects `libx264`, `h264_nvenc` (with automatic software fallback), `libopenh264`, and `mpeg4`; supports `source`/`720p`/`1080p`/`1440p`/`4k`, mixes music and delayed cues (`adelay`/`afade`/`amix`), refuses overwrites unless `-Force` is passed, handles Unicode paths with spaces, and verifies outputs via `ffprobe`.
- **Manual JSON save/load from panel (`director.gd`, `panel.gd`, `main.gd`)**: inline sequence-strip row (`‹`, name field, `›`, `Save`/`Guardar`, `Load`/`Cargar`) saving and loading sequences under `user://defilade_trailer_creator/sequences/*.json`, preserving custom poses (`frame: "custom"`) and optional `audio` plans, supporting Unicode filenames, sanitizing paths, reassigning missing units (or falling back to free shots), and guarding keyboard focus against camera drift.
- **Opt-in building/prop occlusion raycast (`rig.gd`, `main.gd`)**: F9 setting **Avoid buildings / Evitar edificios** (`Off`/`On`, default `Off`) raycasts static/animatable/CSG colliders between focus and lens, caches and ignores the subject's own colliders, passes through non-structure bodies (such as passing units), pulls in quickly, and eases back out smoothly.
- **UI & AI bridge integration**: `● Rec` / `● Grabar` toggle in the sequence strip (bilingual EN/ES mod UI), `record` and `export` commands in `Director.ps1` / `bridge.gd`, and `response.json` metadata (`recording`, `has_audio`, `last_take`).
- **Expanded QA suite**: `154` headless checks and `165` graphical checks in Godot `4.4.1`, plus prior real FFmpeg/`ffprobe` E2E MP4 export verification (`h264` + `aac`, mixed music + delayed cue, Unicode output filename).

### Fixed
- Replaced unsupported GDScript format specifier `%.2gx` with `String.num(..., 2)` in `recorder.gd`.
- Reset `playing = false` and `recoveries = 0` inside `director.load_plan()`.
- Added `'720p'` to `-Resolution` `ValidateSet` in `Export.ps1`.
- Removed duplicate Spanish `0.3.0` changelog section to match the English-only repository documentation policy (ADR-007).

### Validation notes
- Verified in Godot `4.4.1` (simulated API and units): `154/154` headless (`PERF tick_us=21.0`) and `165/165` graphical (`PERF tick_us=24.3`), `0` stderr errors. Prior `0.3.0` capture/export E2E with real FFmpeg/`ffprobe` passed (`EXPORT_QA=PASS`).
- **Pending**: live skirmish validation in **Defilade + DefiladeSE**.

## 0.2.0 — 2026-12-31 (`v0.2.0`)

### Added
- Smooth framerate-independent turn tracking (`rig.gd`), slope/ridge sightline framing (`sightline_lift`, `best_slope_yaw`), configurable lost-subject recovery (`Recover`/`Hold`/`Stop` in F9), `pull` motion, optional `fov_end`/`orbit_dir`/`easing` JSON fields, Windows PowerShell 5.1+ compatibility, lifecycle/mailbox hardening, privacy/integrity CI, and English continuity docs.

## 0.1.0 — 2026-12-30 (`6f04176`)

- Initial alpha release: manual editor and AI agent mode with local mailbox, bilingual EN/ES mod UI (`Auto`/`EN`/`ES`), up to 12 shots, `0.25×`/`0.5×`/`1×` simulation speeds, opt-in test stills, and initial QA suite (60 headless / 65 graphical checks in Godot `4.7.1`).
