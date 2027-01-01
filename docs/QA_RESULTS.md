# Defilade Trailer Creator — QA Results

Entorno de ejecución: Windows (Windows PowerShell `5.1`), Godot `4.4.1-stable` (OpenGL Compatibility).

| Ejecución | Versión | Modo | Checks | Fallos | Stderr ERROR | Exit | Tiempo | Resultado |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| Baseline Run 1 (antes de fix `ExitCode`) | `0.1.0` | Headless | 60 | 0 | 0 | 1 (falso positivo PS 5.1) | 8 995 ms | `DTC PASS` |
| Baseline Run 1 (antes de fix `ExitCode`) | `0.1.0` | Gráfico | 65 | 0 | 0 | 1 (falso positivo PS 5.1) | 14 054 ms | `DTC PASS` |
| Baseline Run 2 (tras fix `$run.Handle`) | `0.1.0` | Headless | 60 | 0 | 0 | 0 | 8 131 ms | `PASS` |
| Desarrollo Run 1 (catch bug `int` vs `float` en `RATES`) | `0.2.0` | Headless | 93 | 11 | `SCRIPT ERROR` | 1 | 12 983 ms | `FAIL` (corregido) |
| Desarrollo Run 1 | `0.2.0` | Gráfico | 98 | 11 | `SCRIPT ERROR` | 1 | 12 437 ms | `FAIL` (corregido) |
| Desarrollo Run 2 (tras fix `float(rate)` + `animate` guard + `await` baseline) | `0.2.0` | Headless | 93 | 0 | 0 | 0 | 8 564 ms | `PASS` |
| Desarrollo Run 2 | `0.2.0` | Gráfico | 98 | 0 | 0 | 0 | 14 375 ms | `PASS` |
| Pre-release (tras fix yaw final + `shot_focus` + `play()` + pruebas extra) | `0.2.0` | Headless | 114 | 0 | 0 | 0 | 12 468 ms | `PASS` |
| Pre-release | `0.2.0` | Gráfico | 119 | 0 | 0 | 0 | 15 583 ms | `PASS` |
| Hito 0.3.0 (captura asíncrona + hojas NLE + audio + FFmpeg E2E) | `0.3.0` | Headless | **128** | **0** | **0** | **0** | **9 585 ms** | **`PASS`** |
| Hito 0.3.0 (captura real + `ffprobe` MP4 `h264`/`aac` Unicode) | `0.3.0` | Gráfico + FFmpeg | **139** | **0** | **0** | **0** | **15 576 ms** | **`PASS`** |

## Verificación visual local (0.2.0)

Se inspeccionaron directamente las capturas generadas en la ejecución gráfica `0.2.0` (`manual.jpg` y `manual_en.jpg` sobre `docs/manual.jpg`):
- La fila de 4 movimientos (`Fijo | Acercar | Órbita | Alejar` y `Hold | Push in | Orbit | Pull out`) encaja en el mismo ancho exacto de `368 × 729 px` sin recortes ni solapamientos.
- Versión mostrada en cabecera: `0.2.0`.
- Todas las resoluciones (`1280×720`, `1920×1080`, `2560×1080`, `3840×2160`) en `es`/`en` y `manual`/`agent` superan la comprobación de layout sin colisión entre tarjetas.

## Pendiente

- **Validación en partida real dentro de Defilade**: pendiente de ejecución en escaramuza real.
