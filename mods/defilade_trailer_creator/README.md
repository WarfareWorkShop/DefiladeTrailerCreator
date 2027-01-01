# Defilade Trailer Creator · 0.2.0

A Warfare WorkShop toolkit for directing cinematic shots in local **Defilade** skirmishes. Compose a sequence yourself, ask an external AI agent to direct it, or combine both workflows. The in-game interface supports **English** and **Spanish** (`Auto`, `EN`, `ES`).

## Your first shot

1. Close the game and install DefiladeSE. Extract the mod ZIP into the Defilade root folder. Verify that `mods/defilade_trailer_creator/mod.json` exists. Use single-process mode for local matches. Spanish Army is optional.
2. During a running battle, press **Ctrl + F8** to open the editor and pause. Under **Language**, select **Auto**, **EN** or **ES**. Auto follows the game language and falls back to English. Your selection is saved in F9. Switching languages keeps your sequence, draft and agent connection.
3. In **Manual**, click a friendly unit or use the categories and arrows. Choose Wide, Action or Close. Combine the framing with Hold, Push in, Orbit or Pull out. Hold follows the unit smoothly through turns. Configure **Lost unit** in F9 (**Recover**, **Hold** or **Stop**) if a subject is destroyed mid-take.
4. Choose the speed and duration, press **Add shot** and repeat. Speed controls the simulation. Four seconds at `0.5×` show about two seconds of battle. Each shot lasts 1–15 seconds.
5. Select a numbered shot to recall it. Use the sequence arrows to reorder shots, **Update** to replace the selected shot with the current view and **Delete** to remove it. A sequence holds up to 12 shots.
6. **Play** hides the panels and advances the live battle. Playback pauses at the end or when you press Esc. Playing again shows what happens next. The battle cannot rewind.

## AI direction

Open **AI agent** and write a brief. Try “Give me 12 seconds. Open with the infantry, orbit the Leopard and finish on a close-up of the turret.” Press **Save brief for the agent**. You can also give the agent directions in chat.

Open the project or the installed mod directory with an agent that can use PowerShell. Ask it to follow [AGENTS.md](AGENTS.md) and direct the sequence saved in the game. It uses [Director.ps1](Director.ps1). No key is required in Defilade. The mod does not include an AI model or launch one when you save the brief.

This mode opens a local mailbox. An agent can read the brief, check units and shots, load a complete sequence, play it or stop it. **Allow test stills** is off by default. When enabled, each preview request replaces the last temporary image of the paused game. Switch back to **Manual** to disconnect and edit the sequence. The mod does not upload files.

The tool follows the editor language. Use `-Language en` or `-Language es` to change messages for a single command. Use `help` for syntax. Unit labels come from the game or its mods. Commands and JSON field names stay the same in both languages.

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

The framing presets build on the Spanish Army trailer shoot. The mod works with existing friendly units; scripts used to spawn troops for that shoot, video, music, and game assets are excluded from distribution.

The sequence stays in memory during the same match. Keep JSON plans to reuse the design. Unit IDs are match-specific. This version does not support MP4 export, audio editing, manual project saves, or online play. Use an external recorder for video. The camera checks terrain height and ridge sightlines but can pass through buildings and scenery.

See the [agent instructions](AGENTS.md) and [sample plan](example.json).
