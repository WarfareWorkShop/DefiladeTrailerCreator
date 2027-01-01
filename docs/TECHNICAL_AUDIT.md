# Defilade Trailer Creator — Technical Audit

## Resumen del entorno de QA

- **Runner automatizado**: Godot `4.4.1-stable` (extraído localmente en `local/tools/`, ignorado por Git) con API y unidades simuladas.
- **Compatibilidad de shell**: Windows PowerShell `5.1+` y PowerShell `7.4+`.
- **Herramientas opcionales**: FFmpeg disponible como candidato para el futuro hito `0.3`.
- **Defilade + DefiladeSE**: validación en escaramuza real pendiente.

## Hallazgos técnicos (0.1.0) y resolución (0.2.0)

1. **`qa/Test.ps1` incompatible con PowerShell 5.1 (`P0`, resuelto)**:
   - `Start-Process -Environment` solo existe en PS 7+.
   - `$run.ExitCode` devuelve `$null` en PS 5.1 tras `WaitForExit(timeout)` si no se accede a `$run.Handle`, provocando falsos fallos (`QA failed`) incluso con `DTC PASS`.
2. **`Director.ps1` riesgo con `request.json` huérfano y arrays de 1 plano (`P1`, resuelto)**:
   - Se reforzó `[object[]]$shotsArray = @($data.shots)` manteniendo el rechazo `-isnot [array]` para JSON inválido.
   - Si existe un `request.json` con antigüedad `> 10 s`, se limpia antes de mover el nuevo.
3. **`main.gd` guardas de ciclo de vida (`P0`, resuelto)**:
   - `leave()` ahora protege accesos a `get_viewport()`, `get_tree()`, `rig`, `director`, `link`.
   - `blocked()` valida `is_instance_valid(se)` antes de llamar `.get("_mod_menu")`.
   - `change_language()` preserva `clean` y reaplica `recovery_mode`.
4. **`director.gd` pertenencia de tipos numéricos (`P0`, resuelto en QA 0.2.0)**:
   - `not float(rate) in RATES` evita que un entero `1` en GDScript sea rechazado contra `[0.25, 0.5, 1.0]`.
   - Guarda `if index < 0 or index >= shots.size(): return` al inicio de `animate()`.
5. **`bridge.gd` atomicidad en Windows (`P1`, resuelto)**:
   - Reintento de `rename_absolute` hasta 3 veces con respaldo a escritura directa y limpieza de `.tmp`.
   - Guarda `is_instance_valid(host.ui)` tras `await RenderingServer.frame_post_draw`.
6. **Seguridad y privacidad**:
   - Sin llamadas de red, sin claves API, sin ejecución de código embebido desde `brief` o nombres de unidad.
   - `preview.jpg` desactivado por defecto y borrado al desconectar.
7. **Limitaciones conocidas**:
   - Solo comprueba altura del terreno (`arena.ground_y`); no realiza raycast contra edificios/muros.
   - Sin rebobinado de batalla ni guardado manual desde UI.
