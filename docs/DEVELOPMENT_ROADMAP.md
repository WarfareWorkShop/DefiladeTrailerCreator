# Defilade Trailer Creator — Development Roadmap

## Completed milestones

- **0.1.0 (`6f04176`)**: Bilingual alpha prototype with manual editor, 1–12 shot sequence, AI agent local mailbox, opt-in test stills, and initial QA suite.
- **0.2.0 (`v0.2.0`)**: Smooth turn tracking, slope/ridge framing, lost-subject recovery (`Recover`/`Hold`/`Stop`), `pull` + `fov_end` + `orbit_dir` + `easing`, Windows PowerShell 5.1+ compatibility, lifecycle/mailbox hardening, privacy/integrity CI, and English docs.
- **0.3.0 (`dev/0.3.0-capture-export`, pending merge & live battle test)**: Async frame capture (`recorder.gd`), NLE cue sheets (`ffconcat`/`CSV`/`SRT`/`take.json`), optional `audio` plan, `● Rec` toggle, `record` & `export` commands, and FFmpeg/`ffprobe` MP4 exporter (`Export.ps1`).

## Upcoming milestones

| Priority | Milestone | Task | Acceptance criteria | Status |
| --- | --- | --- | --- | --- |
| P0 | 0.3.x | Live Defilade `0.1.283` + DefiladeSE `1.3.2` validation | Complete [TEST_PLAN.md](TEST_PLAN.md) with no OOM, errors, or state leaks on exit. | `PENDING_ENV` |
| P1 | 0.3.x | Manual JSON save/load from panel | Import/export sequences without requiring `Director.ps1`. | `PLANNED` |
| P1 | 0.3.x | Building/prop occlusion raycast (safe opt-in) | Prevent clipping against structures with negligible frame cost. | `PLANNED` |
| P2 | 0.3 | Local capture & FFmpeg MP4 export pipeline | `recorder.gd` + `Export.ps1` + `ffprobe` E2E verified in simulation. | `VERIFIED_SIM` |
| P2 | 0.3 | Audio markers and sync | Optional `audio` block, `markers.csv`, `markers.srt`, and `adelay`/`afade`/`amix`. | `VERIFIED_SIM` |
| P3 | 0.4 | Keyframes and splines (Catmull-Rom / Bézier) | Continuous camera paths with per-keyframe speed and FOV. | `PLANNED` |
| P3 | 0.5 | Battle-event director | Cut/react to firing, destruction, arrivals, and flyovers with hysteresis. | `PLANNED` |
