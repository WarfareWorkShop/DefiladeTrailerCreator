# Defilade Trailer Creator — Known Issues

| ID | Severidad | Descripción | Estado |
| --- | --- | --- | --- |
| KI-01 | Alta | Validación en partida real de **Defilade 0.1.283 + DefiladeSE 1.3.2** pendiente (prueba histórica en `docs/smoke-test.txt` falló con OOM en `mud_walls.gd` con otra instancia abierta). | Abierto (requiere entorno con Defilade) |
| KI-02 | Media | La cámara comprueba altura del terreno (`ground_y`) y crestas entre foco y lente, pero **no detecta edificios ni muros**. | Abierto (roadmap) |
| KI-03 | Media | No existe guardado/carga manual de proyectos desde la UI (solo en memoria durante la partida o vía JSON con `Director.ps1`). | Abierto (roadmap) |
| KI-04 | Media | No hay rebobinado de batalla ni exportación MP4/audio integrada. Reproducir hace avanzar la batalla en vivo. | Por diseño en `0.2.0` (roadmap `0.3`) |
| KI-05 | Baja | En Windows PowerShell 5.1, los scripts `.ps1` sin firma requieren `-ExecutionPolicy Bypass` si la política local es `RemoteSigned`/`AllSigned`. | Documentado |
| KI-06 | Baja | En `docs/manual.jpg`, `docs/manual_en.jpg`, `docs/agent.jpg` y `docs/agent_en.jpg` se conservan las capturas `0.1.0` de Spanish Army para evitar hornear una UI vieja detrás de la nueva en QA sin escena 3D real. | Intencional hasta captura en Defilade real |
