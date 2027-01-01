# Defilade Trailer Creator — Handoff (`0.2.0`)

Continuity document for any contributor or agent resuming work on this repository.

## Current state

- **Active branch**: `main` (tagged `v0.2.0`, GitHub Release published with `Defilade_Trailer_Creator_0.2.0.zip` and `.sha256`).
- **Mod version**: `0.2.0`.
- **Documentation policy**: All GitHub repository docs and release notes are **English only**. The mod interface (`locales.json`, panel, CLI messages) remains bilingual **EN/ES**.
- **Privacy & integrity CI**: `.github/workflows/ci.yml` runs `python3 qa/check_repo.py` on every push and pull request.
- **Last completed milestone**: `0.2.0` validated (`114` headless / `119` graphical checks, extracted ZIP E2E verified), sanitized, released on GitHub, and converted to English-only docs.

## Exact commands

### Git
```powershell
git status
git log --oneline -n 5
```

### Privacy & integrity CI check
```powershell
python -B qa/check_repo.py
```

### QA suite (Windows PowerShell `5.1+` or `7.4+`)
```powershell
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe' -Background .\docs\manual.jpg -NoCopyDocs
```

## Latest verified results

- **Headless `0.2.0` (pre-release)**: `QA 114 checks, failures=0, DTC PASS`, `PERF tick_us=27.8`, exit `0` (`12 468 ms`).
- **Graphical `0.2.0` (pre-release, OpenGL Compatibility)**: `QA 119 checks, failures=0, DTC PASS`, `PERF tick_us=29.8`, exit `0` (`15 583 ms`).
- **Not yet run**: Live skirmish validation in **Defilade `0.1.283` + DefiladeSE `1.3.2`**.

## Guardrails

- Do not overwrite `docs/manual.jpg`, `docs/manual_en.jpg`, `docs/agent.jpg`, or `docs/agent_en.jpg` with frames that already contain baked-in UI (use `-NoCopyDocs` unless supplying a clean game frame).
- Keep `AGENTS.md` and `mods/defilade_trailer_creator/AGENTS.md` byte-for-byte identical.
- Keep `docs/CREDITS.txt` and `mods/defilade_trailer_creator/CREDITS.txt` byte-for-byte identical.
- Keep `locales.json` `en` and `es` keys strictly matched.
- Never commit local paths, private IPs, personal machine details, or secrets (`qa/check_repo.py` enforces this).

## Next concrete action

1. In a local **Defilade + DefiladeSE** installation, copy `mods/defilade_trailer_creator` into `Defilade/mods/` and execute the live checklist in [TEST_PLAN.md](TEST_PLAN.md).
2. Refresh `docs/*.jpg` from a clean live game frame after validation.
3. Merge/publish milestone `0.3.0` (`dev/0.3.0-capture-export`: async frame capture, cue sheets, audio plan, and FFmpeg MP4 export) once reviewed.
