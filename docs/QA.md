# Defilade Trailer Creator · QA · 0.2.0

Version `0.2.0` passed **119 graphical checks** and **114 headless checks** in Godot `4.4.1` (Windows PowerShell `5.1`, simulated API and units) with zero failures and zero stderr errors. Earlier `0.1.0` passed 65 graphical and 60 headless checks in Godot `4.7.1` (Defilade build). Detailed logs and micro-benchmarks are recorded in [QA_RESULTS.md](QA_RESULTS.md) and [PERFORMANCE_BASELINE.md](PERFORMANCE_BASELINE.md).

The `0.2.0` suite covers camera state, unit filtering, online/split-process restrictions, shot editing, live EN/ES/Auto language switching, framing preservation on unit cycle, framerate-independent smooth turn tracking (30 vs 60 FPS), final-frame yaw preservation, hillside/ridge sightline clearance (`sightline_lift` and `best_slope_yaw`), extended JSON plans (`pull`, `fov_end`, `orbit_dir`, `easing`), lost-subject recovery (`Recover`, `Hold`, `Stop`, mid-shot and pre-cut), 12-shot maximum sequences, 15 enter/leave leak cycles, 1-shot PowerShell 5.1 serialization, Unicode file paths with spaces, stale `request.json` cleanup, and a 300-tick `_process` benchmark. All layouts are checked in both EN and ES across `1280 × 720`, `1920 × 1080`, `2560 × 1080`, and `3840 × 2160`.

Run the commands below from the project root using **Windows PowerShell 5.1+** or **PowerShell 7.4+**. Pass `-NoCopyDocs` when using an existing preview image as background so the repository screenshots in `docs/` are preserved.

**Live match validation is pending.** In an earlier test, DefiladeSE `1.3.2` loaded the `0.1.0` prototype alongside Spanish Army `1.2.13` in a separate copy of Defilade `0.1.283`. The game ran out of memory while building the map in `mud_walls.gd`, before the editor opened. Another instance was running. The [log excerpt](smoke-test.txt) predates the stills feature and language selector. Check hotkeys, HUD isolation, input handling, unit tracking, 3D stills, and restoration during a local skirmish with a single instance of the game.

## Commands

```powershell
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe' -Background 'C:\Media\frame.jpg' -NoCopyDocs
```
