# Defilade Trailer Creator — Decisions Log

## ADR-001 — Keep `main` clean and isolate development on feature branches
- **Date**: 2026-12-31
- **Context**: Repository started from clean `0.1.0` baseline (`6f04176`).
- **Decision**: Develop milestones on local feature branches and keep local recovery snapshots under gitignored `local/`.
- **Consequences**: Reversible changes and traceable releases.

## ADR-002 — Isolated Godot `4.4.1` runner for automated QA
- **Date**: 2026-12-31
- **Context**: Automated validation uses an isolated local Godot `4.4.1` binary with zero global installations.
- **Decision**: Store local QA binaries under gitignored `local/tools/`.
- **Consequences**: Reproducible headless and graphical QA; live Defilade `4.7.1` / `0.1.283` testing remains explicitly tracked as pending.

## ADR-003 — Native Windows PowerShell `5.1` compatibility in `qa/Test.ps1` and `Director.ps1`
- **Date**: 2026-12-31
- **Context**: Support Windows PowerShell `5.1` natively without requiring PowerShell `7.4+`. `Start-Process -Environment` failed and `$run.ExitCode` returned `$null`.
- **Decision**: Temporarily isolate `APPDATA`/`LOCALAPPDATA` in `try/finally`, cache `$null = $run.Handle`, enforce `[object[]]$shotsArray = @($data.shots)` while preserving `-isnot [array]` rejection, and add `[switch]$NoCopyDocs`.
- **Consequences**: Scripts run cleanly on both Windows PowerShell `5.1` and PowerShell `7.4+`.

## ADR-004 — Exponential smoothing and discrete ridge avoidance in `rig.gd`
- **Date**: 2026-12-31
- **Context**: Milestone `0.2` requires smooth turn tracking and slope-aware framing without extra dependencies or rewriting the rig.
- **Decision**: Apply framerate-independent exponential smoothing (`1 - exp(-k * dt)`), sample `sightline_lift` (`t = 0.25, 0.5, 0.75, 1.0`), and evaluate `best_slope_yaw` only when `base_lift > 0.35`.
- **Consequences**: Low frame cost (`< 40 µs/tick` simulated) and identical framing on flat ground.

## ADR-005 — Configurable lost-subject recovery (`Recover` / `Hold` / `Stop`)
- **Date**: 2026-12-31
- **Context**: Losing a unit mid-take aborted the sequence.
- **Decision**: Add F9 setting `recover_lost` (default `Recover`) to swap smoothly (`0.85 s` glide) to the nearest ally of the same class, fall back to holding the last position when none remain, or abort strictly in `Stop` mode.
- **Consequences**: Backward compatible and resilient for live captures.

## ADR-006 — Expose `pull` in UI and keep `0.2.0` JSON fields optional
- **Date**: 2026-12-31
- **Context**: Added `pull`, `fov_end`, `orbit_dir`, and `easing`.
- **Decision**: Add the `Pull out` / `Alejar` button (verified to keep the `368 × 729 px` card size across all 4 resolutions in EN and ES) and keep all new JSON fields optional with `0.1.0` defaults.
- **Consequences**: 100% compatibility with `0.1.0` JSON plans.

## ADR-007 — English-only repository documentation with bilingual EN/ES mod UI
- **Date**: 2027-01-01
- **Context**: Keep GitHub repository documentation consistent and accessible to international contributors while keeping the in-game plugin accessible in English and Spanish.
- **Decision**: Write all repository `.md` and `.txt` docs and release notes in English only; preserve full EN/ES localization in `locales.json`, mod UI, and CLI messages.
- **Consequences**: Clear separation between developer docs (English) and player UX (EN/ES).
