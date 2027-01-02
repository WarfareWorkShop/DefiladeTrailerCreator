# Defilade Trailer Creator — Technical Audit

## QA environment summary

- **Automated runner**: Godot `4.4.1-stable` (isolated under `local/tools/`, gitignored) with simulated API and units.
- **Shell compatibility**: Windows PowerShell `5.1+` and PowerShell `7.4+`.
- **Optional tooling**: FFmpeg/`ffprobe` verified end-to-end in `0.3.0` (`Export.ps1`); remains an optional external CLI.
- **Defilade + DefiladeSE**: live skirmish validation pending.

## Technical findings (`0.1.0`) and resolutions (`0.2.0`)

1. **`qa/Test.ps1` PowerShell 5.1 incompatibility (`P0`, resolved)**:
   - `Start-Process -Environment` is PowerShell 7+ only.
   - `$run.ExitCode` returns `$null` in PowerShell 5.1 after `WaitForExit(timeout)` unless `$run.Handle` is cached, producing false failures even on `DTC PASS`.
2. **`Director.ps1` stale `request.json` and 1-shot arrays (`P1`, resolved)**:
   - Enforced `[object[]]$shotsArray = @($data.shots)` while retaining `-isnot [array]` rejection for invalid JSON.
   - Abandoned `request.json` files older than `10 s` are removed before moving a new request.
3. **`main.gd` lifecycle guards (`P0`, resolved)**:
   - `leave()` guards `get_viewport()`, `get_tree()`, `rig`, `director`, and `link`.
   - `blocked()` checks `is_instance_valid(se)` before calling `.get("_mod_menu")`.
   - `change_language()` preserves clean view and reapplies `recovery_mode`, and `play()` refreshes `recovery_mode`.
4. **`director.gd` numeric types and shot state (`P0`, resolved)**:
   - `not float(rate) in RATES` prevents integer `1` from failing membership against `[0.25, 0.5, 1.0]`.
   - Added bounds guard in `animate()`, preserved tracked yaw at `dt == 0`, returned `"playing"` cleanly on cuts, and stored actual unit battlefield position as recovery origin.
5. **`bridge.gd` Windows atomicity (`P1`, resolved)**:
   - Retries `rename_absolute` up to 3 times with direct-write fallback and `.tmp` cleanup.
   - Guards `is_instance_valid(host.ui)` after `await RenderingServer.frame_post_draw`.
6. **Security & privacy**:
   - No network calls, API keys, or code execution from `brief` or unit labels.
   - `preview.jpg` is opt-in (off by default) and deleted on disconnect.
   - Automated privacy/integrity CI runs on every push and PR (`.github/workflows/ci.yml` + `qa/check_repo.py`).
7. **`0.3.0` capture, export, manual save/load & occlusion (`P1/P2`, resolved)**:
   - `recorder.gd` captures frames on a bounded worker queue (`MAX_QUEUE = 8`) with `Thread` + `Mutex` + `Semaphore`, writes `frames.ffconcat`/`take.json`/`markers.csv`/`markers.srt`, and throttles speed markers (`> 0.05` delta) during continuous spline ramps.
   - `Export.ps1` auto-detects `libx264`, `h264_nvenc` (with software fallback), `libopenh264`, and `mpeg4`, protects against accidental overwrites (`-Force`), mixes music and timed cues (`adelay`/`afade`/`amix`), and verifies outputs via `ffprobe`.
   - `director.gd`/`panel.gd`/`main.gd` add inline manual JSON save/load under `user://defilade_trailer_creator/sequences/` with atomic `.tmp` + rename writes, direct-write fallback, filename/traversal sanitization, `64 KiB` limit, and `LineEdit` focus guards blocking `WASD`/`Q`/`E` drift.
   - `rig.gd` adds opt-in F9 `avoid_occlusion` (`Off`/`On`) raycasting `StaticBody3D`/`AnimatableBody3D`/`CSGShape3D` with cached subject RID exclusion and 2-iteration unit pass-through.
8. **`0.4.0` spline evaluator & speed-ramp round-trip (`P1`, resolved)**:
   - `spline.gd` implements Barry-Goldman centripetal Catmull-Rom (safe knot clamping on coincident/uneven points), cubic Bézier (auto or explicit `handle_in`/`handle_out`), linear interpolation, clamped cubic Hermite `fov` curves, and smooth `speed` ramps.
   - QA caught that capturing a keyframe or shot after playing a smooth spline speed ramp could store an intermediate non-discrete `speed` outside `RATES`, breaking JSON round-trip validation. Added `_snap_rate()` inside `director.add_keyframe()` and `director.snapshot()`.
9. **`0.5.0` battle-event director & hysteresis (`P2`, resolved)**:
   - `events.gd` uses throttled (`0.1 s`) state-diff scanning, priority queue, per-type/per-unit cooldowns, `1.8 s` TTL expiry, `min_hold` hysteresis, and priority preemption (`+20` margin after `0.75 s`).
   - First QA pass caught `main.gd` passing the `modules.events` script class instead of `modules.events.new()` to `director.setup()`. Fixed and verified across `216` headless / `227` graphical checks with zero stderr errors.
10. **Known limitations**:
   - Live skirmish validation in **Defilade + DefiladeSE** is pending (including live map collider verification for opt-in `avoid_occlusion`).
   - No battle rewind by design; playback advances the live battle.
