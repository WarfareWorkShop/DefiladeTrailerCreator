# Defilade Trailer Creator — Development Roadmap

## Reconciliation with the original roadmap

- **0.1.0 (Completed — `6f04176`)**: Bilingual alpha prototype with manual editor, 1–12 shot sequence, AI agent local mailbox, opt-in test stills, and initial QA suite.
- **0.2.0 (Completed in Godot `4.4.1` simulation — pending live battle validation)**:
  - **P0**: Windows PowerShell 5.1 compatibility in `qa/Test.ps1` and `Director.ps1`, lifecycle null guards in `main.gd`/`bridge.gd`/`director.gd`, `float(rate) in RATES`, final-frame yaw snap fix, and pre-cut recovery origin fix.
  - **P1**: Smooth turn tracking, ridge sightline framing, lost-subject recovery (`Recover`/`Hold`/`Stop`), `Wide` framing preservation when cycling units, `pull` + `fov_end` + `orbit_dir` + `easing`, stale `request.json` cleanup, `114`/`119` QA suite, privacy/integrity CI, and English continuity docs.

## Upcoming milestones

| Priority | Milestone | Task | Acceptance criteria | Status |
| --- | --- | --- | --- | --- |
| P0 | 0.2.x | Live Defilade `0.1.283` + DefiladeSE `1.3.2` validation | Complete [TEST_PLAN.md](TEST_PLAN.md) with no OOM, errors, or state leaks on exit. | `PENDING_ENV` |
| P1 | 0.2.x | Manual JSON save/load from panel | Import/export sequences without requiring `Director.ps1`. | `PLANNED` |
| P1 | 0.2.x | Building/prop occlusion raycast (safe opt-in) | Prevent clipping against structures with negligible frame cost. | `PLANNED` |
| P2 | 0.3 | Local capture & FFmpeg MP4 export pipeline | Optional FFmpeg/NVENC integration with safe Unicode paths and non-blocking capture. | `PLANNED` |
| P2 | 0.3 | Audio markers and sync | Support original music/radio cues without mandatory external services. | `PLANNED` |
| P3 | 0.4 | Keyframes and splines (Catmull-Rom / Bézier) | Continuous camera paths with per-keyframe speed and FOV. | `PLANNED` |
| P3 | 0.5 | Battle-event director | Cut/react to firing, destruction, arrivals, and flyovers with hysteresis. | `PLANNED` |
