# Changelog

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
