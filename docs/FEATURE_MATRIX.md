# Defilade Trailer Creator — Feature Matrix

Status based on code audit, Godot `4.4.1` execution (simulated API and units), and real FFmpeg/`ffprobe` E2E export.

| ID | Feature | Status | Files | Evidence / Notes |
| --- | --- | --- | --- | --- |
| F-01 | `Ctrl+F8` toggle and online/split-process block | `WORKING_UNVERIFIED` | `main.gd`, `mod.json` | Verified in Godot `4.4.1` simulator; pending live Defilade test. |
| F-02 | Full state restoration on exit (`leave()`) | `WORKING_UNVERIFIED` | `main.gd` | Null guards + active capture shutdown; 15 cycles leak-free. |
| F-03 | Free camera (`WASD/Q/E/Shift`, right drag, wheel zoom) | `WORKING_UNVERIFIED` | `main.gd`, `rig.gd` | No regressions; pending live Defilade input test. |
| F-04 | Friendly unit selection (click & type cycling) | `WORKING_UNVERIFIED` | `rig.gd`, `main.gd` | Preserves `Wide` framing while cycling units. |
| F-05 | `Wide`/`Action`/`Close` presets & `Hold`/`Push`/`Orbit`/`Pull` motions | `WORKING_VERIFIED` (sim) | `rig.gd`, `director.gd`, `panel.gd` | Verified in EN/ES across 4 resolutions. |
| F-06 | Framerate-independent smooth turn tracking | `WORKING_VERIFIED` (sim) | `rig.gd`, `director.gd` | 30 vs 60 FPS diff `< 0.08 rad`; final-frame yaw preserved. |
| F-07 | Slope-aware framing and ridge sightline clearance | `WORKING_VERIFIED` (sim) | `rig.gd` | `sightline_lift` + `best_slope_yaw` verified on synthetic ridges. |
| F-08 | Lost-subject recovery (`Recover`/`Hold`/`Stop`) | `WORKING_VERIFIED` (sim) | `rig.gd`, `director.gd`, `main.gd` | Mid-shot glide, pre-cut battlefield origin, hold fallback, strict `Stop`. |
| F-09 | 1–12 shot sequence edit, reorder, update, delete | `WORKING_VERIFIED` (sim) | `director.gd`, `panel.gd` | Verified including 12-shot maximum sequence playback. |
| F-10 | Extended JSON plans (`fov_end`, `orbit_dir`, `easing`) & `0.1.0`/`0.2.0` compat | `WORKING_VERIFIED` (sim) | `director.gd`, `Director.ps1` | Atomic validation and backward compatibility verified. |
| F-11 | Local AI mailbox and `Director.ps1` (`record`, `export`, PS `5.1+`) | `WORKING_VERIFIED` (sim) | `bridge.gd`, `Director.ps1` | E2E tested incl. 1-shot plan, Unicode paths, stale request cleanup. |
| F-12 | Opt-in `preview.jpg` test stills | `WORKING_VERIFIED` (sim) | `bridge.gd` | Tested in graphical Godot `4.4.1` (pending live 3D scene). |
| F-13 | Bilingual EN/ES mod UI (`Auto`/`EN`/`ES`) with key parity | `WORKING_VERIFIED` (sim) | `locales.json`, `panel.gd`, `main.gd` | Verified across `1280×720`, `1920×1080`, `2560×1080`, `3840×2160`. |
| F-14 | Building / 3D prop occlusion detection (opt-in F9) | `WORKING_VERIFIED` (sim) | `rig.gd`, `main.gd` | Opt-in `avoid_occlusion` (`Off`/`On`) raycasts `StaticBody3D`/`AnimatableBody3D`/`CSGShape3D`, ignores subject and non-structure units, and eases pull-in/out; pending live map collider check. |
| F-15 | In-UI manual project save/load | `WORKING_VERIFIED` (sim) | `director.gd`, `panel.gd`, `main.gd` | Inline `‹ [name] › Save Load` strip row saves/loads `user://defilade_trailer_creator/sequences/*.json` with custom pose, audio plan, Unicode names, and unit reassignment/fallback. |
| F-16 | Async frame capture and NLE cue sheets (`ffconcat`, `CSV`, `SRT`, `take.json`) | `WORKING_VERIFIED` (sim) | `recorder.gd`, `main.gd`, `panel.gd`, `bridge.gd` | Verified in graphical Godot `4.4.1` with `● Rec` and `write_errors=0`. |
| F-16b | Optional audio plan and FFmpeg/`ffprobe` MP4 export | `WORKING_VERIFIED` (E2E) | `director.gd`, `Export.ps1`, `Director.ps1` | `EXPORT_QA=PASS`: `h264` + `aac`, music + delayed cue, Unicode output. |
| F-17 | Camera keyframes & splines (Catmull-Rom / Bézier / Linear) | `WORKING_VERIFIED` (sim) | `spline.gd`, `rig.gd`, `director.gd`, `panel.gd`, `main.gd` | `2–8` keyframes per shot with per-keyframe `fov`/`speed`, optional `t` & Bézier handles, anchor-relative tracking with mid-shot recovery, terrain clearance, sequence-strip row, and JSON/CLI round-trip. |
| F-18 | Automated battle-event shot selection & reactive overlays | `WORKING_VERIFIED` (sim) | `events.gd`, `director.gd`, `recorder.gd`, `panel.gd`, `main.gd`, `bridge.gd`, `Director.ps1` | Detects `firing`, `destruction`, `arrival`, and `flyover` deltas with priority queue, cooldowns, TTL, and hysteresis; supports per-shot `trigger`, non-destructive reaction overlays, F9 settings, marker logging, and JSON/CLI round-trip. |
