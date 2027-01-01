# Changelog

## 0.2.0 — 2026-12-31 (`v0.2.0`)

### Added
- **Smooth turn tracking**: framerate-independent exponential smoothing (`1 - exp(-k * dt)`) in `rig.gd`.
- **Slope & ridge framing**: `sightline_lift()` and `best_slope_yaw()` keep the lens above terrain and avoid uphill ridge occlusion without altering flat-ground framing.
- **Lost-subject recovery**: new F9 `recover_lost` setting (`Recover`, `Hold`, `Stop`) in `main.gd`, swapping smoothly to the nearest ally of the same class (`find_replacement`), falling back to holding the last position when none remain, or aborting strictly in `Stop` mode.
- **Pull-out motion** (`pull` / `Pull out` / `Alejar` in the bilingual mod UI) and optional backward-compatible JSON fields: `fov_end` (`20–85°`), `orbit_dir` (`1` or `-1`), and `easing` (`smooth`, `linear`, `ease_in`, `ease_out`).
- **Non-breaking `response.json` metadata**: `recoveries`, `recovery_mode`, and `camera` (`fov`, `distance`).
- **Expanded QA suite**: `114` headless checks and `119` graphical checks (`qa/inspect.gd` and `qa/Test.ps1`), covering 30/60 FPS turn tracking, final-frame yaw preservation, slope/ridge clearance, mid-shot and pre-cut recovery, all 4 easing curves, 12-shot maximum sequences, unit filters (`hp=0`, `destroyed`, `bay_hidden`, `Wreck_`), `display_name`, orthogonal camera reset, 15 enter/leave leak cycles, `_process` micro-benchmark, 1-shot PowerShell 5.1 serialization, Unicode paths with spaces, invalid non-array/13-shot rejection, stale `request.json` cleanup, and missing session handling.
- **Privacy & integrity CI**: GitHub Actions workflow (`.github/workflows/ci.yml`) running `qa/check_repo.py` on every push and pull request.
- **English continuity documentation** under `docs/`.

### Fixed
- **Wide framing preservation** when cycling units in `rig.gd`.
- **Final-frame yaw preservation & pre-cut recovery focus** in `director.gd` (`cue()` initializes `rig.yaw = _base_yaw`, `animate()` preserves tracked yaw at `dt == 0`, `tick()` returns `"playing"` on clean cuts, and `load_plan()` stores the unit's battlefield position).
- **F9 `recover_lost` refresh** in `main.gd` `play()`.
- **Windows PowerShell 5.1 compatibility** in `qa/Test.ps1` (`APPDATA`/`LOCALAPPDATA` isolation, `$run.Handle` caching, `-NoCopyDocs`) and `Director.ps1` (1-shot array serialization, stale `request.json` cleanup, null-safe `$meta`).
- **Lifecycle null guards** in `main.gd` (`leave()`, `blocked()`, preserving clean view across language switches).
- **Windows mailbox reliability** in `bridge.gd` (atomic rename retry with direct-write fallback, `.tmp` cleanup, `is_instance_valid(host.ui)` guard after `await`).
- **Numeric comparisons** in `director.gd` (`float(rate) in RATES`, `float(orbit_dir)`, bounds guard in `animate()`).

### Validation notes
- Verified in Godot `4.4.1` (simulated API and units): `114/114` headless and `119/119` graphical, `0` failures, `0` stderr errors.
- **Pending**: live skirmish validation in **Defilade 0.1.283 + DefiladeSE 1.3.2**.

## 0.1.0 — 2026-12-30 (`6f04176`)

- Initial alpha release: manual editor and AI agent mode with local mailbox, bilingual EN/ES mod UI (`Auto`/`EN`/`ES`), up to 12 shots, `0.25×`/`0.5×`/`1×` simulation speeds, opt-in test stills, and initial QA suite (60 headless / 65 graphical checks in Godot `4.7.1`).
