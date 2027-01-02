# Defilade Trailer Creator — QA Results

Execution environment: Windows (Windows PowerShell `5.1`), Godot `4.4.1-stable` (OpenGL Compatibility), FFmpeg/`ffprobe`.

| Run | Version | Mode | Checks | Failures | Stderr `ERROR` | Exit | Time | Result |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| Baseline Run 1 (before `ExitCode` fix) | `0.1.0` | Headless | 60 | 0 | 0 | 1 (PS 5.1 false positive) | 8 995 ms | `DTC PASS` |
| Baseline Run 1 (before `ExitCode` fix) | `0.1.0` | Graphical | 65 | 0 | 0 | 1 (PS 5.1 false positive) | 14 054 ms | `DTC PASS` |
| Baseline Run 2 (after `$run.Handle` fix) | `0.1.0` | Headless | 60 | 0 | 0 | 0 | 8 131 ms | `PASS` |
| Pre-release `0.2.0` | `0.2.0` | Headless | 114 | 0 | 0 | 0 | 12 468 ms | `PASS` |
| Pre-release `0.2.0` | `0.2.0` | Graphical | 119 | 0 | 0 | 0 | 15 583 ms | `PASS` |
| Milestone `0.3.0` (capture + cue sheets + audio plan) | `0.3.0` | Headless | **128** | **0** | **0** | **0** | **9 585 ms** | **`PASS`** |
| Milestone `0.3.0` (real capture + FFmpeg/`ffprobe` MP4) | `0.3.0` | Graphical + FFmpeg | **139** | **0** | **0** | **0** | **15 576 ms** | **`PASS`** |
| `0.3.x` P1 (manual JSON save/load + opt-in occlusion) | `0.3.0` | Headless | **154** | **0** | **0** | **0** | — | **`PASS`** |
| `0.3.x` P1 (manual JSON save/load + opt-in occlusion) | `0.3.0` | Graphical | **165** | **0** | **0** | **0** | — | **`PASS`** |
| Milestone `0.4.0` (keyframes & splines) | `0.4.0` | Headless | **186** | **0** | **0** | **0** | — | **`PASS`** |
| Milestone `0.4.0` (keyframes & splines) | `0.4.0` | Graphical | **197** | **0** | **0** | **0** | — | **`PASS`** |
| Milestone `0.5.0` (battle-event director) | `0.5.0` | Headless | **216** | **0** | **0** | **0** | — | **`PASS`** |
| Milestone `0.5.0` (battle-event director) | `0.5.0` | Graphical | **227** | **0** | **0** | **0** | — | **`PASS`** |

## Visual verification (`0.5.0`)

- `● Rec` / `● Grabar`, `▶ Play` / `▶ Reproducir`, the inline Path/Keyframe row, the inline Events row (`Events · On/Off`, toggle, `Trigger` cycler), and the inline JSON save/load row fit cleanly inside the `546 × 280 px` sequence strip with zero clipping across all four tested resolutions (`1280×720`, `1920×1080`, `2560×1080`, `3840×2160`) in both EN and ES. Left card remains `368 × 729 px`.
- Header version displays `0.5.0`.
- `0.5.0` micro-benchmarks (300 ticks): Headless `PERF tick_us=42.2`, `PERF_SPLINE tick_us=43.8`, `PERF_EVENTS tick_us=34.4`; Graphical `PERF tick_us=41.5`, `PERF_SPLINE tick_us=40.7`, `PERF_EVENTS tick_us=33.1`.
- Real FFmpeg E2E output verified via `ffprobe`: `h264` + `aac`, `1280×720`, `30 fps`, mixed music + delayed cue, Unicode filename, overwrite protection, and missing-FFmpeg error handling.

## Pending

- **Live Defilade skirmish validation**: pending execution inside Defilade + DefiladeSE.
