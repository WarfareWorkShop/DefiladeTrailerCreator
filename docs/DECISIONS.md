# Defilade Trailer Creator — Decisions Log

## ADR-001 — Keep `main` clean and isolate development on feature branches
- **Date**: 2026-12-31
- **Context**: Repository started from clean `0.1.0` baseline (`6f04176`).
- **Decision**: Develop milestones on local feature branches and keep local recovery snapshots under gitignored `local/`.
- **Consequences**: Reversible changes and traceable releases.

## ADR-002 — Isolated Godot `4.4.1` runner for automated QA
- **Date**: 2026-12-31
- **Context**: Automated validation uses an isolated local Godot `4.4.1` binary with zero global installations.
- **Decision**: Store local QA binaries under gitignored `local/tools/`.
- **Consequences**: Reproducible headless and graphical QA; live Defilade `4.7.1` / `0.1.283` testing remains explicitly tracked as pending.

## ADR-003 — Native Windows PowerShell `5.1` compatibility in `qa/Test.ps1` and `Director.ps1`
- **Date**: 2026-12-31
- **Context**: Support Windows PowerShell `5.1` natively without requiring PowerShell `7.4+`. `Start-Process -Environment` failed and `$run.ExitCode` returned `$null`.
- **Decision**: Temporarily isolate `APPDATA`/`LOCALAPPDATA` in `try/finally`, cache `$null = $run.Handle`, enforce `[object[]]$shotsArray = @($data.shots)` while preserving `-isnot [array]` rejection, and add `[switch]$NoCopyDocs`.
- **Consequences**: Scripts run cleanly on both Windows PowerShell `5.1` and PowerShell `7.4+`.

## ADR-004 — Exponential smoothing and discrete ridge avoidance in `rig.gd`
- **Date**: 2026-12-31
- **Context**: Milestone `0.2` requires smooth turn tracking and slope-aware framing without extra dependencies or rewriting the rig.
- **Decision**: Apply framerate-independent exponential smoothing (`1 - exp(-k * dt)`), sample `sightline_lift` (`t = 0.25, 0.5, 0.75, 1.0`), and evaluate `best_slope_yaw` only when `base_lift > 0.35`.
- **Consequences**: Low frame cost (`< 40 µs/tick` simulated) and identical framing on flat ground.

## ADR-005 — Configurable lost-subject recovery (`Recover` / `Hold` / `Stop`)
- **Date**: 2026-12-31
- **Context**: Losing a unit mid-take aborted the sequence.
- **Decision**: Add F9 setting `recover_lost` (default `Recover`) to swap smoothly (`0.85 s` glide) to the nearest ally of the same class, fall back to holding the last position when none remain, or abort strictly in `Stop` mode.
- **Consequences**: Backward compatible and resilient for live captures.

## ADR-006 — Expose `pull` in UI and keep `0.2.0` JSON fields optional
- **Date**: 2026-12-31
- **Context**: Added `pull`, `fov_end`, `orbit_dir`, and `easing`.
- **Decision**: Add the `Pull out` / `Alejar` button (verified to keep the `368 × 729 px` card size across all 4 resolutions in EN and ES) and keep all new JSON fields optional with `0.1.0` defaults.
- **Consequences**: 100% compatibility with `0.1.0` JSON plans.

## ADR-007 — English-only repository documentation with bilingual EN/ES mod UI
- **Date**: 2027-01-01
- **Context**: Keep GitHub repository documentation consistent and accessible to international contributors while keeping the in-game plugin accessible in English and Spanish.
- **Decision**: Write all repository `.md` and `.txt` docs and release notes in English only; preserve full EN/ES localization in `locales.json`, mod UI, and CLI messages.
- **Consequences**: Clear separation between developer docs (English) and player UX (EN/ES).

