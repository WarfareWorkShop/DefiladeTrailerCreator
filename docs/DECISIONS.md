# Defilade Trailer Creator — Decisions Log

## ADR-001 — Preservar `main` en `6f041769` y trabajar en rama local `dev/0.2.0-milestone`
- **Fecha**: 2026-12-31
- **Contexto**: Repositorio clonado localmente sin modificaciones previas.
- **Decisión**: Crear `dev/0.2.0-milestone` sin tocar `main` y guardar snapshot + hashes SHA-256 en `local/baseline-0.1.0/`. No hacer `git push`.
- **Consecuencias**: Recuperación instantánea y trazable al estado `0.1.0`.

## ADR-002 — Godot 4.4.1 aislado en `local/tools/` para QA
- **Fecha**: 2026-12-31
- **Contexto**: La validación automatizada usa un binario local aislado de Godot 4.4.1 sin instalaciones globales.
- **Decisión**: Extraer Godot únicamente en `local/tools/godot-4.4.1/` (ignorado por Git), sin instalaciones globales.
- **Consecuencias**: Verificación automatizada headless y gráfica real; validación en Defilade `4.7.1` / `0.1.283` permanece explícitamente pendiente.

## ADR-003 — Compatibilidad PowerShell 5.1 en `qa/Test.ps1` y `Director.ps1`
- **Fecha**: 2026-12-31
- **Contexto**: Garantizar ejecución nativa en Windows PowerShell 5.1 sin exigir PowerShell 7.4+. `Start-Process -Environment` fallaba y `$run.ExitCode` devolvía `$null`.
- **Decisión**: Aislar `APPDATA`/`LOCALAPPDATA` temporalmente en `try/finally`, cachear `$null = $run.Handle`, forzar `[object[]]$shotsArray = @($data.shots)` manteniendo validación `-isnot [array]`, y añadir `[switch]$NoCopyDocs`.
- **Consecuencias**: Funciona tanto en Windows PowerShell 5.1 como en PowerShell 7.4+.

## ADR-004 — Suavizado exponencial y evitación discreta de crestas en `rig.gd`
- **Fecha**: 2026-12-31
- **Contexto**: El hito `0.2` pide seguimiento suave en giros y mejor encuadre en pendientes sin añadir dependencias ni reescribir el rig existente.
- **Decisión**: Usar suavizado exponencial independiente de FPS (`1 - exp(-k * dt)`), muestreo `sightline_lift` (`t = 0.25, 0.5, 0.75, 1.0`) y búsqueda de azimut alternativo `best_slope_yaw` solo cuando `base_lift > 0.35` (comportamiento idéntico en terreno llano).
- **Consecuencias**: Bajo coste (`< 40 µs/tick` simulado), sin cambios bruscos en terreno plano.

## ADR-005 — Recuperación configurable de sujeto perdido (`Recover` / `Hold` / `Stop`)
- **Fecha**: 2026-12-31
- **Contexto**: Perder una unidad durante una toma interrumpía la secuencia.
- **Decisión**: Añadir ajuste F9 `recover_lost` (`Recover` por defecto) que busca el aliado cercano de la misma clase con glide de `0.85 s`, cae a plano fijo si no quedan aliados, y conserva el comportamiento estricto con `Stop`.
- **Consecuencias**: Compatible hacia atrás y más robusto para rodaje en directo.

## ADR-006 — Mantener `pull` en UI y campos `0.2.0` opcionales en JSON
- **Fecha**: 2026-12-31
- **Contexto**: Se añadieron `pull`, `fov_end`, `orbit_dir` y `easing`.
- **Decisión**: Añadir botón `Pull out` / `Alejar` tras confirmar que el panel conserva exactamente `368 × 729 px` en 4 resoluciones EN/ES; hacer todos los campos nuevos opcionales con valores por defecto `0.1.0`.
- **Consecuencias**: Compatibilidad 100 % con planes JSON `0.1.0`.
