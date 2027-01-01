# Defilade Trailer Creator — Handoff (0.2.0)

Documento de continuidad para cualquier agente o desarrollador que retome este proyecto.

## Estado exacto

- **Rama activa**: `main` (tag `v0.2.0`, alineada con `dev/0.2.0-milestone`).
- **Versión del mod**: `0.2.0`.
- **Última tarea completada**: Validación pre-release `0.2.0` (fix de yaw en fotograma final, `shot_focus` en recuperación pre-corte, refresco de `recovery_mode` en `play()`, suite ampliada a `114` headless / `119` gráficos) y empaquetado Nexus Mods (`local/release/Defilade_Trailer_Creator_0.2.0.zip`).
- **Snapshot de recuperación**: `local/baseline-0.1.0/` (`snapshot/`, `hashes.sha256`, `RECOVERY.txt`, ignorado por Git).
- **Herramienta QA local**: `local/tools/godot-4.4.1/Godot_v4.4.1-stable_win64.exe` (ignorado por Git).

## Comandos exactos

### Git
```powershell
git status
git log --oneline -n 5
```

### Pruebas QA (PowerShell 5.1+)
```powershell
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot .\local\tools\godot-4.4.1\Godot_v4.4.1-stable_win64.exe
powershell -ExecutionPolicy Bypass -File .\qa\Test.ps1 -Godot .\local\tools\godot-4.4.1\Godot_v4.4.1-stable_win64.exe -Background .\docs\manual.jpg -NoCopyDocs
```

## Últimos resultados verificados

- **Headless `0.2.0` (pre-release)**: `QA 114 checks, failures=0, DTC PASS`, `PERF tick_us=27.8`, exit `0` (`12 468 ms`).
- **Gráfico `0.2.0` (pre-release, OpenGL Compatibility)**: `QA 119 checks, failures=0, DTC PASS`, `PERF tick_us=29.8`, exit `0` (`15 583 ms`).
- **No ejecutado**: Validación en **Defilade 0.1.283 + DefiladeSE 1.3.2** (pendiente de validación en partida real).

## Limitaciones y elementos a preservar

- No sobrescribir `docs/manual.jpg`, `docs/manual_en.jpg`, `docs/agent.jpg`, `docs/agent_en.jpg` con fondos que ya contengan UI horneada (usar `-NoCopyDocs` salvo que se pase un fotograma limpio del juego).
- Mantener **idénticos** `AGENTS.md` (raíz) y `mods/defilade_trailer_creator/AGENTS.md`.
- Mantener compatibilidad hacia atrás con planes JSON `0.1.0` y paridad de claves entre `en` y `es` en `locales.json`.
- No modificar proyectos externos ni archivos originales del juego.

## Siguiente acción concreta

1. En una instalación local de **Defilade + DefiladeSE**, copiar `mods/defilade_trailer_creator` a `Defilade/mods/` y ejecutar la lista de comprobación real en [TEST_PLAN.md](TEST_PLAN.md).
2. Tras validar en vivo, regenerar las 4 capturas de `docs/*.jpg` usando un fotograma limpio real del juego.
3. Iniciar el hito siguiente prioritario: guardado/carga manual JSON desde UI o integración opcional con FFmpeg (`0.3`).
