# Defilade Trailer Creator — Compatibility Matrix

| Componente / Mod | Versión referencia | Estado | Notas |
| --- | --- | --- | --- |
| Defilade | `0.1.283` (referencia histórica en `docs/smoke-test.txt`) | `PENDING_LIVE_TEST` | Pendiente de validación en partida real. Prueba histórica agotó RAM en `mud_walls.gd` con otra instancia abierta. |
| DefiladeSE | `1.3.2` (referencia histórica) | `PENDING_LIVE_TEST` | API obligatoria (`_mod_init`, `register_setting`, `get_soldiers`, `get_vehicles`, `get_player_team`, `get_game_language`). |
| Godot (Defilade build) | `4.7.1-stable (defilade_mt9g)` | `VERIFIED_UPSTREAM_0.1.0` | Validado por el autor en `0.1.0` (65 gráficos / 60 headless). |
| Godot (QA local) | `4.4.1-stable.official.49a5bc7b6` | `VERIFIED_0.2.0` | Validado en `0.2.0`: 98 gráficos / 93 headless, 0 errores. |
| Spanish Army | `1.2.13` (opcional) | `OPTIONAL_COMPATIBLE` | Sin dependencia dura (`depends: []`). Usa metas opcionales `es_unit_id`, `unit_id`, `display_name` con respaldo a `node.name`. |
| Call to Defilade (CTD) / ES+ / otros mods de facción | No verificados | `UNTESTED` | No hay dependencias de facción; filtran por `team == api.get_player_team()` y propiedades `heli`/`dead`/`hp`. |
| Windows PowerShell | `5.1.26100.9836` | `VERIFIED_0.2.0` | `qa/Test.ps1` y `Director.ps1` probados en PS 5.1 (requiere `-ExecutionPolicy Bypass` si no está firmado). |
| PowerShell | `7.4+` | `COMPATIBLE_UNVERIFIED_LOCALLY` | Sintaxis compatible mantenida (verificada en Windows PowerShell 5.1). |
| FFmpeg | `8.1.2` (WinGet) | `DETECTED_NOT_INTEGRATED` | Disponible para el futuro hito `0.3`. |
| Multijugador online / split-process | — | `DISABLED_BY_DESIGN` | Bloqueado explícitamente por `battle_process: "one"` y `blocked()` en `main.gd`. |
