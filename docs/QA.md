# Defilade Trailer Creator · QA · 0.1.0

## English

The bilingual build passed 65 graphical checks and 60 headless checks in Godot 4.7.1, Defilade build. Tests use the mod scripts and PowerShell tool with a simulated API and units. The four images show the actual editor over a still from the Spanish Army shoot.

Checks include camera state, unit filtering, online and split-process restrictions, shot editing, playback, target loss, interrupted sessions, invalid plans, test stills and cleanup. The suite also switches languages during a manual edit and a connected agent session, checks saved settings and automatic fallback, verifies both catalogs and tests localized PowerShell messages. Both modes are checked in both languages at 1280 × 720, 1920 × 1080, 2560 × 1080 and 3840 × 2160.

Run the commands below from the project root using PowerShell 7.4 or newer and a Windows build of Godot 4.7.1. The second command refreshes the four preview images. Both use a temporary folder with isolated APPDATA and LOCALAPPDATA.

**Live match validation is pending.** In an earlier test, DefiladeSE 1.3.2 loaded the prototype alongside Spanish Army 1.2.13 in a separate copy of Defilade 0.1.283. The game ran out of memory while building the map in mud_walls.gd, before the editor opened. Another instance was running. The [log excerpt](smoke-test.txt) predates the stills feature and language selector. Check hotkeys, HUD isolation, input handling, unit tracking, 3D stills and restoration during a local skirmish with a single instance of the game.

## Español

La versión bilingüe superó 65 comprobaciones gráficas y 60 sin pantalla en Godot 4.7.1, compilación de Defilade. Las pruebas utilizan los archivos del mod y la herramienta de PowerShell con una API y unidades simuladas. Las cuatro imágenes muestran el editor real sobre un fotograma del rodaje de Spanish Army.

Se verifican la cámara, el filtrado de unidades, el bloqueo en línea y con procesos separados, la edición de planos, la reproducción, la pérdida del sujeto, las interrupciones, los planes no válidos, las fotos de prueba y la limpieza del buzón. También se comprueban los cambios de idioma en Manual y con el agente conectado, las preferencias guardadas, la selección automática, la correspondencia de los catálogos y los mensajes de PowerShell. Se comprueban ambos modos en los dos idiomas a 1280 × 720, 1920 × 1080, 2560 × 1080 y 3840 × 2160.

Ejecuta estas órdenes desde la raíz del proyecto con PowerShell 7.4 o posterior y Godot 4.7.1 para Windows. La segunda regenera las cuatro vistas de ejemplo. Ambas usan una carpeta temporal con APPDATA y LOCALAPPDATA independientes.

**Queda pendiente la validación en partida real.** En una prueba anterior con una copia aislada de Defilade 0.1.283, DefiladeSE 1.3.2 cargó el prototipo junto a Spanish Army 1.2.13. La aplicación agotó la memoria durante la generación del escenario en mud_walls.gd, antes de abrir el editor. Había otra instancia de Defilade en marcha. El [extracto del registro](smoke-test.txt) es anterior a la opción de foto y al selector de idioma. Queda probar los atajos, la ocultación de la interfaz, el bloqueo de órdenes al juego, el seguimiento, la foto 3D y la restauración al salir en una escaramuza local con una sola instancia de Defilade.

## Commands / Órdenes

```powershell
.\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe'
.\qa\Test.ps1 -Godot 'C:\Tools\Godot.exe' -Background 'C:\Media\frame.jpg'
```