## ADR-008 — Asynchronous frame capture, NLE cue sheets, and local FFmpeg export (`0.3.0`)
- **Date**: 2027-01-01
- **Context**: Recording trailer footage without stalling live playback or bundling large video binaries inside the mod.
- **Decision**: Capture frames in `recorder.gd` using a bounded background queue (`MAX_QUEUE = 8`, `Thread` + `Mutex` + `Semaphore`), emit NLE-friendly cue sheets (`frames.ffconcat`, `take.json`, `markers.csv`, `markers.srt`), keep `audio` optional in plans, and offload MP4 encoding to an external local FFmpeg via `Export.ps1` with `ffprobe` validation.
- **Consequences**: Zero hard external dependencies, variable-pacing fidelity, and verified `h264` + `aac` output when FFmpeg is installed.

## ADR-009 — Inline sequence-strip JSON save/load under `CanvasLayer` `MASK` (`0.3.0`)
- **Date**: 2027-01-01
- **Context**: `panel.gd` isolates UI on `canvas_cull_mask = 1 << 19` (`MASK`); native popups (`FileDialog`/`PopupMenu`) spawn separate windows outside that mask.
- **Decision**: Implement inline `‹ [name] › Save Load` controls inside the sequence strip before `mark(self)`, storing sanitized JSON files under `user://defilade_trailer_creator/sequences/` with custom poses, optional audio plans, unit reassignment/fallback, and `LineEdit` focus guards.
- **Consequences**: Reliable visual isolation across all resolutions and clean reuse of sequences without requiring `Director.ps1`.

## ADR-010 — Safe opt-in building/prop occlusion raycast (`0.3.0`)
- **Date**: 2027-01-01
- **Context**: Terrain height checks prevent ground clipping, but map-specific building colliders vary and raycasting should not alter default camera behavior before live map validation.
- **Decision**: Gate structure raycasting behind F9 `avoid_occlusion` (default `Off`), cache subject RIDs, filter only `StaticBody3D`/`AnimatableBody3D`/`CSGShape3D`, pass through non-structure bodies (2 iterations), and smooth pull-in/ease-out.
- **Consequences**: Zero overhead or risk when `Off`, and smooth structure avoidance when opted in.

## ADR-011 — Pure `spline.gd` evaluator with centripetal Catmull-Rom, cubic Bézier, and anchor-relative paths (`0.4.0`)
- **Date**: 2027-01-01
- **Context**: Milestone `0.4` needs continuous multi-keyframe camera paths for both free-camera flyovers and moving tracked units while keeping `left` panel geometry unchanged and `0.1.0`–`0.3.0` plans intact.
- **Decision**: Isolate math in stateless `spline.gd` (Barry-Goldman centripetal Catmull-Rom, cubic Bézier with auto or explicit handles, linear, Hermite `fov`, smooth `speed`), place the compact Path/Keyframe editor inside `strip`, store unit-shot keyframes relative to `rig._anchor`, snap UI-captured rates with `_snap_rate()`, and throttle `recorder.gd` speed markers (`> 0.05`).
- **Consequences**: Safe curves without NaN/cusps on uneven/coincident points, `368 × 729 px` left card preserved, `< 110 µs/tick` simulated cost, and 100% JSON round-trip validity.

## ADR-012 — Lightweight state-diff battle-event director with hysteresis (`0.5.0`)
- **Date**: 2027-01-02
- **Context**: Milestone `0.5` coordinates trailer cuts with live battle events (`firing`, `destruction`, `arrival`, `flyover`) without coupling to fragile internal combat signals or causing frantic camera thrashing.
- **Decision**: Implement `events.gd` as a throttled (`0.1 s`) state-diff observer with priority queue (`destruction: 100`, `firing: 80`, `flyover: 70`, `arrival: 60`), per-type/per-unit cooldowns, `1.8 s` TTL, minimum hold hysteresis (`min_hold`), and priority preemption (`+20` margin after `0.75 s`). Support both shot-level `trigger` cuts and non-destructive reactive overlay cuts (default `Off` in F9).
- **Consequences**: Works defensively across DefiladeSE versions and faction mods, preserves user shot timelines, and adds `< 40 µs/tick` simulated overhead.
