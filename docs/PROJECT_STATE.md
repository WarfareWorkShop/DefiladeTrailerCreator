# Defilade Trailer Creator — Project State

- **Current version**: `0.2.0` (on `main`, tagged `v0.2.0`, based on `0.1.0 alpha` @ `6f04176`).
- **Repository**: `https://github.com/WarfareWorkShop/DefiladeTrailerCreator`
- **Author**: Warfare WorkShop (special thanks to P3LAY for DefiladeSE).
- **License**: MIT.
- **Mod UI languages**: English (`en`) and Spanish (`es`) with verified key parity and `Auto` / `EN` / `ES` selection.
- **Repository documentation language**: English only.
- **Scope**: General-purpose cinematic direction toolkit for single-process local **Defilade** skirmishes (requires DefiladeSE; **Spanish Army is optional**).

## Verified status

- **Implemented and verified in Godot `4.4.1` (simulated API and units)**:
  - Framerate-independent smooth turn tracking (`rig.gd`).
  - Ridge sightline clearance and slope-aware azimuth selection (`sightline_lift`, `best_slope_yaw`).
  - Configurable lost-subject recovery (`Recover` / `Hold` / `Stop` via F9 `recover_lost`) with smooth glide and hold fallback when no allies remain.
  - Framing preservation (`Wide`) when cycling units.
  - `pull` motion (`Pull out` / `Alejar`), `fov_end`, `orbit_dir` (`1` / `-1`), and `easing` (`smooth`, `linear`, `ease_in`, `ease_out`).
  - Lifecycle hardening (`main.gd`), atomic mailbox retry/fallback (`bridge.gd`), Windows PowerShell 5.1+ compatibility (`Director.ps1`, `qa/Test.ps1`), and privacy/integrity CI (`.github/workflows/ci.yml` + `qa/check_repo.py`).
  - Expanded QA suite: **114 headless checks** and **119 graphical checks** (`failures=0`, 0 stderr errors).
- **Pending live validation**:
  - Live skirmish testing in **Defilade 0.1.283 + DefiladeSE 1.3.2**. See [QA_RESULTS.md](QA_RESULTS.md) and [HANDOFF.md](HANDOFF.md).

## Running tests (Windows PowerShell 5.1+)

```powershell
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe' -Background .\docs\manual.jpg -NoCopyDocs
```

## Next objective

1. Validate `0.2.0` in a live local skirmish (Defilade + DefiladeSE, with and without Spanish Army) using [TEST_PLAN.md](TEST_PLAN.md).
2. Progress milestone **0.3** (frame capture, audio cue sync, and local FFmpeg MP4 export).
