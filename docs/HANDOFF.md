# Defilade Trailer Creator — Handoff (`0.4.0`)

Continuity document for any contributor or agent resuming work on this repository.

## Current state

- **Active branch**: `main` (release `v0.4.0`).
- **Mod version**: `0.4.0`.
- **Documentation policy**: All GitHub repository docs and release notes are **English only**. The mod interface (`locales.json`, panel, CLI messages) remains bilingual **EN/ES**.
- **Privacy & integrity CI**: `.github/workflows/ci.yml` runs `python3 qa/check_repo.py` on every push and pull request.
- **Last completed task**: `0.4.0` camera keyframes & splines implemented (`spline.gd`, `rig.gd`, `director.gd`, `recorder.gd`, `panel.gd`, `main.gd`, `locales.json`, `AGENTS.md`, QA suite, and docs), verified in Godot `4.4.1`.

## Exact commands

```powershell
git status
python -B qa/check_repo.py
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe' -Background .\docs\manual.jpg -Ffmpeg 'C:\Tools\ffmpeg.exe' -NoCopyDocs
```

## Latest verified results

- **Headless `0.4.0` (keyframes & splines)**: `QA 186 checks, failures=0, DTC PASS`, `PERF tick_us=42.7`, `PERF_SPLINE tick_us=107.4`, exit `0`.
- **Graphical `0.4.0` (keyframes & splines)**: `QA 197 checks, failures=0, DTC PASS`, `PERF tick_us=32.0`, `PERF_SPLINE tick_us=69.4`, exit `0` (`strip` size `546×238 px`, `left` size `368×729 px`, all 4 resolutions EN/ES OK).
- **Prior FFmpeg/`ffprobe` E2E (`0.3.0`)**: `EXPORT_QA=PASS` (`h264` + `aac`, `1280×720`, music + cue, Unicode output).
- **Not yet run**: Live skirmish validation in **Defilade `0.1.283` + DefiladeSE `1.3.2`**.

## Guardrails

- Keep `AGENTS.md` and `mods/defilade_trailer_creator/AGENTS.md` byte-for-byte identical.
- Keep `docs/CREDITS.txt` and `mods/defilade_trailer_creator/CREDITS.txt` byte-for-byte identical.
- Keep `locales.json` `en` and `es` keys strictly matched.
- Never commit local paths, private IPs, personal machine details, or secrets (`qa/check_repo.py` enforces this).

## Next concrete action

1. Validate `0.4.0` in a live **Defilade + DefiladeSE** skirmish using [TEST_PLAN.md](TEST_PLAN.md).
2. Begin milestone `0.5` (battle-event director).
