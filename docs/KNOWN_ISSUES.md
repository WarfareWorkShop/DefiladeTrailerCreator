# Defilade Trailer Creator — Known Issues

| ID | Severity | Description | Status |
| --- | --- | --- | --- |
| KI-01 | High | Live skirmish validation in **Defilade `0.1.283` + DefiladeSE `1.3.2`** is pending (historical log in `docs/smoke-test.txt` hit OOM in `mud_walls.gd` with another instance running). | Open (pending live test) |
| KI-02 | Medium | Opt-in building/prop occlusion raycast (`avoid_occlusion` in F9, default `Off`) is verified on synthetic `StaticBody3D`/`CharacterBody3D` colliders; live Defilade map collider verification is pending. | Open (pending live test) |
| KI-03 | Medium | In-UI manual JSON save/load is implemented in `0.3.0` (`user://defilade_trailer_creator/sequences/*.json`). | Resolved (`0.3.0`) |
| KI-04 | Medium | No battle rewind by design; playback advances the live battle. `0.3.0` adds background frame capture, NLE cue sheets, and local FFmpeg MP4 export (`Export.ps1`). | By design |
| KI-05 | Low | On Windows PowerShell `5.1`, unsigned `.ps1` scripts require `-ExecutionPolicy Bypass` when the local policy is `RemoteSigned`/`AllSigned`. | Documented |
| KI-06 | Low | `docs/manual.jpg`, `docs/manual_en.jpg`, `docs/agent.jpg`, and `docs/agent_en.jpg` keep the `0.1.0` Spanish Army frames until refreshed from a clean live game frame. | Intentional |
