# Defilade Trailer Creator — Project State

- **Versión actual**: `0.3.0` (en rama local `dev/0.3.0-capture-export`, partiendo de `main` @ `3976584` / `v0.2.0`).
- **Repositorio**: `https://github.com/WarfareWorkShop/DefiladeTrailerCreator`
- **Autor original**: Warfare WorkShop (con agradecimientos a P3LAY por DefiladeSE).
- **Licencia**: MIT.
- **Idiomas**: Español (`es`) e inglés (`en`) con paridad de claves verificada y selección `Auto` / `EN` / `ES`.
- **Alcance**: Herramienta general de dirección cinematográfica para partidas locales en un solo proceso de **Defilade** (requiere DefiladeSE; **Spanish Army es opcional**).

## Estado verificable

- **Implementado y verificado en Godot 4.4.1 (API y unidades simuladas)**:
  - Seguimiento suave en giros independiente del framerate (`rig.gd`).
  - Detección de crestas y selección de azimut libre en pendientes (`sightline_lift`, `best_slope_yaw`).
  - Recuperación automática de sujeto perdido en reproducción (`Recover` / `Hold` / `Stop`, configurable vía F9 `recover_lost`) con transición suave y respaldo a plano fijo si no quedan aliados.
  - Preservación de encuadre al ciclar unidades (`Wide` deja de resetearse a `Action`).
  - Movimiento `pull` (`Pull out` / `Alejar`), `fov_end`, `orbit_dir` (`1` / `-1`) y `easing` (`smooth`, `linear`, `ease_in`, `ease_out`).
  - Endurecimiento de `main.gd` (`leave()`, `blocked()`), `bridge.gd` (reintentos/respaldo en escritura atómica y metadatos de cámara/recuperación), `Director.ps1` (array de 1 plano en PS 5.1, limpieza de `request.json` huérfano) y `qa/Test.ps1` (compatible con Windows PowerShell 5.1 y PowerShell 7.4+).
  - **0.3.0**: Captura asíncrona de fotogramas (`recorder.gd`), hojas de montaje (`frames.ffconcat`, `take.json`, `markers.csv`, `markers.srt`), plan de audio opcional retrocompatible (`director.gd`), botón `● Rec` / `● Grabar`, operaciones `record` y `export` (`Director.ps1` + `Export.ps1`), y exportación real MP4 con FFmpeg/`ffprobe` (`h264` + `aac`, música + cues).
  - Suite ampliada: **128 checks headless**, **139 checks gráficos** y **`EXPORT_QA=PASS`** (`failures=0`, 0 errores en stderr).
- **Pendiente de validación en partida real**:
  - Validación en **Defilade 0.1.283 + DefiladeSE 1.3.2** (pendiente de validación en escaramuza real). Ver [QA_RESULTS.md](QA_RESULTS.md) y [HANDOFF.md](HANDOFF.md).

## Cómo ejecutar pruebas (Windows PowerShell 5.1+)

```powershell
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot .\local\tools\godot-4.4.1\Godot_v4.4.1-stable_win64.exe
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot .\local\tools\godot-4.4.1\Godot_v4.4.1-stable_win64.exe -Background .\docs\manual.jpg -NoCopyDocs
```

## Próximo objetivo

1. Validar `0.3.0` en una escaramuza local real (Defilade + DefiladeSE, con y sin Spanish Army) usando [TEST_PLAN.md](TEST_PLAN.md).
2. Avanzar al hito **0.4** (keyframes libres y splines de cámara Catmull-Rom / Bézier).
