# Defilade Trailer Creator — Performance Baseline

Mediciones tomadas con **Godot 4.4.1** (API y unidades simuladas, renderizador OpenGL Compatibility). No representan FPS de una batalla completa de Defilade.

## Tiempos de suite QA

| Versión | Modo | Tiempo total | Checks |
| --- | --- | ---: | ---: |
| `0.1.0` | Headless | `8 131 ms` | 60 |
| `0.2.0` | Headless | `8 564 ms` | 93 |
| `0.1.0` | Gráfico | `14 054 ms` | 65 |
| `0.2.0` | Gráfico | `14 375 ms` | 98 |

## Micro-benchmark de `_process` durante reproducción (`0.2.0`, 300 frames simulados)

| Modo | Coste medio por tick (`PERF tick_us`) | Equivalente en presupuesto 60 FPS (16 667 µs) |
| --- | ---: | ---: |
| Headless | `27.7 µs` | `0.17 %` |
| Gráfico | `39.8 µs` | `0.24 %` |

## Estabilidad / Fugas

- **15 ciclos `enter()` → seleccionar unidad → añadir plano → `leave()`**: `0` nodos `TrailerCreatorLens` huérfanos y `0` nodos `CanvasLayer` huérfanos tras drenar `queue_free()`.

## Cuellos de botella potenciales a vigilar en partida real

- `sightline_lift` ejecuta 4 llamadas a `arena.ground_y()` por frame durante el seguimiento (y hasta 8×4 al iniciar un plano en pendiente). En Defilade real debe medirse su coste si `ground_y()` realiza consultas complejas.
- `bridge.poll()` hace I/O de disco cada 200 ms solo cuando el modo Agente IA está activo.
