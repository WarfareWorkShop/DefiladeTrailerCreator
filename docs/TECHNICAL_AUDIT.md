# Defilade Trailer Creator — Technical Audit

## QA environment summary

- **Automated runner**: Godot `4.4.1-stable` (isolated under `local/tools/`, gitignored) with simulated API and units.
- **Shell compatibility**: Windows PowerShell `5.1+` and PowerShell `7.4+`.
- **Optional tooling**: FFmpeg supported as a candidate external tool for milestone `0.3`.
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
7. **Known limitations**:
   - Checks terrain height (`arena.ground_y`) and ridge sightlines only; no building/wall raycasts yet.
   - No battle rewind or in-UI manual project save/load yet.
