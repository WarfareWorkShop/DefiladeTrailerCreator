# Defilade Trailer Creator · QA · 0.3.0

Version `0.3.0` passed **165 graphical checks** and **154 headless checks** in Godot `4.4.1` (Windows PowerShell `5.1`, simulated API and units) with zero failures and zero stderr errors, plus prior real **FFmpeg + `ffprobe`** MP4 export verification (`EXPORT_QA=PASS`). Earlier `0.2.0` passed 119 graphical and 114 headless checks. Detailed logs and micro-benchmarks are recorded in [QA_RESULTS.md](QA_RESULTS.md) and [PERFORMANCE_BASELINE.md](PERFORMANCE_BASELINE.md).

The `0.3.0` suite adds audio plan validation and atomic rejection, `recorder.gd` headless denial, `frames.ffconcat`/`take.json`/`markers.csv`/`markers.srt` cue-sheet verification, graphical `● Rec` click toggle and real background `Thread`/`Semaphore` capture, manual JSON save/load (Unicode filenames, custom poses, audio plan preservation, unit reassignment/fallback, atomic rejection, focus/WASD guard), opt-in building/prop occlusion raycast (wall hit, subject self-ignore, non-structure pass-through, smooth ease-out), and end-to-end FFmpeg MP4 export (`h264` + `aac`, mixed music + delayed cue, Unicode filename, overwrite refusal, and missing-FFmpeg error handling). All layouts are checked in both EN and ES across `1280 × 720`, `1920 × 1080`, `2560 × 1080`, and `3840 × 2160`.

Run the commands below from the project root using **Windows PowerShell 5.1+** or **PowerShell 7.4+**. Pass `-NoCopyDocs` when using an existing preview image as background so the repository screenshots in `docs/` are preserved.

**Live match validation is pending.** In an earlier test, DefiladeSE `1.3.2` loaded the `0.1.0` prototype alongside Spanish Army `1.2.13` in a separate copy of Defilade `0.1.283`. The game ran out of memory while building the map in `mud_walls.gd`, before the editor opened. Another instance was running. See [smoke-test.txt](smoke-test.txt).

## Commands

```powershell
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe' -Background 'C:\Media\frame.jpg' -Ffmpeg 'C:\Tools\ffmpeg.exe' -NoCopyDocs
```
