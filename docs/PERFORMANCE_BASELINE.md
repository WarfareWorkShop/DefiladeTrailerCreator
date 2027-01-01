# Defilade Trailer Creator — Performance Baseline

Measurements captured in **Godot `4.4.1`** (simulated API and units, OpenGL Compatibility renderer). These figures do not represent full-battle FPS in Defilade.

## QA suite timings

| Version | Mode | Total time | Checks |
| --- | --- | ---: | ---: |
| `0.1.0` | Headless | `8 131 ms` | 60 |
| `0.2.0` | Headless | `8 564 ms` | 93 |
| `0.1.0` | Graphical | `14 054 ms` | 65 |
| `0.2.0` | Graphical | `14 375 ms` | 98 |

## `_process` micro-benchmark during playback (`0.2.0`, 300 simulated frames)

| Mode | Average tick cost (`PERF tick_us`) | Share of 60 FPS budget (16 667 µs) |
| --- | ---: | ---: |
| Headless | `27.7 µs` | `0.17 %` |
| Graphical | `39.8 µs` | `0.24 %` |

## Stability / leak checks

- **15 cycles of `enter()` → select unit → add shot → `leave()`**: `0` orphaned `TrailerCreatorLens` nodes and `0` orphaned `CanvasLayer` nodes after draining `queue_free()`.

## Potential live-match hotspots to monitor

- `sightline_lift` invokes `arena.ground_y()` 4 times per tracking frame (and up to 8×4 on steep shot cuts). Measure in live Defilade if `ground_y()` performs heavy queries.
- `bridge.poll()` polls disk every `200 ms` only while AI agent mode is enabled.
