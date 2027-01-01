# Defilade Trailer Creator — Test Plan

## A. Pruebas automáticas (ejecutables sin Defilade)

1. **Suite headless**:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot .\local\tools\godot-4.4.1\Godot_v4.4.1-stable_win64.exe
   ```
   Cubre: bloqueo online/split-process, cámara, filtrado, edición y reordenación de planos, cambio de idioma EN/ES/Auto en vivo, limpieza de buzón, CLI `Director.ps1` (incluyendo plan de 1 plano y ruta Unicode con espacios), preservación de encuadre `Wide`, seguimiento suave en giros 30/60 FPS, `sightline_lift` + `best_slope_yaw`, `pull` + `fov_end` + `orbit_dir` + `easing`, recuperación `Recover`/`Hold`/`Stop`, 15 ciclos sin fugas y benchmark de 300 ticks.
2. **Suite gráfica** (añadiendo `-Background .\docs\manual.jpg -NoCopyDocs` para no sobrescribir las capturas del repositorio):
   Añade captura de los 4 paneles, `preview.jpg` 3D real y comprobación de escalado en 1280×720, 1920×1080, 2560×1080 y 3840×2160.

## B. Validación pendiente en partida real (Defilade + DefiladeSE)

1. Iniciar **una sola instancia** de Defilade (evitar el OOM visto en `mud_walls.gd`) en escaramuza local de un solo proceso.
2. Confirmar carga sin errores de `Defilade Trailer Creator v0.2.0` en el log de DefiladeSE (con Defilade vanilla y con Spanish Army opcional).
3. Pulsar `Ctrl + F8`: verificar pausa automática, aparición limpia del panel, ocultación del HUD en vista limpia (`H`) y bloqueo de órdenes al juego.
4. Probar WASD/Q/E/Shift, botón derecho y rueda, clic en unidades aliadas y ciclado preservando encuadre `Wide`.
5. Probar secuencia con `hold`, `push`, `orbit` (`orbit_dir: -1`), `pull` y `fov_end` sobre terreno con desnivel y comprobar que no atraviesa el suelo.
6. Probar pérdida real de unidad en los modos F9 `Recover`, `Hold` y `Stop`.
7. Activar **Permitir fotos de prueba**, ejecutar `.\Director.ps1 preview 1` y revisar `preview.jpg` visualmente.
8. Salir con `Ctrl + F8` o `Esc`: verificar restauración exacta de cámara original, HUD, ratón, `Engine.time_scale` y pausa.
9. Repetir con segunda partida sin reiniciar el juego y comprobar que `retained` se limpia en `match_ended`.
