# Defilade Trailer Creator — Cinematic Guidelines

Practical guide for directing **Defilade** trailer sequences (applicable to Spanish Army and any other faction).

## Shot grammar (`0.4.0`)

- **Scale**: alternate between `wide` (context/scale), `action` (tactical dynamics), and `close` (identity/detail).
- **Motions**:
  - `hold`: steady tracking; in `0.2.0` follows turning vehicles/aircraft smoothly.
  - `push`: progressive push-in (`-29%` distance) to build tension.
  - `orbit`: controlled arc (`±0.72 rad` with `orbit_dir: 1 | -1`) to reveal silhouette and surroundings.
  - `pull`: pull-out (`+35%` distance) suited for scale reveals and closing shots.
  - `path` (`0.4.0`): continuous keyframed spline (`2–8` keyframes) using centripetal `catmull_rom`, cubic `bezier` (auto or explicit `handle_in`/`handle_out`), or `linear` interpolation with per-keyframe `fov`, `speed`, and optional non-uniform `t`. Anchor-relative for tracked units; world-space for `free` shots.
- **Optics & easing**: combine `fov` and `fov_end` (`20°–85°`) with `easing` (`smooth`, `linear`, `ease_in`, `ease_out`). Avoid extreme FOV shifts under 2 s.
- **Simulation speed**: use `1×` for establishing shots, `0.5×` for readable combat action, and `0.25×` for brief impacts or details.

## Reference 8-scene sequence (creative test template)

1. **Establishing** (`free`, `wide`, `pull` or `push`, `1×`, 4–5 s).
2. **Deployment** (`infantry`, `close`/`action`, `push`, `1×`, 3–4 s).
3. **Armoured Advance** (`vehicle`, `action`, `hold`/`orbit`, `0.5×`, 4–5 s).
4. **Air Power** (`air`, `wide` → `action`, `push`/`orbit`, `0.5×`, 4–5 s).
5. **Fire Support** (`vehicle`, `wide`, `hold`, `0.5×` → `0.25×`, 3–4 s).
6. **Contact** (alternate `wide` / `close`, 2–3 s cuts respecting the 180° rule).
7. **Climax** (combined arms `action`, `orbit` / `push`, `0.25×`–`0.5×`).
8. **Finale** (`vehicle` or `free`, `wide`, `pull` with `ease_out`, `1×`, 4–5 s).

## Best practices

- Keep `recover_lost = Recover` when continuity matters on fragile lead units.
- On steep terrain or urban maps, enable F9 **Avoid buildings** (`On`) and use opt-in `preview` stills to confirm buildings do not block the sightline.
- For `0.4.0` keyframed paths: use `catmull_rom` for smooth multi-point flyovers, `bezier` (with explicit `handle_in`/`handle_out`) for precision reveals, and anchor-relative `vehicle`/`air` splines when tracking moving subjects. Ramp `speed` smoothly from `1×` down to `0.5×` or `0.25×` at impact/reveal moments.
- For `0.5.0` battle-event direction: assign `trigger: "flyover"` or `"arrival"` to establishing/reaction shots, or enable reactive **Events** with `min_hold = 3s` (or `4s` for slower pacing) so destruction and firing cut in without thrashing.
