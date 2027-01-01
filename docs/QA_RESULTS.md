# Defilade Trailer Creator — QA Results

Execution environment: Windows (Windows PowerShell `5.1`), Godot `4.4.1-stable` (OpenGL Compatibility).

| Run | Version | Mode | Checks | Failures | Stderr `ERROR` | Exit | Time | Result |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| Baseline Run 1 (before `ExitCode` fix) | `0.1.0` | Headless | 60 | 0 | 0 | 1 (PS 5.1 false positive) | 8 995 ms | `DTC PASS` |
| Baseline Run 1 (before `ExitCode` fix) | `0.1.0` | Graphical | 65 | 0 | 0 | 1 (PS 5.1 false positive) | 14 054 ms | `DTC PASS` |
| Baseline Run 2 (after `$run.Handle` fix) | `0.1.0` | Headless | 60 | 0 | 0 | 0 | 8 131 ms | `PASS` |
| Dev Run 1 (caught `int` vs `float` `RATES` bug) | `0.2.0` | Headless | 93 | 11 | `SCRIPT ERROR` | 1 | 12 983 ms | `FAIL` (fixed) |
| Dev Run 1 | `0.2.0` | Graphical | 98 | 11 | `SCRIPT ERROR` | 1 | 12 437 ms | `FAIL` (fixed) |
| Dev Run 2 (after `float(rate)` + `animate` guard) | `0.2.0` | Headless | 93 | 0 | 0 | 0 | 8 564 ms | `PASS` |
| Dev Run 2 | `0.2.0` | Graphical | 98 | 0 | 0 | 0 | 14 375 ms | `PASS` |
| Pre-release (final-frame yaw + `shot_focus` + `play()` + extra tests) | `0.2.0` | Headless | **114** | **0** | **0** | **0** | **12 468 ms** | **`PASS`** |
| Pre-release | `0.2.0` | Graphical | **119** | **0** | **0** | **0** | **15 583 ms** | **`PASS`** |
| Extracted release ZIP E2E | `0.2.0` | Headless | **114** | **0** | **0** | **0** | — | **`PASS`** |
| Extracted release ZIP E2E | `0.2.0` | Graphical | **119** | **0** | **0** | **0** | — | **`PASS`** |

## Visual verification (`0.2.0`)

Generated captures (`manual.jpg` and `manual_en.jpg` rendered over `docs/manual.jpg`) were inspected directly:
- The 4-motion row (`Hold | Push in | Orbit | Pull out` and `Fijo | Acercar | Órbita | Alejar`) fits cleanly inside the exact `368 × 729 px` card with zero clipping or overlap.
- Header version displays `0.2.0`.
- All four resolutions (`1280×720`, `1920×1080`, `2560×1080`, `3840×2160`) pass layout checks in both EN and ES for Manual and AI agent modes.

## Pending

- **Live Defilade skirmish validation**: pending execution inside Defilade + DefiladeSE.
