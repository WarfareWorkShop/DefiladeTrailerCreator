# Defilade Trailer Creator — Handoff (`0.3.0`)

Continuity document for any contributor or agent resuming work on this repository.

## Current state

- **Active branch**: `main` (release `v0.3.0`).
- **Mod version**: `0.3.0`.
- **Documentation policy**: All GitHub repository docs and release notes are **English only**. The mod interface (`locales.json`, panel, CLI messages) remains bilingual **EN/ES**.
- **Privacy & integrity CI**: `.github/workflows/ci.yml` runs `python3 qa/check_repo.py` on every push and pull request.
- **Last completed task**: `0.3.x` P1 features implemented (manual JSON save/load from panel + opt-in F9 building/prop occlusion raycast), QA expanded and passing in Godot `4.4.1`, and `0.3.0` repository docs cleaned to English-only.

## Exact commands

```powershell
git status
python -B qa/check_repo.py
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe' -Background .\docs\manual.jpg -Ffmpeg 'C:\Tools\ffmpeg.exe' -NoCopyDocs
```

## Latest verified results

- **Headless `0.3.0` + P1 features**: `QA 154 checks, failures=0, DTC PASS`, `PERF tick_us=21.0`, exit `0`.
- **Graphical `0.3.0` + P1 features**: `QA 165 checks, failures=0, DTC PASS`, `PERF tick_us=24.3`, exit `0` (`strip` size `546×196 px`, all 4 resolutions EN/ES OK).
- **Prior FFmpeg/`ffprobe` E2E (`0.3.0`)**: `EXPORT_QA=PASS` (`h264` + `aac`, `1280×720`, music + cue, Unicode output).
- **Not yet run**: Live skirmish validation in **Defilade `0.1.283` + DefiladeSE `1.3.2`**.

## Guardrails

- Keep `AGENTS.md` and `mods/defilade_trailer_creator/AGENTS.md` byte-for-byte identical.
- Keep `docs/CREDITS.txt` and `mods/defilade_trailer_creator/CREDITS.txt` byte-for-byte identical.
- Keep `locales.json` `en` and `es` keys strictly matched.
- Never commit local paths, private IPs, personal machine details, or secrets (`qa/check_repo.py` enforces this).

## Next concrete action

1. Validate `0.3.0` in a live **Defilade + DefiladeSE** skirmish using [TEST_PLAN.md](TEST_PLAN.md).
2. Begin milestone `0.4` (free camera keyframes and Catmull-Rom / Bézier splines).
