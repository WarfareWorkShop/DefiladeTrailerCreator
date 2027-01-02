# Defilade Trailer Creator — Performance Baseline

Measurements captured in **Godot `4.4.1`** (simulated API and units, OpenGL Compatibility renderer). These figures do not represent full-battle FPS in Defilade.

## QA suite timings

| Version | Mode | Total time | Checks |
| --- | --- | ---: | ---: |
| `0.1.0` | Headless | `8 131 ms` | 60 |
| `0.2.0` | Headless | `12 468 ms` | 114 |
| `0.3.0` | Headless | — | 154 |
| `0.4.0` | Headless | — | 186 |
| `0.5.0` | Headless | — | 216 |
| `0.1.0` | Graphical | `14 054 ms` | 65 |
| `0.2.0` | Graphical | `15 583 ms` | 119 |
| `0.3.0` | Graphical | — | 165 |
| `0.4.0` | Graphical | — | 197 |
| `0.5.0` | Graphical | — | 227 |

## `_process` micro-benchmark during playback (300 simulated frames)

| Version / Benchmark | Mode | Average tick cost | Share of 60 FPS budget (16 667 µs) |
| --- | --- | ---: | ---: |
| `0.2.0` (`PERF tick_us`) | Headless | `27.7 µs` | `0.17 %` |
| `0.2.0` (`PERF tick_us`) | Graphical | `39.8 µs` | `0.24 %` |
| `0.3.0` (`PERF tick_us`) | Headless | `21.0 µs` | `0.13 %` |
| `0.3.0` (`PERF tick_us`) | Graphical | `24.3 µs` | `0.15 %` |
| `0.4.0` standard (`PERF tick_us`) | Headless | `42.7 µs` | `0.26 %` |
| `0.4.0` standard (`PERF tick_us`) | Graphical | `32.0 µs` | `0.19 %` |
| `0.4.0` spline (`PERF_SPLINE tick_us`) | Headless | `107.4 µs` | `0.64 %` |
| `0.4.0` spline (`PERF_SPLINE tick_us`) | Graphical | `69.4 µs` | `0.42 %` |
| `0.5.0` standard (`PERF tick_us`) | Headless | `42.2 µs` | `0.25 %` |
| `0.5.0` standard (`PERF tick_us`) | Graphical | `41.5 µs` | `0.25 %` |
| `0.5.0` spline (`PERF_SPLINE tick_us`) | Headless | `43.8 µs` | `0.26 %` |
| `0.5.0` spline (`PERF_SPLINE tick_us`) | Graphical | `40.7 µs` | `0.24 %` |
| `0.5.0` events (`PERF_EVENTS tick_us`) | Headless | `34.4 µs` | `0.21 %` |
| `0.5.0` events (`PERF_EVENTS tick_us`) | Graphical | `33.1 µs` | `0.20 %` |

## Stability / leak checks

- **15 cycles of `enter()` → select unit → add shot → `leave()`**: `0` orphaned `TrailerCreatorLens` nodes and `0` orphaned `CanvasLayer` nodes after draining `queue_free()`.

## Potential live-match hotspots to monitor

- `sightline_lift` invokes `arena.ground_y()` 4 times per tracking frame (and up to 8×4 on steep shot cuts). Measure in live Defilade if `ground_y()` performs heavy queries.
- `bridge.poll()` polls disk every `200 ms` only while AI agent mode is enabled.
- `recorder.gd` GPU viewport readback (`get_image()`) runs on the main thread when capture is armed; resizing and disk encoding run on a background worker thread behind a bounded queue (`MAX_QUEUE = 8`).
- Opt-in `avoid_occlusion` performs 1–2 physics raycasts per frame only when enabled in F9 (default `Off`), caching subject RIDs to avoid per-frame allocations.
- `events.gd` scans unit lists only every `0.1 s` (`POLL_INTERVAL`) while Event Director or shot triggers are active; overhead is `~33–34 µs/tick` simulated.
