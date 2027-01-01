# Defilade Trailer Creator — Feature Matrix

Clasificación según auditoría de código y ejecución en Godot 4.4.1 (API simulada).

| ID | Funcionalidad | Estado | Archivos | Evidencia / Notas |
| --- | --- | --- | --- | --- |
| F-01 | Activación `Ctrl+F8` y bloqueo en MP online / split-process | `WORKING_UNVERIFIED` | `main.gd`, `mod.json` | Verificado en Godot 4.4.1 simulado; pendiente partida real Defilade. |
| F-02 | Restauración completa al salir (`leave()`) | `WORKING_UNVERIFIED` | `main.gd` | Verificado en simulador + guardas null añadidas + 15 ciclos sin fugas. |
| F-03 | Cámara libre WASD/Q/E/Shift + giro botón derecho + rueda zoom | `WORKING_UNVERIFIED` | `main.gd`, `rig.gd` | Sin cambios regresivos; pendiente prueba de input en Defilade real. |
| F-04 | Selección de unidades aliadas (clic y ciclado por tipo) | `WORKING_UNVERIFIED` | `rig.gd`, `main.gd` | Verificado; ahora preserva encuadre `Wide` al ciclar (`0.2.0`). |
| F-05 | Encuadres `Wide`/`Action`/`Close` y movimientos `Hold`/`Push`/`Orbit`/`Pull` | `WORKING_VERIFIED` (sim) | `rig.gd`, `director.gd`, `panel.gd` | `pull` añadido y verificado visualmente en 4 resoluciones EN/ES. |
| F-06 | Seguimiento suave en giros independiente de FPS | `WORKING_VERIFIED` (sim) | `rig.gd`, `director.gd` | Convergencia 30 vs 60 FPS `< 0.08 rad` verificada en Godot 4.4.1. |
| F-07 | Encuadre consciente de pendientes y evitación de crestas | `WORKING_VERIFIED` (sim) | `rig.gd` | `sightline_lift` + `best_slope_yaw` verificados sobre terreno sintético. |
| F-08 | Recuperación de sujeto perdido (`Recover`/`Hold`/`Stop`) | `WORKING_VERIFIED` (sim) | `rig.gd`, `director.gd`, `main.gd` | Probado: reemplazo cercano con glide, respaldo hold y modo estricto `stop`. |
| F-09 | Secuencia 1–12 planos, reordenar, actualizar, eliminar | `WORKING_VERIFIED` (sim) | `director.gd`, `panel.gd` | Sin regresiones respecto a `0.1.0`. |
| F-10 | Planes JSON extendidos (`fov_end`, `orbit_dir`, `easing`) y compat. `0.1.0` | `WORKING_VERIFIED` (sim) | `director.gd`, `Director.ps1` | Validación atómica y compatibilidad retroactiva probada. |
| F-11 | Buzón local IA y `Director.ps1` (PS 5.1+ y 7.4+) | `WORKING_VERIFIED` (sim) | `bridge.gd`, `Director.ps1` | E2E probado incluyendo plan de 1 plano y ruta Unicode con espacios. |
| F-12 | Fotos de prueba `preview.jpg` opt-in | `WORKING_VERIFIED` (sim) | `bridge.gd` | Probado en ejecución gráfica Godot 4.4.1 (pendiente escena 3D real). |
| F-13 | UI bilingüe `Auto`/`EN`/`ES` con paridad de claves | `WORKING_VERIFIED` (sim) | `locales.json`, `panel.gd`, `main.gd` | Verificado en EN/ES en 1280×720, 1920×1080, 2560×1080 y 3840×2160. |
| F-14 | Detección de oclusión de edificios / geometría 3D | `PLANNED` | `rig.gd` | Actualmente solo comprueba altura de terreno (`ground_y`). |
| F-15 | Guardado/carga manual de proyectos desde UI | `PLANNED` | `panel.gd`, `director.gd` | No existe en `0.2.0`; solo planes JSON vía agente o memoria de partida. |
| F-16 | Captura asíncrona de fotogramas y hojas NLE (`ffconcat`, `CSV`, `SRT`, `take.json`) | `WORKING_VERIFIED` (sim) | `recorder.gd`, `main.gd`, `panel.gd`, `bridge.gd` | Verificado en Godot 4.4.1 gráfico con `● Rec` y `write_errors=0`. |
| F-16b | Plan de audio opcional y exportación MP4 con FFmpeg/`ffprobe` | `WORKING_VERIFIED` (E2E) | `director.gd`, `Export.ps1`, `Director.ps1` | `EXPORT_QA=PASS`: `h264` + `aac`, música + cue retardado, ruta Unicode. |
| F-17 | Keyframes libres / splines de cámara | `PLANNED` | — | Hito `0.4`. |
| F-18 | Cortes automáticos por eventos de batalla | `PLANNED` | — | Hito `0.5`. |
