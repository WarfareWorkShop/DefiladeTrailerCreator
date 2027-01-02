# Defilade Trailer Creator · 0.5.0

A Warfare WorkShop toolkit for directing and capturing cinematic shots in local **Defilade** skirmishes. Compose a sequence manually, ask an external AI agent to direct it, or combine both workflows. The in-game interface supports **English** and **Spanish** (`Auto`, `EN`, `ES`).

## Your first shot

1. Close the game and install DefiladeSE. Extract the mod ZIP into the Defilade root folder. Verify that `mods/defilade_trailer_creator/mod.json` exists. Use single-process mode for local matches. Spanish Army is optional.
2. During a running battle, press **Ctrl + F8** to open the editor and pause. Under **Language**, select **Auto**, **EN** or **ES**. Auto follows the game language and falls back to English. Your selection is saved in F9. Switching languages keeps your sequence, draft and agent connection.
3. In **Manual**, click a friendly unit or use the categories and arrows. Choose Wide, Action or Close. Combine the framing with Hold, Push in, Orbit or Pull out. Hold follows the unit smoothly through turns. Configure **Lost unit** in F9 (**Recover**, **Hold** or **Stop**) if a subject is destroyed mid-take.
4. Choose the speed and duration, press **Add shot** and repeat. Speed controls the simulation. Four seconds at `0.5×` show about two seconds of battle. Each shot lasts 1–15 seconds.
5. Select a numbered shot to recall it. Use the sequence arrows to reorder shots, **Update** to replace the selected shot with the current view and **Delete** to remove it. A sequence holds up to 12 shots. Use the **Path** row (`Catmull`/`Bézier`/`Linear`, **+ Keyframe**, **− Key**, `×`) to record 2–8 camera keyframes along a smooth spline path (world-space for free shots, anchor-relative for tracked units). Use the **Events** row to toggle reactive cuts for battle events (`firing`, `destruction`, `arrival`, `flyover`) or assign a per-shot trigger (F9 **Event director** / **Event min hold**). Use the bottom row (`‹`, name, `›`, **Save**, **Load**) to save or reload local JSON sequences (including custom poses, keyframe paths, event settings and audio plans) under `user://defilade_trailer_creator/sequences/`.
6. **Play** hides the panels and advances the live battle. Toggle **Rec** before **Play** to capture frame sequences and cue sheets (`frames.ffconcat`, `take.json`, `markers.csv`, `markers.srt`) using F9 capture settings (`24/30/60` FPS, `Source/1080p/720p`, `JPG/PNG`). Run [Export.ps1](Export.ps1) (or `Director.ps1 export`) with local FFmpeg to encode an MP4 with optional music and timed audio cues. Playback pauses at the end or when you press Esc.

## AI direction

Open **AI agent** and write a brief. Press **Save brief for the agent**, then open the project or installed mod directory in an agent with PowerShell access and ask it to follow [AGENTS.md](AGENTS.md). It uses [Director.ps1](Director.ps1). No API key is required in Defilade, and the mod does not upload files.

An agent can inspect the brief, units and shots, load a complete JSON sequence (with optional `audio` section), preview opt-in stills, play, record, stop, and invoke local FFmpeg export. Switch back to **Manual** to disconnect.

The tool follows the editor language. Use `-Language en` or `-Language es` to override messages for a single command. Commands and JSON keys remain identical in both languages.

## Controls

| Control | Action |
| --- | --- |
| Ctrl + F8 | Open or close the editor. Closing restores camera, HUD, mouse, pause state and speed |
| WASD, Q and E | Move and change height. Moving detaches the camera from the unit |
| Shift | Move faster |
| Right drag | Look around in free camera or orbit a unit |
| Mouse wheel | Optical zoom |
| Space | Toggle pause in Manual |
| H | Toggle clean view or interrupt playback |
| Esc | Leave the text field, stop playback, restore the panels or close the editor |

## Scope

The framing presets build on the Spanish Army trailer shoot. The mod works with existing friendly units; spawning scripts, video, music, and game assets are excluded from distribution.

Sequences stay in memory during the current match and can be saved or reloaded as JSON files directly from the sequence strip (or via `Director.ps1`). The camera checks terrain height and ridge sightlines by default, and F9 **Avoid buildings** enables opt-in raycast occlusion against static buildings and props. Online play and battle rewind are unsupported.

See the [agent instructions](AGENTS.md) and [sample plan](example.json).
