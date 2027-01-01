# Defilade Trailer Creator — Cinematic Guidelines

Guía operativa para secuencias de tráiler en **Defilade** (aplicable a Spanish Army y cualquier otra facción).

## Gramática de planos en 0.2.0

- **Escala**: alterna entre `wide` (contexto/escala), `action` (dinámica táctica) y `close` (identidad/detalle).
- **Movimientos**:
  - `hold`: seguimiento estable; en `0.2.0` acompaña suavemente los giros del vehículo/aeronave.
  - `push`: acercamiento progresivo (`-29%` de distancia) para construir tensión.
  - `orbit`: arco controlado (`±0.72 rad` con `orbit_dir: 1 | -1`) para mostrar silueta y entorno.
  - `pull`: alejamiento (`+35%` de distancia) ideal para revelar escala o cerrar una secuencia.
- **Óptica y curvas**: combina `fov` y `fov_end` (`20°–85°`) con `easing` (`smooth`, `linear`, `ease_in`, `ease_out`). Evita cambios extremos de FOV en menos de 2 s.
- **Velocidad de simulación**: usa `1×` para planos de establecimiento, `0.5×` para acción legible y `0.25×` para impactos o detalles breves.

## Referencia de secuencia de 8 escenas (prueba creativa)

1. **Establishing** (`free`, `wide`, `pull` o `push`, `1×`, 4–5 s).
2. **Deployment** (`infantry`, `close`/`action`, `push`, `1×`, 3–4 s).
3. **Armoured Advance** (`vehicle`, `action`, `hold`/`orbit`, `0.5×`, 4–5 s).
4. **Air Power** (`air`, `wide` → `action`, `push`/`orbit`, `0.5×`, 4–5 s).
5. **Fire Support** (`vehicle`, `wide`, `hold`, `0.5×` → `0.25×`, 3–4 s).
6. **Contact** (alternancia `wide` / `close`, cortes de 2–3 s respetando eje de 180°).
7. **Climax** (acción combinada `action`, `orbit` / `push`, `0.25×`–`0.5×`).
8. **Finale** (`vehicle` o `free`, `wide`, `pull` con `ease_out`, `1×`, 4–5 s).

## Buenas prácticas

- No depender de un único vehículo frágil sin tener `recover_lost = Recover` si se busca continuidad de toma.
- En terreno escarpado, revisar con `preview` (cuando el jugador lo autorice) que ningún edificio corte la línea de visión.
