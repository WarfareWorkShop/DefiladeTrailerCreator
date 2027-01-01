# Defilade Trailer Creator — Known Issues

| ID | Severity | Description | Status |
| --- | --- | --- | --- |
| KI-01 | High | Live skirmish validation in **Defilade `0.1.283` + DefiladeSE `1.3.2`** is pending (historical log in `docs/smoke-test.txt` hit OOM in `mud_walls.gd` with another instance running). | Open (pending live test) |
| KI-02 | Medium | Camera checks terrain height (`ground_y`) and ridge sightlines between focus and lens, but **does not detect buildings or walls**. | Open (roadmap) |
| KI-03 | Medium | No in-UI manual project save/load yet (sequences live in match memory or JSON via `Director.ps1`). | Open (roadmap) |
| KI-04 | Medium | No battle rewind or integrated MP4/audio export in `0.2.0`. Playback advances the live battle. | By design in `0.2.0` (roadmap `0.3`) |
| KI-05 | Low | On Windows PowerShell `5.1`, unsigned `.ps1` scripts require `-ExecutionPolicy Bypass` when the local policy is `RemoteSigned`/`AllSigned`. | Documented |
| KI-06 | Low | `docs/manual.jpg`, `docs/manual_en.jpg`, `docs/agent.jpg`, and `docs/agent_en.jpg` keep the `0.1.0` Spanish Army frames until refreshed from a clean live game frame. | Intentional |
