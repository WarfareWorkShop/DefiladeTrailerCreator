# Defilade Trailer Creator — Architecture

## Core modules (`mods/defilade_trailer_creator/`)

| Module | Responsibility | Dependencies |
| --- | --- | --- |
| `mod.json` | Mod metadata (`id`, `version: 0.3.0`, `battle_process: "one"`, `depends: []`). | DefiladeSE |
| `main.gd` | Lifecycle (`_mod_init`, `enter`, `leave`, `ended`, `_mod_unload`), input (`_input`), `_process`, F9 settings (`language`, `recover_lost`, `avoid_occlusion`, `capture_fps`, `capture_height`, `capture_format`), UI, capture, and AI bridge orchestration. | `rig.gd`, `director.gd`, `panel.gd`, `bridge.gd`, `recorder.gd`, `locales.json` |
| `rig.gd` | Independent `Camera3D`, exponential turn smoothing, ridge/slope framing (`sightline_lift`, `best_slope_yaw`), opt-in building/prop occlusion raycast (`occlusion_distance`), screen-space picking, and nearest-ally lookup (`find_replacement`). | `arena.ground_y`, `PhysicsDirectSpaceState3D`, DefiladeSE API |
| `director.gd` | 1–12 shot sequence, atomic JSON plan & optional `audio` plan validation, manual sequence save/load (`user://defilade_trailer_creator/sequences/*.json`), easing curves, motions (`hold`, `push`, `orbit`, `pull`), `fov_end`, `orbit_dir`, and lost-subject recovery. | `rig.gd`, DefiladeSE API |
| `recorder.gd` | Asynchronous viewport frame capture (`Thread`/`Mutex`/`Semaphore`, bounded queue), even-dimension scaling, and `frames.ffconcat`/`take.json`/`markers.csv`/`markers.srt` writer. | `director.gd`, viewport |
| `panel.gd` | `CanvasLayer` UI isolated on layer `1 << 19` (`MASK`), responsive scaling from `1280×720` to `3840×2160`, Manual & AI agent views, 12-shot strip with `● Rec` toggle and inline save/load row (`‹`, name input, `›`, `Save`, `Load`). | `locales.json` |
| `bridge.gd` | Local mailbox under `user://defilade_trailer_creator/` (active only in AI agent mode), 12-byte random session ID, UUID deduplication, atomic write retry/fallback, opt-in `preview.jpg`, `record` op. | `director.gd`, `host` |
| `Director.ps1` | PowerShell (`5.1+` and `7.4+`) client for external agents. Commands: `help`, `status`, `plan`, `preview`, `play`, `record`, `stop`, `export`. | `locales.json`, `Export.ps1`, local mailbox |
| `Export.ps1` | Local FFmpeg MP4 exporter (`libx264`, `h264_nvenc` fallback, `libopenh264`, `mpeg4`), music/cue mixing (`adelay`/`afade`/`amix`), overwrite protection, and `ffprobe` validation. | FFmpeg / `ffprobe` (optional) |
| `locales.json` | Bilingual `en` / `es` catalog for the in-game UI and CLI messages with strict key parity. | — |
