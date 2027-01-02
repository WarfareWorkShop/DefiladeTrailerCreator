# Defilade Trailer Creator — Compatibility Matrix

| Component / Mod | Reference version | Status | Notes |
| --- | --- | --- | --- |
| Defilade | `0.1.283` (historical ref in `docs/smoke-test.txt`) | `PENDING_LIVE_TEST` | Pending live skirmish validation. Prior test hit OOM in `mud_walls.gd` with another instance running. |
| DefiladeSE | `1.3.2` (historical ref) | `PENDING_LIVE_TEST` | Required API (`_mod_init`, `register_setting`, `get_soldiers`, `get_vehicles`, `get_player_team`, `get_game_language`). |
| Godot (Defilade build) | `4.7.1-stable (defilade_mt9g)` | `VERIFIED_UPSTREAM_0.1.0` | Verified upstream in `0.1.0` (65 graphical / 60 headless). |
| Godot (QA runner) | `4.4.1-stable` | `VERIFIED_0.5.0` | Verified in `0.5.0`: 227 graphical / 216 headless, 0 errors. |
| Spanish Army | `1.2.13` (optional) | `OPTIONAL_COMPATIBLE` | No hard dependency (`depends: []`). Reads optional `es_unit_id`, `unit_id`, `display_name` metadata with fallback to `node.name`. |
| Call to Defilade (CTD) / ES+ / other factions | Unverified | `UNTESTED` | Faction-agnostic; filters by `team == api.get_player_team()` and `heli`/`dead`/`hp`. |
| Windows PowerShell | `5.1` | `VERIFIED_0.5.0` | `qa/Test.ps1`, `Director.ps1`, and `Export.ps1` verified (unsigned scripts require `-ExecutionPolicy Bypass`). |
| PowerShell | `7.4+` | `COMPATIBLE_UNVERIFIED` | Compatible syntax preserved (verified on Windows PowerShell `5.1`). |
| FFmpeg | Optional external CLI | `VERIFIED_E2E_0.3.0` | `Export.ps1` + `ffprobe` verified E2E in `0.3.0` (`h264` + `aac`, music + cue, Unicode output). |
| Online MP / split-process | — | `DISABLED_BY_DESIGN` | Explicitly blocked via `battle_process: "one"` and `blocked()` in `main.gd`. |
