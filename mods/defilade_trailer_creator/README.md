# Defilade Trailer Creator · 0.3.0

[English](#english) · [Español](#español)

## English

A Warfare WorkShop prototype for directing shots in local skirmishes. Compose a sequence yourself, ask an external agent to direct it or combine the two. The interface supports English and Spanish.

### Your first shot

1. Close the game and install DefiladeSE. Extract the mod ZIP into the Defilade root folder. Check that `mods/defilade_trailer_creator/mod.json` exists. Use single-process mode for local matches. Spanish Army is optional.
2. During a running battle, press **Ctrl + F8** to open the editor and pause. Under **Language**, select **Auto**, **EN** or **ES**. Auto follows the game language and falls back to English. Your selection is saved in F9. Switching languages keeps your sequence, draft and agent connection.
3. In **Manual**, click a friendly unit or use the categories and arrows. Choose Wide, Action or Close. Combine the framing with Hold, Push in, Orbit or Pull out. Hold follows the unit smoothly through turns. Configure **Lost unit** in F9 (**Recover**, **Hold** or **Stop**) if a subject is destroyed mid-take.
4. Choose the speed and duration, press **Add shot** and repeat. Speed controls the simulation. Four seconds at 0.5× show about two seconds of battle. Each shot lasts 1–15 seconds.
5. Select a numbered shot to recall it. Use the sequence arrows to reorder shots, **Update** to replace the selected shot with the current view and **Delete** to remove it. A sequence holds up to 12 shots.
6. **Play** hides the panels and advances the live battle. Toggle **Rec** before **Play** to capture frame sequences (`frames.ffconcat`, `take.json`, `markers.csv`, `markers.srt`) using the F9 capture settings (`24/30/60` FPS, `Source/1080p/720p`, `JPG/PNG`). Run [Export.ps1](Export.ps1) (or `Director.ps1 export`) with local FFmpeg to render an MP4 with optional music and timed audio cues. Playback pauses at the end or when you press Esc.

### AI direction

Open **AI agent** and write a brief. Try “Give me 12 seconds. Open with the infantry, orbit the Leopard and finish on a close-up of the turret.” Press **Save brief for the agent**. You can also give the agent directions in chat.

Open the project or the installed mod directory with an agent that can use PowerShell. Ask it to follow AGENTS.md and direct the sequence saved in the game. It uses [Director.ps1](Director.ps1). No key is required in Defilade. The mod does not include an AI model or launch one when you save the brief.

This mode opens a local mailbox. An agent can read the brief, check units and shots, load a complete sequence, play it or stop it. **Allow test stills** is off by default. When enabled, each preview request replaces the last temporary image of the paused game. Switch back to **Manual** to disconnect and edit the sequence. The mod does not upload files.

The tool follows the editor language. Use `-Language en` or `-Language es` to change messages for a single command. Use `help` for syntax. Unit labels come from the game or its mods. Commands and JSON field names stay the same in both languages.

### Controls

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

### Prototype scope

The presets build on the Spanish Army trailer shoot. They reuse camera distances, fields of view, an independent camera, terrain visibility, time controls and test stills. The mod works with existing units. The distributed files exclude the scripts used to spawn troops for that shoot, video, music and game assets.

The sequence stays in memory during the same match. Keep JSON plans to reuse the design. Unit IDs are match-specific. This version does not support MP4 export, audio editing, manual project saves or online play. Use an external recorder for video. The camera checks terrain height but can pass through buildings and scenery.

See the [agent instructions](AGENTS.md) and [sample plan](example.json).

## Español

Prototipo de Warfare WorkShop para dirigir una secuencia en una escaramuza local. Puedes componerla tú, encargarla a un agente externo o combinar ambas cosas. Interfaz en español e inglés.

### Primera toma

1. Con el juego cerrado y DefiladeSE instalado, extrae el ZIP en la raíz de Defilade. Comprueba que existe `mods/defilade_trailer_creator/mod.json`. Usa un solo proceso para la partida local. Spanish Army es opcional.
2. En una batalla activa pulsa **Ctrl + F8**. La partida se pausa. En **Idioma** elige **Auto**, **EN** o **ES**. Auto sigue el idioma del juego y usa inglés si el idioma no está disponible. La elección se guarda en F9 y puedes cambiarla sin perder el montaje, el borrador ni el enlace con el agente.
3. En **Manual** elige una unidad de tu bando con un clic o recorre las categorías y sus flechas. Elige General, Acción o Detalle. Combina el encuadre con Fijo, Acercar, Órbita o Alejar. Fijo sigue a la unidad suavemente en los giros. Configura **Unidad perdida** en F9 (**Recover**, **Hold** o **Stop**) si se destruye el sujeto durante la toma.
4. Escoge velocidad y segundos, pulsa **Añadir plano** y repite. La velocidad cambia la simulación. Cuatro segundos a 0,5× muestran unos dos segundos de batalla. La duración de cada plano va de 1 a 15 segundos.
5. Pulsa un número de la secuencia para recuperar el plano. Usa las flechas de la secuencia para cambiar su posición, **Actualizar** para sustituirlo por el encuadre actual y **Quitar** para eliminarlo. Se admiten 12 planos.
6. **Reproducir** oculta los paneles y hace avanzar la batalla. Activa **Grabar** antes de **Reproducir** para capturar fotogramas y hojas de montaje (`frames.ffconcat`, `take.json`, `markers.csv`, `markers.srt`) con los ajustes F9 (`24/30/60` FPS, `Source/1080p/720p`, `JPG/PNG`). Ejecuta [Export.ps1](Export.ps1) (o `Director.ps1 export`) con FFmpeg local para exportar a MP4 con música y marcas de audio opcionales. Se vuelve a la pausa al acabar o al pulsar Esc.

### Dirección con IA

Abre **Agente IA** y escribe tu idea. Por ejemplo, «Quiero 12 segundos. Empieza con la infantería, rodea el Leopardo y termina con un detalle de la torre». Pulsa **Guardar idea para el agente**. También puedes dar el encargo directamente en el chat.

Abre esta carpeta o la del mod instalado en un agente con acceso a PowerShell y pídele «Sigue AGENTS.md y dirige la secuencia que he dejado en el juego». El agente debe usar [Director.ps1](Director.ps1). No hace falta configurar una clave en Defilade. El mod no incorpora un modelo de IA ni inicia uno al guardar la idea.

El modo habilita un buzón local para consultar la idea guardada, unidades y montaje, cargar una secuencia completa, iniciar la reproducción o detenerla. **Permitir fotos de prueba** habilita además un fotograma temporal del juego en pausa por petición, desactivado de inicio. La foto anterior se reemplaza. Vuelve a **Manual** para cerrar el buzón y retocar el montaje. No se suben archivos desde el mod.

La herramienta lee el idioma del editor. Usa `-Language es` o `-Language en` para cambiar los mensajes de una orden. `help` muestra la sintaxis. Los nombres de las unidades provienen del juego o sus mods. Los comandos y los campos de los guiones JSON se mantienen iguales en ambos idiomas.

### Controles

| Control | Acción |
| --- | --- |
| Ctrl + F8 | Entrar o salir restaurando cámara, interfaz, ratón, pausa y velocidad |
| WASD, Q y E | Desplazar la cámara y cambiar la altura. El movimiento la desacopla de la unidad |
| Mayús | Desplazamiento rápido |
| Arrastrar con el botón derecho | Girar en cámara libre u orbitar una unidad |
| Rueda | Zoom óptico |
| Espacio | Alternar pausa en Manual |
| H | Alternar vista limpia. Durante una secuencia la interrumpe |
| Esc | Salir del texto, detener la secuencia, recuperar el panel o cerrar el editor |

### Alcance del prototipo

Los encuadres parten del rodaje del tráiler de Spanish Army. Se reutilizan las distancias, ángulos de visión, cámara independiente, máscara de terreno, control del tiempo y captura de prueba. El mod trabaja con unidades existentes. Los guiones que creaban tropas en el rodaje, archivos de vídeo, música y recursos del juego quedan fuera de la distribución.

El montaje se mantiene en memoria durante la misma partida. Guarda los guiones JSON si quieres reutilizar el diseño. Los identificadores de unidad son propios de la partida. No hay exportación a MP4, edición de audio, guardado de proyecto manual ni modo en línea en esta versión. Para grabar utiliza un capturador externo. La cámara comprueba la altura del terreno y puede atravesar edificios u otros elementos del escenario.

Consulta [las instrucciones para el agente](AGENTS.md) y [el guion de ejemplo](example.json).
