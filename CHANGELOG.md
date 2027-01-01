# Changelog

## 0.3.0 — 2027-01-01 (dev/0.3.0-capture-export)

### Añadido
- **Captura asíncrona de fotogramas (`recorder.gd`)**: cola acotada (`MAX_QUEUE = 8`) con hilo en segundo plano (`Thread` + `Mutex` + `Semaphore`), ajustes F9 (`capture_fps`: `24/30/60`, `capture_height`: `Source/1080p/720p`, `capture_format`: `JPG/PNG`) y escalado con dimensiones pares.
- **Hojas de montaje y sincronización de audio**: cada toma genera `frames.ffconcat` (con fotograma final repetido según especificación FFmpeg), `take.json`, `markers.csv` (RFC 4180) y `markers.srt`.
- **Plan de audio opcional retrocompatible (`director.gd`)**: soporte de bloque `audio` (`music`, `music_volume`, `music_offset`, `fade_in`, `fade_out` y hasta 32 `cues` temporizados) con validación atómica.
- **Exportación local MP4 con FFmpeg (`Export.ps1`)**: detección automática de codificador (`libx264`, `h264_nvenc`, `libopenh264`, `mpeg4`) con respaldo por software si falla NVENC, resoluciones `source`/`720p`/`1080p`/`1440p`/`4k`, mezcla de música y cues con `adelay`/`afade`/`amix`, protección contra sobrescritura (`-Force`), rutas Unicode con espacios y verificación automática con `ffprobe`.
- **Integración UI y agente**: botón `● Rec` / `● Grabar` en la tira de secuencia, operaciones `record` y `export` en `Director.ps1` / `bridge.gd`, nuevos metadatos en `response.json` (`recording`, `has_audio`, `last_take`).
- **QA ampliada a `128` checks headless y `139` checks gráficos** más prueba E2E real con Godot `4.4.1`, FFmpeg y `ffprobe` (`h264` + `aac`, música + cue retardado, ruta Unicode).

### Corregido
- Sustitución de especificador no soportado `%.2gx` por `String.num(..., 2)` en `recorder.gd`.
- `director.load_plan()` ahora reinicia `playing = false` y `recoveries = 0` al cargar una nueva secuencia.
- Añadido `'720p'` a `ValidateSet` de `-Resolution` en `Export.ps1`.

### Notas de validación
- Verificado en Godot `4.4.1` (API y unidades simuladas) y FFmpeg/`ffprobe` reales: `128/128` headless, `139/139` gráficos y `EXPORT_QA=PASS`, `0` errores.
- **Pendiente**: validación en partida real dentro de **Defilade + DefiladeSE**.

## 0.3.0 — 2027-01-01 (`dev/0.3.0-capture-export`)

### Added
- **Asynchronous frame capture (`recorder.gd`)**: bounded queue (`MAX_QUEUE = 8`) with background worker thread (`Thread` + `Mutex` + `Semaphore`), F9 settings (`capture_fps`: `24/30/60`, `capture_height`: `Source/1080p/720p`, `capture_format`: `JPG/PNG`), and even-dimension scaling.
- **NLE cue sheets and audio sync**: each recorded take writes `frames.ffconcat` (repeating the final frame per FFmpeg concat specification), `take.json`, `markers.csv` (RFC 4180), and `markers.srt`.
- **Optional backward-compatible audio plan (`director.gd`)**: atomic validation of top-level `audio` (`music`, `music_volume`, `music_offset`, `fade_in`, `fade_out`, and up to 32 timed `cues`).
- **Local FFmpeg MP4 export (`Export.ps1`)**: auto-detects `libx264`, `h264_nvenc` (with automatic software fallback), `libopenh264`, and `mpeg4`; supports `source`/`720p`/`1080p`/`1440p`/`4k`, mixes music and delayed cues (`adelay`/`afade`/`amix`), refuses overwrites unless `-Force` is passed, handles Unicode paths with spaces, and verifies outputs via `ffprobe`.
- **UI & AI bridge integration**: `● Rec` / `● Grabar` toggle in the sequence strip (bilingual EN/ES mod UI), `record` and `export` commands in `Director.ps1` / `bridge.gd`, and `response.json` metadata (`recording`, `has_audio`, `last_take`).
- **Expanded QA suite**: `128` headless checks and `139` graphical checks plus real FFmpeg/`ffprobe` E2E MP4 export verification (`h264` + `aac`, mixed music + delayed cue, Unicode output filename).

### Fixed
- Replaced unsupported GDScript format specifier `%.2gx` with `String.num(..., 2)` in `recorder.gd`.
- Reset `playing = false` and `recoveries = 0` inside `director.load_plan()`.
- Added `'720p'` to `-Resolution` `ValidateSet` in `Export.ps1`.

### Validation notes
- Verified in Godot `4.4.1` (simulated API and units) with real FFmpeg/`ffprobe`: `128/128` headless, `139/139` graphical, and `EXPORT_QA=PASS`, `0` stderr errors.
- **Pending**: live skirmish validation in **Defilade + DefiladeSE**.

## 0.2.0 — 2026-12-31 (`v0.2.0`)

### Added
- Smooth framerate-independent turn tracking (`rig.gd`), slope/ridge sightline framing (`sightline_lift`, `best_slope_yaw`), configurable lost-subject recovery (`Recover`/`Hold`/`Stop` in F9), `pull` motion, optional `fov_end`/`orbit_dir`/`easing` JSON fields, Windows PowerShell 5.1+ compatibility, lifecycle/mailbox hardening, privacy/integrity CI, and English continuity docs.

## 0.1.0 — 2026-12-30 (`6f04176`)

- Initial alpha release: manual editor and AI agent mode with local mailbox, bilingual EN/ES mod UI (`Auto`/`EN`/`ES`), up to 12 shots, `0.25×`/`0.5×`/`1×` simulation speeds, opt-in test stills, and initial QA suite (60 headless / 65 graphical checks in Godot `4.7.1`).
