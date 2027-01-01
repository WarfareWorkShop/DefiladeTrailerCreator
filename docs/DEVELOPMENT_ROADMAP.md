# Defilade Trailer Creator — Development Roadmap

## Reconciliación con el roadmap original

- **0.1.0 (Completado — upstream `6f041769`)**: Prototipo funcional bilingüe con editor manual, secuencia de 1–12 planos, modo Agente IA con buzón local, fotos de prueba opt-in y suite QA inicial.
- **0.2.0 (Completado en simulación Godot 4.4.1 — pendiente validación en batalla real)**:
  - **P0**: Compatibilidad PowerShell 5.1 en `qa/Test.ps1` y `Director.ps1`, guardas null en `main.gd`/`bridge.gd`/`director.gd`, fix `float(rate) in RATES`.
  - **P1**: Seguimiento suave en giros independiente del framerate, encuadre consciente de pendientes/crestas, recuperación de sujeto perdido (`Recover`/`Hold`/`Stop`), preservación de encuadre al ciclar unidades, `pull` + `fov_end` + `orbit_dir` + `easing`, limpieza de `request.json` huérfano, suite ampliada a 93/98 checks y documentación de continuidad.

## Próximos hitos

| Prioridad | Hito | Tarea | Criterio de aceptación | Estado |
| --- | --- | --- | --- | --- |
| P0 | 0.2.x | Validación en partida real Defilade 0.1.283 + DefiladeSE 1.3.2 | Completar checklist de [TEST_PLAN.md](TEST_PLAN.md) sin OOM, errores ni pérdida de estado al salir. | `PENDING_ENV` |
| P1 | 0.2.x | Guardado/carga manual de JSON desde panel | Importar/exportar planes sin depender de `Director.ps1`. | `PLANNED` |
| P1 | 0.2.x | Raycast de oclusión contra edificios/props (opcional seguro) | Evitar clipping con estructuras en Defilade real sin coste alto por frame. | `PLANNED` |
| P2 | 0.3 | Pipeline de captura y exportación FFmpeg local | `recorder.gd` + `Export.ps1` + verificación `ffprobe` E2E completados en simulación. | `VERIFIED_SIM` |
| P2 | 0.3 | Marcadores y sincronización de audio | Bloque `audio` opcional, `markers.csv`, `markers.srt` y mezcla `adelay`/`afade`/`amix`. | `VERIFIED_SIM` |
| P3 | 0.4 | Keyframes y splines (Catmull-Rom / Bézier) | Trayectorias continuas con control de velocidad y FOV por keyframe. | `PLANNED` |
| P3 | 0.5 | Director por eventos de batalla | Reaccionar a fuego, destrucción, llegadas y sobrevuelos con histéresis de corte. | `PLANNED` |
