# Defilade Trailer Creator · QA · 0.3.0

## English

Version `0.3.0` passed **139 graphical checks**, **128 headless checks** and real **FFmpeg + `ffprobe`** MP4 export verification (`EXPORT_QA=PASS`) in Godot `4.4.1` (Windows PowerShell `5.1`, simulated API and units) with zero failures and zero stderr errors. Earlier `0.2.0` passed 119 graphical and 114 headless checks. Detailed logs and micro-benchmarks are recorded in [QA_RESULTS.md](QA_RESULTS.md) and [PERFORMANCE_BASELINE.md](PERFORMANCE_BASELINE.md).

The `0.2.0` suite adds checks for framing preservation on unit cycle, framerate-independent smooth turn tracking (30 vs 60 FPS), hillside/ridge sightline clearance (`sightline_lift` and `best_slope_yaw`), extended JSON plans (`pull`, `fov_end`, `orbit_dir`, `easing`), lost-subject recovery (`Recover`, `Hold`, `Stop`), 15 enter/leave leak cycles, 1-shot PowerShell 5.1 serialization, Unicode file paths with spaces, and a 300-tick `_process` benchmark.

Run the commands below from the project root using **Windows PowerShell 5.1+** or **PowerShell 7.4+**. Pass `-NoCopyDocs` when using an existing preview image as background so the repository screenshots in `docs/` are preserved.

**Live match validation is pending.** In an earlier test, DefiladeSE 1.3.2 loaded the prototype alongside Spanish Army 1.2.13 in a separate copy of Defilade 0.1.283. The game ran out of memory while building the map in mud_walls.gd, before the editor opened. Another instance was running. The [log excerpt](smoke-test.txt) predates the stills feature and language selector. Check hotkeys, HUD isolation, input handling, unit tracking, 3D stills and restoration during a local skirmish with a single instance of the game.

## Español

La versión `0.3.0` superó **139 comprobaciones gráficas**, **128 sin pantalla** y la exportación E2E real con **FFmpeg + `ffprobe`** (`EXPORT_QA=PASS`) en Godot `4.4.1` (Windows PowerShell `5.1`, API y unidades simuladas) con cero fallos y cero errores en stderr. La versión anterior `0.2.0` superó 119 gráficas y 114 sin pantalla. Los registros detallados y métricas figuran en [QA_RESULTS.md](QA_RESULTS.md) y [PERFORMANCE_BASELINE.md](PERFORMANCE_BASELINE.md).

La suite `0.2.0` añade pruebas de preservación de encuadre al ciclar unidades, seguimiento suave en giros independiente de FPS (30 frente a 60 FPS), despeje de crestas y pendientes (`sightline_lift` y `best_slope_yaw`), planes JSON extendidos (`pull`, `fov_end`, `orbit_dir`, `easing`), recuperación de unidad perdida (`Recover`, `Hold`, `Stop`), 15 ciclos sin fugas, serialización de 1 plano en PowerShell 5.1, rutas Unicode con espacios y benchmark de 300 ticks.

Ejecuta estas órdenes desde la raíz del proyecto con **Windows PowerShell 5.1+** o **PowerShell 7.4+**. Añade `-NoCopyDocs` cuando uses una captura existente como fondo para no sobrescribir las vistas de `docs/`.

**Queda pendiente la validación en partida real.** En una prueba anterior con una copia aislada de Defilade 0.1.283, DefiladeSE 1.3.2 cargó el prototipo junto a Spanish Army 1.2.13. La aplicación agotó la memoria durante la generación del escenario en mud_walls.gd, antes de abrir el editor. Había otra instancia de Defilade en marcha. El [extracto del registro](smoke-test.txt) es anterior a la opción de foto y al selector de idioma. Queda probar los atajos, la ocultación de la interfaz, el bloqueo de órdenes al juego, el seguimiento, la foto 3D y la restauración al salir en una escaramuza local con una sola instancia de Defilade.

## Commands / Órdenes

```powershell
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe' -Background 'C:\Media\frame.jpg' -NoCopyDocs
```
