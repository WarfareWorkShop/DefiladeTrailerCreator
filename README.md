![Defilade Trailer Creator by Warfare WorkShop](docs/Defilade_Trailer_Creator_Banner.png)

# Defilade Trailer Creator

<p align="center"><a href="https://ko-fi.com/X8E02CYVBM"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support Warfare WorkShop on Ko-fi"></a></p>

Direct a cinematic sequence in a local **Defilade** battle. Follow a squad, orbit a tank or fly the camera over a convoy. Build the sequence by hand, ask an external AI agent to plan it, or switch between both workflows.

**0.5.0** · English and Spanish · [Player guide](mods/defilade_trailer_creator/README.md) · [Changelog](CHANGELOG.md) · [Handoff](docs/HANDOFF.md) · [Report an issue](https://github.com/WarfareWorkShop/DefiladeTrailerCreator/issues)

> **Playback advances the live battle.** Replaying a sequence shows what happens next. In `0.3.0`, arm **Rec** to save frame sequences plus NLE cue sheets (`frames.ffconcat`, `take.json`, `markers.csv`, `markers.srt`), then run `Export.ps1` with local FFmpeg to produce an MP4 with optional music and timed audio cues.

## Installation

1. Install [Defilade Script Extender and Mod Menu](https://www.nexusmods.com/defilade/mods/3) by P3LAY. The prototype was tested with DefiladeSE 1.3.2.
2. Close Defilade. [Download the repository](https://github.com/WarfareWorkShop/DefiladeTrailerCreator/archive/refs/heads/main.zip) and extract it.
3. Copy the entire [defilade_trailer_creator](mods/defilade_trailer_creator) folder from inside `mods` to your game's `mods` directory. Check for `Defilade/mods/defilade_trailer_creator/mod.json`.
4. Start a **single-process local skirmish**. Once the battle is running, press **Ctrl + F8**. The editor opens with the battle paused.

Choose **Auto**, **EN** or **ES** in the editor or in the F9 settings. Auto follows the game language and defaults to English. [Spanish Army](https://www.nexusmods.com/defilade/mods/281) is optional.

## Direct your first sequence

![Manual camera controls and shot sequence](docs/manual_en.jpg)

Click a friendly unit or browse infantry, vehicles and helicopters. Choose a framing, movement, speed and duration, then click **Add shot**. Try this 12-second sequence with a squad and a tank.

| Shot | Subject | Framing | Movement | Speed | Duration |
| --- | --- | --- | --- | --- | --- |
| 01 | Infantry | Wide | Push in | 1× | 4 s |
| 02 | Tank | Action | Orbit | 0.5× | 5 s |
| 03 | Tank | Close | Hold | 0.25× | 3 s |

**Hold** follows the subject from a fixed angle with smooth turn tracking. **Push in** moves closer, **Pull out** moves back and **Orbit** arcs around the subject. Speed changes the simulation while duration measures real seconds. Use the F9 **Lost unit** setting (**Recover**, **Hold** or **Stop**) to control what happens if a tracked unit is destroyed.

Select a numbered shot to review it. Use the arrows to reorder shots, **Update** to replace the selected framing and **Delete** to remove a shot. Use the **Path** row (`Catmull`/`Bézier`/`Linear`, **+ Keyframe**, **− Key**, `×`) to record 2–8 camera keyframes along a smooth spline path (world-space for free shots, anchor-relative for tracked units). Use the **Events** row to toggle reactive battle-event cuts (`firing`, `destruction`, `arrival`, `flyover`) or assign a per-shot trigger. Use the bottom row (`‹`, name, `›`, **Save**, **Load**) to save or reload local JSON sequences under `user://defilade_trailer_creator/sequences/`. A sequence holds up to 12 shots of 1–15 seconds each. **Play** hides the interface and pauses the battle when the sequence ends.

| Control | Action |
| --- | --- |
| Ctrl + F8 | Open the editor or restore the original view |
| WASD · Q / E · Shift | Move, change height or move faster. Moving detaches the camera |
| Right drag · Mouse wheel | Rotate or orbit, and zoom |
| Space | Toggle pause in Manual |
| H | Toggle clean view or interrupt playback |
| Esc | Leave the text field, stop playback, restore the panels or exit |

## Optional AI direction

![AI agent brief and test still settings](docs/agent_en.jpg)

> Give me a 12-second teaser. Open with the infantry, orbit the lead tank and finish with a close-up of the turret.

Choose **AI agent**, write a brief and select **Save brief for the agent**. Open the project or installed mod directory in an external agent with PowerShell access. Ask it to follow [AGENTS.md](AGENTS.md) and direct the sequence. Saving a brief does not launch a model.

The agent can read the brief and friendly unit inventory, load a complete [JSON plan](mods/defilade_trailer_creator/example.json), play it and stop it. **Allow test stills** is off by default. When enabled, each preview replaces the previous paused frame. Switch back to **Manual** to close the local mailbox and refine the same sequence.

The mod does not upload files. Check your external agent's data settings before sharing briefs or images. Manual mode works independently of AI software.

## Alpha status and testing

Sequences stay in memory during the current match and can be saved or loaded as JSON files directly from the sequence strip (preserving custom poses and optional audio plans). Replace shots that lose their subject or rely on F9 lost-unit recovery. The camera checks terrain height by default and supports opt-in building/prop occlusion via F9 **Avoid buildings**. Online play is unsupported.

The `0.5.0` build passed **227 graphical checks** and **216 headless checks** in Godot `4.4.1` (Windows PowerShell `5.1+`) with simulated units, including `0.5.0` battle-event direction (`firing`, `destruction`, `arrival`, `flyover` detection, priority queue, cooldowns, hysteresis preemption, per-shot `trigger`, non-destructive reaction overlays, JSON/CLI round-trip), `0.4.0` camera keyframes and splines, background frame capture, NLE/FFmpeg cue sheets (`ffconcat`, `CSV`, `SRT`), audio plan validation, manual JSON save/load, opt-in building/prop occlusion raycast, smooth turn tracking, ridge sightline clearance, lost-unit recovery, and extended JSON plans. The `0.3.0` capture/export pipeline also passed prior real **FFmpeg + `ffprobe`** MP4 export E2E (`h264` + `aac`, mixed music + timed cue, Unicode output filename). **Live battle validation is pending.**

See [QA instructions and results](docs/QA.md), [QA results](docs/QA_RESULTS.md) and [Project state](docs/PROJECT_STATE.md) to reproduce the tests. For bug reports, include game and DefiladeSE versions, active mods, resolution, language, editing mode and steps to reproduce.

## Proposed roadmap

| Milestone | Goal |
| --- | --- |
| 0.2 | Implemented in simulation (pending live battle validation): smooth tracking through turns, slope/ridge framing, lost-subject recovery, pull-out motion and optional `fov_end`/`orbit_dir`/`easing` |
| 0.3 | Released as `v0.3.0` (pending live battle validation): background frame capture, NLE cue sheets (`ffconcat`, `CSV`, `SRT`), audio cue/music sync, `Export.ps1` MP4 export, manual JSON save/load, and opt-in building/prop occlusion |
| 0.4 | Released as `v0.4.0` (pending live battle validation): camera keyframes (`2–8` per shot) and splines (`Catmull-Rom`, `Bézier`, `Linear`) with per-keyframe speed and FOV |
| 0.5 | Merged on `main` (pending release & live battle validation): battle-event director coordinating cuts and reactive overlays for firing, destruction, arrivals, and flyovers with hysteresis |

Priorities may change with testing and community feedback. No release dates are confirmed.

## Credits and license

Created by **Warfare WorkShop** from the camera experiments behind the [Spanish Army trailer](https://www.youtube.com/watch?v=Iu7ik0aOFvY). Special thanks to **P3LAY** for creating DefiladeSE and sharing it with the community. [Full credits](docs/CREDITS.txt).

The project code is available under the [MIT License](LICENSE).

## Support Warfare WorkShop

If you find this project useful, consider buying me a coffee on Ko-fi. Your support helps me spend more time on development and testing.

<p align="center"><a href="https://ko-fi.com/X8E02CYVBM"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support Warfare WorkShop on Ko-fi"></a></p>
