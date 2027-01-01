# Defilade Trailer Creator — Architecture

## Core modules (`mods/defilade_trailer_creator/`)

| Module | Responsibility | Dependencies |
| --- | --- | --- |
| `mod.json` | Mod metadata (`id`, `version: 0.2.0`, `battle_process: "one"`, `depends: []`). | DefiladeSE |
| `main.gd` | Lifecycle (`_mod_init`, `enter`, `leave`, `ended`, `_mod_unload`), input (`_input`), `_process`, F9 settings (`language`, `recover_lost`), UI and AI bridge orchestration. | `rig.gd`, `director.gd`, `panel.gd`, `bridge.gd`, `locales.json` |
| `rig.gd` | Independent `Camera3D`, exponential turn smoothing, ridge/slope framing (`sightline_lift`, `best_slope_yaw`), ray-free screen-space picking, and nearest-ally lookup (`find_replacement`). | `arena.ground_y`, DefiladeSE API |
| `director.gd` | 1–12 shot sequence, atomic JSON plan validation (`load_plan`), easing curves (`smooth`, `linear`, `ease_in`, `ease_out`), motions (`hold`, `push`, `orbit`, `pull`), `fov_end`, `orbit_dir`, and lost-subject recovery. | `rig.gd`, DefiladeSE API |
| `panel.gd` | `CanvasLayer` UI isolated on layer `1 << 19` (`MASK`), responsive scaling from `1280×720` to `3840×2160`, Manual & AI agent views, 12-shot sequence strip. | `locales.json` |
| `bridge.gd` | Local mailbox under `user://defilade_trailer_creator/` (active only in AI agent mode), 12-byte random session ID, UUID deduplication, atomic write retry/fallback, opt-in `preview.jpg`. | `director.gd`, `host` |
| `Director.ps1` | PowerShell (`5.1+` and `7.4+`) client for external agents. Commands: `help`, `status`, `plan`, `preview`, `play`, `stop`. | `locales.json`, local mailbox |
| `locales.json` | Bilingual `en` / `es` catalog for the in-game UI and CLI messages with strict key parity. | — |

## Data flow and isolation

- **Visual layer**: `panel.gd` tags controls with `visibility_layer = 1 << 19`. During clean view and playback, `canvas_cull_mask` is set to `0` and the cursor is hidden; `leave()` restores original camera, `canvas_cull_mask`, `mouse_mode`, `Engine.time_scale`, and `get_tree().paused`.
- **AI bridge**: strictly local JSON files in `%APPDATA%\Godot\app_userdata\Defilade\defilade_trailer_creator` (`session.json`, `request.json`, `response.json`, plus `preview.jpg` only when test stills are enabled). No network access or telemetry.
- **Time handling**: `main.gd` runs with `PROCESS_MODE_ALWAYS`, tracks real-time `dt` via `Time.get_ticks_usec()`, and sets `Engine.time_scale` to control simulation speed (`0.25×`, `0.5×`, `1×`).
