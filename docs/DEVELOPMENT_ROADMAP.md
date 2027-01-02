# Defilade Trailer Creator — Development Roadmap

## Completed milestones

- **0.1.0 (`6f04176`)**: Bilingual alpha prototype with manual editor, 1–12 shot sequence, AI agent local mailbox, opt-in test stills, and initial QA suite.
- **0.2.0 (`v0.2.0`)**: Smooth turn tracking, slope/ridge framing, lost-subject recovery (`Recover`/`Hold`/`Stop`), `pull` + `fov_end` + `orbit_dir` + `easing`, Windows PowerShell 5.1+ compatibility, lifecycle/mailbox hardening, privacy/integrity CI, and English docs.
- **0.3.0 (`v0.3.0`, pending live battle test)**: Async frame capture (`recorder.gd`), NLE cue sheets (`ffconcat`/`CSV`/`SRT`/`take.json`), optional `audio` plan, `● Rec` toggle, `record` & `export` commands, FFmpeg/`ffprobe` MP4 exporter (`Export.ps1`), manual JSON save/load from the sequence strip, and opt-in building/prop occlusion raycast (`avoid_occlusion`).
- **0.4.0 (`v0.4.0`, pending live battle test)**: Camera keyframes (`2–8` per shot) and splines (`spline.gd`: centripetal Catmull-Rom, cubic Bézier with auto/explicit handles, and linear) with per-keyframe FOV/speed ramps, tracked-unit anchor-relative paths, sequence-strip editor controls, and JSON round-trip support.
- **0.5.0 (`main`, pending release & live battle test)**: Battle-event director (`events.gd`) detecting `firing`, `destruction`, `arrival`, and `flyover` deltas with priority queue, cooldowns, TTL expiry, hysteresis preemption, per-shot `trigger`, non-destructive reaction overlays, F9 settings, and JSON/CLI round-trip.

## Upcoming milestones

| Priority | Milestone | Task | Acceptance criteria | Status |
| --- | --- | --- | --- | --- |
| P0 | 0.3.x | Live Defilade `0.1.283` + DefiladeSE `1.3.2` validation | Complete [TEST_PLAN.md](TEST_PLAN.md) with no OOM, errors, or state leaks on exit. | `PENDING_ENV` |
| P1 | 0.3.x | Manual JSON save/load from panel | Import/export sequences without requiring `Director.ps1`. | `VERIFIED_SIM` |
| P1 | 0.3.x | Building/prop occlusion raycast (safe opt-in) | Prevent clipping against structures with negligible frame cost. | `VERIFIED_SIM` |
| P2 | 0.3 | Local capture & FFmpeg MP4 export pipeline | `recorder.gd` + `Export.ps1` + `ffprobe` E2E verified in simulation. | `VERIFIED_SIM` |
| P2 | 0.3 | Audio markers and sync | Optional `audio` block, `markers.csv`, `markers.srt`, and `adelay`/`afade`/`amix`. | `VERIFIED_SIM` |
| P3 | 0.4 | Keyframes and splines (Catmull-Rom / Bézier) | Continuous camera paths with per-keyframe speed and FOV. | `VERIFIED_SIM` |
| P3 | 0.5 | Battle-event director | Cut/react to firing, destruction, arrivals, and flyovers with hysteresis. | `VERIFIED_SIM` |
