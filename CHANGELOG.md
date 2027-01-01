# Changelog

## 0.2.0 — 2026-12-31 (dev/0.2.0-milestone)

### Añadido
- **Seguimiento suave en giros** independiente del framerate (`1 - exp(-k * dt)`) en `rig.gd`.
- **Encuadre consciente de pendientes y crestas**: `sightline_lift()` y `best_slope_yaw()` elevan la lente o seleccionan un azimut alternativo cuando el terreno tapa la línea de visión (sin alterar el comportamiento en terreno llano).
- **Recuperación automática de sujeto perdido**: nuevo ajuste F9 `recover_lost` (`Recover`, `Hold`, `Stop`) en `main.gd`, con reemplazo al aliado más cercano de la misma clase (`find_replacement`), transición suave (`recover_to`) y respaldo a plano fijo si no quedan aliados.
- **Movimiento `pull`** (`Pull out` / `Alejar`) en la fila de movimientos de Manual y en el protocolo JSON.
- **Campos JSON opcionales retrocompatibles**: `fov_end` (`20–85°`), `orbit_dir` (`1` o `-1`) y `easing` (`smooth`, `linear`, `ease_in`, `ease_out`).
- **Metadatos no disruptivos en `response.json`**: `recoveries`, `recovery_mode` y `camera` (`fov`, `distance`).
- **Suite QA ampliada** a `114` checks headless y `119` checks gráficos (`qa/inspect.gd` y `qa/Test.ps1`), incluyendo pruebas de giros 30/60 FPS, preservación de yaw en el fotograma final, pendientes/crestas, recuperación pre-corte y en mitad de toma, las 4 curvas de easing, secuencia máxima de 12 planos, filtros de unidad (`hp=0`, `destroyed`, `bay_hidden`, `Wreck_`), `display_name`, reset de cámara ortogonal, 15 ciclos sin fugas, micro-benchmark `PERF tick_us`, plan de 1 plano, ruta Unicode con espacios, rechazo de JSON no-array / 13 planos, limpieza de `request.json` huérfano y sesión ausente.
- **Documentación de continuidad** en `docs/` (`PROJECT_STATE.md`, `ARCHITECTURE.md`, `FEATURE_MATRIX.md`, `DEVELOPMENT_ROADMAP.md`, `TECHNICAL_AUDIT.md`, `CINEMATIC_GUIDELINES.md`, `COMPATIBILITY_MATRIX.md`, `TEST_PLAN.md`, `QA_RESULTS.md`, `PERFORMANCE_BASELINE.md`, `KNOWN_ISSUES.md`, `DECISIONS.md`, `HANDOFF.md`).

### Corregido
- **Preservación de encuadre `Wide` al ciclar unidades** en `rig.gd` (antes saltaba a `Action`).
- **Compatibilidad con Windows PowerShell 5.1** en `qa/Test.ps1` (aislamiento `APPDATA`/`LOCALAPPDATA`, `$run.Handle` para evitar `ExitCode == $null` y flag opcional `-NoCopyDocs`).
- **Robustez de `Director.ps1`** en PS 5.1: serialización segura de arrays de 1 plano manteniendo rechazo `-isnot [array]`, limpieza de `request.json` huérfano (`> 10 s`) y guarda null en `$meta`.
- **Guardas de ciclo de vida en `main.gd`** (`leave()`, `blocked()`, preservación de vista limpia en `change_language()`).
- **Escritura de buzón en `bridge.gd`**: reintento de `rename_absolute` en Windows con respaldo directo, limpieza de `.tmp` y guarda `is_instance_valid(host.ui)` tras `await`.
- **Comparación numérica en `director.gd`**: `float(rate) in RATES`, `float(orbit_dir)` y guarda de índice en `animate()`.

- **Yaw en fotograma final y origen de recuperación en `director.gd`**: `cue()` inicializa `rig.yaw = _base_yaw`, `animate()` ya no revierte el yaw seguido en `hold`/`push`/`pull` al terminar el plano (`dt == 0`), `tick()` devuelve `"playing"` tras un corte limpio y `load_plan()` guarda la posición real de la unidad para recuperación pre-corte.
- **Refresco de `recovery_mode` en `main.gd`**: `play()` relee el ajuste F9 `recover_lost` antes de `director.begin()`.
- **Notas de validación**: Verificado en Godot `4.4.1` (API y unidades simuladas): `114/114` headless y `119/119` gráficos, `0` errores.
- **Pendiente**: validación en partida real dentro de **Defilade 0.1.283 + DefiladeSE 1.3.2**.

## 0.1.0 — 2026-12-30 (`6f041769`)

- Lanzamiento inicial alpha: editor manual y modo Agente IA con buzón local, bilingüe EN/ES (`Auto`/`EN`/`ES`), hasta 12 planos, velocidades `0.25×`/`0.5×`/`1×`, fotos de prueba opt-in y suite QA inicial (60 headless / 65 gráficos en Godot `4.7.1`).
