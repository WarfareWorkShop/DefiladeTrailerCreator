# Defilade Trailer Creator — Test Plan

## A. Automated tests (runnable without Defilade)

1. **Headless suite**:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
   ```
   Covers: online/split-process restrictions, camera controls, unit filtering, sequence editing and reordering, live EN/ES/Auto language switching, mailbox cleanup, `Director.ps1` CLI (including 1-shot plans, Unicode paths with spaces, 3-keyframe `catmull_rom` path plans, `0.5.0` battle-event plans, invalid non-array/13-shot rejection, stale `request.json` cleanup, and missing session handling), `Wide` framing preservation on cycle, smooth turn tracking (30 vs 60 FPS), final-frame yaw preservation, `sightline_lift` + `best_slope_yaw`, `pull` + `fov_end` + `orbit_dir` + `easing`, lost-unit recovery (`Recover`/`Hold`/`Stop`, mid-shot and pre-cut), 12-shot maximum sequence, unit filter edge cases, `display_name`, orthogonal camera reset, audio plan validation, cue sheets (`ffconcat`/`CSV`/`SRT`), manual JSON save/load, opt-in building/prop occlusion raycast, `0.4.0` keyframes & splines, `0.5.0` battle-event director (`firing`, `destruction`, `arrival`, `flyover`, hysteresis, preemption, cooldowns, TTL expiry, triggered-shot binding, non-destructive reactive overlays, atomic rejection, UI/JSON round-trip), 15 leak-free enter/leave cycles, and 300-tick `PERF` / `PERF_SPLINE` / `PERF_EVENTS` benchmarks.
2. **Graphical suite** (pass `-Background .\docs\manual.jpg -NoCopyDocs` to avoid overwriting repository screenshots):
   Adds panel captures, real 3D `preview.jpg`, background frame capture (`● Rec`), and layout checks across `1280×720`, `1920×1080`, `2560×1080`, and `3840×2160` in both EN and ES. Pass `-Ffmpeg <path>` to also run the real FFmpeg/`ffprobe` MP4 export E2E test.

## B. Pending live match validation (Defilade + DefiladeSE)

1. Launch a **single instance** of Defilade (avoid the historical OOM in `mud_walls.gd`) in a single-process local skirmish.
2. Confirm `Defilade Trailer Creator v0.5.0` loads cleanly in the DefiladeSE log (both vanilla and with Spanish Army optional).
3. Press `Ctrl + F8`: verify automatic pause, clean panel display, HUD hiding in clean view (`H`), and input blocking against the game.
4. Test `WASD`/`Q`/`E`/`Shift`, right drag, wheel zoom, friendly unit click selection, and cycling while preserving `Wide` framing.
5. Test a sequence combining `hold`, `push`, `orbit` (`orbit_dir: -1`), `pull`, and `fov_end` over sloped terrain and confirm zero terrain clipping.
6. Test real unit loss under F9 `Recover`, `Hold`, and `Stop` modes.
7. Enable F9 **Avoid buildings** (`On`) and orbit near buildings/walls to verify smooth pull-in/out and zero subject self-clipping.
8. Save a manual sequence from the sequence strip (`Save`), clear shots, browse with `‹`/`›`, and reload it (`Load`) including custom shots and unit reassignment.
9. Build a 3-keyframe `Path` shot on both a free camera and a moving vehicle (`Catmull` and `Bézier`), play back, verify smooth FOV/speed transitions and terrain clearance, then save and reload the JSON sequence.
10. Toggle **Events** on (or assign `Trigger: Flyover` / `Trigger: Firing` on an upcoming shot), play a skirmish with active firing/helicopters/losses, and confirm smooth non-thrashing cuts with `min_hold` hysteresis and clean return to sequence.
11. Arm `● Rec` / `● Grabar`, play a short sequence, confirm `frames.ffconcat`, `take.json`, `markers.csv`, and `markers.srt` are written (including `event` markers), and export an MP4 with `Export.ps1` + local FFmpeg.
12. Enable **Allow test stills**, run `.\Director.ps1 preview 1`, and inspect `preview.jpg`.
13. Exit with `Ctrl + F8` or `Esc`: confirm exact restoration of original camera, HUD, mouse mode, `Engine.time_scale`, and pause state.
14. Start a second skirmish without restarting the game and verify `retained` clears on `match_ended`.
