# Defilade Trailer Creator — Architecture

## Componentes principales (`mods/defilade_trailer_creator/`)

| Módulo | Responsabilidad | Dependencias |
| --- | --- | --- |
| `mod.json` | Metadatos del mod (`id`, `version: 0.3.0`, `battle_process: "one"`, `depends: []`). | DefiladeSE |
| `main.gd` | Ciclo de vida (`_mod_init`, `enter`, `leave`, `ended`, `_mod_unload`), entrada (`_input`), `_process`, ajustes F9 (`language`, `recover_lost`, `capture_fps`, `capture_height`, `capture_format`), orquestación UI, captura y puente IA. | `rig.gd`, `director.gd`, `panel.gd`, `bridge.gd`, `recorder.gd`, `locales.json` |
| `recorder.gd` | Captura asíncrona de fotogramas (`Thread`/`Mutex`/`Semaphore`, cola acotada), escalado a dimensiones pares y generación de `frames.ffconcat`, `take.json`, `markers.csv` y `markers.srt`. | `director.gd`, viewport |
| `Export.ps1` | Exportador MP4 local con FFmpeg (`libx264`, `h264_nvenc`, `libopenh264`, `mpeg4`), mezcla de música/cues con `adelay`/`afade`/`amix`, protección anti-sobrescritura y verificación con `ffprobe`. | FFmpeg / `ffprobe` (opcional) |
| `rig.gd` | Cámara independiente (`Camera3D`), seguimiento suave por suavizado exponencial, detección de crestas y pendientes (`sightline_lift`, `best_slope_yaw`), selección por clic y reemplazo de unidad cercana (`find_replacement`). | `arena.ground_y`, DefiladeSE API |
| `director.gd` | Secuencia de 1–12 planos, validación atómica de planes JSON (`load_plan`), interpolación con curvas (`smooth`, `linear`, `ease_in`, `ease_out`), movimientos (`hold`, `push`, `orbit`, `pull`), `fov_end`, `orbit_dir` y recuperación de sujeto perdido. | `rig.gd`, DefiladeSE API |
| `panel.gd` | UI `CanvasLayer` aislada en capa `1 << 19` (`MASK`), autoescalado para 1280×720 hasta 3840×2160, paneles Manual y Agente IA, tira de 12 planos. | `locales.json` |
| `bridge.gd` | Buzón local `user://defilade_trailer_creator/` (activo solo en modo Agente IA), sesión aleatoria de 12 bytes, deduplicación por UUID, escritura atómica con reintento/respaldo, capturas opcionales `preview.jpg`. | `director.gd`, `host` |
| `Director.ps1` | Cliente PowerShell (5.1+ y 7.4+) para agentes externos. Operaciones: `help`, `status`, `plan`, `preview`, `play`, `stop`. | `locales.json`, buzón local |
| `locales.json` | Catálogo bilingüe `en` / `es` con paridad estricta de claves. | — |

## Flujo de datos y aislamiento

- **Capa visual**: `panel.gd` marca sus controles con `visibility_layer = 1 << 19`. En vista limpia / reproducción, `canvas_cull_mask` pasa a `0` y el cursor se oculta; al salir (`leave()`) se restauran cámara original, `canvas_cull_mask`, `mouse_mode`, `Engine.time_scale` y `get_tree().paused`.
- **Comunicación IA**: solo mediante archivos JSON locales en `%APPDATA%\Godot\app_userdata\Defilade\defilade_trailer_creator` (`session.json`, `request.json`, `response.json`, y `preview.jpg` solo si el jugador habilita fotos de prueba). No hay red ni telemetría.
- **Estado temporal**: `main.gd` corre con `PROCESS_MODE_ALWAYS`, mide `dt` con reloj real (`Time.get_ticks_usec()`) y aplica `Engine.time_scale` para controlar la velocidad de simulación (`0.25×`, `0.5×`, `1×`).
