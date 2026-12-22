# CONTEXTO — Fórmula Uno (Semana #12: 3 capas + móvil)

Fuente principal: `pront.md` (mensaje con el enunciado, 3:39 p. m.). Creado el 2026-12-21. Consultar antes de cualquier decisión de alcance.

## 1. Lo que exige el entregable (textual de `pront.md`)
| Exigencia | Estado |
|---|---|
| Backend Rust en 3 capas dentro de `backend/`: axum, serde, sqlx + PostgreSQL, uuid, chrono, en Docker Compose | Hecho (fase 4) |
| App móvil solo frontend en `mobile/`: Flutter + sqflite, offline-first | Hecho y probado en el celular (2026-12-22) |
| `presentation/`: `POST /laps` (idempotente por id UUID) | Hecho (fase 4) |
| `presentation/`: `POST /sync/batch` (lote de vueltas pendientes del móvil) | Hecho (fase 4) |
| `presentation/`: `GET /leaderboard?track_id=...&updated_after=...` ordenado por mejor tiempo y puntos estilo F1 | Hecho (fase 4) |
| `business/`: `RaceService` y trait `RaceRepository` | Hecho (fase 2) |
| Invariantes: `lap_ms` > mínimo válido (p. ej., 40000 ms); no duplicar el mismo id UUID | Hecho (fase 2) |
| Puntos F1: 25, 18, 15, 12, 10, 8, 6, 4, 2, 1 | Hecho (fase 2) |
| "Prohibido importar axum o sqlx" en `business/` | Hecho (fase 2) |
| `persistence/`: `PgRaceRepository` implementa `RaceRepository` | Hecho (fase 3) |
| Pruebas unitarias en `business/` con repositorio en memoria (`cargo test` sin PostgreSQL) | Hecho (fase 2) |
| Móvil: "Interfaz simple de simulación (Con motor 3D Blender)": selector de piloto y circuito + botón "Iniciar / Registrar vuelta" que guarda ms | Hecho y probado en el celular (2026-12-22) |
| Móvil: en modo avión, cada vuelta se guarda al instante en SQLite con UUID y `sync_status = 'pending'` | Hecho y probado en el celular (2026-12-22) |
| Móvil: Leaderboard lee siempre primero de SQLite local | Hecho y probado en el celular (2026-12-22) |
| Móvil: botón "Sincronizar" → `POST /sync/batch`, marca `synced`, descarga con `GET /leaderboard?updated_after=...` | Hecho y probado en el celular (2026-12-22) |
| Entregable: árbol de carpetas (`backend/`, `mobile/`) y `docker-compose.yml` | Hecho |
| Entregable: código completo y comentado explicando por qué cada regla vive en su capa | Hecho y revisado (2026-12-22); exposición en `README.md`, detalle en `GUIA_TECNICA.md` |

## 2. Decisiones
| Fecha | Decisión | Quién | Canal | Grado |
|---|---|---|---|---|
| 2026-12-21 | Reorganizar: el crate de la raíz pasa a `backend/`; `mobile/` y `docker-compose.yml` quedan en la raíz | Usuario | Escrito (chat) | Seguro |
| 2026-12-21 | No generar código hasta aprobar el plan por fases | Usuario | Escrito (chat) | Seguro |
| 2026-12-21 | Blender se usa para **modelar** los recursos 3D (auto, circuito) y exportarlos a glTF/GLB; Flutter los muestra con un visor 3D. Blender no corre dentro del celular | Claude (inferencia) | — | No estoy seguro |
| 2026-12-21 | Blender MCP (control de Blender desde el agente) se usa solo en la fase de recursos 3D, en tiempo de diseño, no en la app final | Claude (inferencia) | — | No estoy seguro |
| 2026-12-21 | Renombrar el paquete `F1` a uno en snake_case (p. ej. `f1_backend`) al moverlo | Claude (propuesta) | — | No estoy seguro |
| 2026-12-21 | Herramientas 3D recomendadas por el profesor: `ahujasid/mcp-for-blender`, `HoldMyBeer-gg/blenderwright`, `arjun988/blender-skills`, `Motionsites-AI/bakery-tour`, `Shubhamsaboo/awesome-llm-apps` y un post en X. Propuesta: usar mcp-for-blender + un subconjunto de blender-skills; blenderwright como alternativa (no ambos a la vez); bakery-tour solo como referencia; awesome-llm-apps no aplica | Profesor (recomendación) / Claude (propuesta) | Escrito (chat) | No estoy seguro (falta aprobación) |
| 2026-12-21 | La app se demuestra en un **celular**; no se acepta Windows. Se instala Android Studio | Profesor, transmitido por el usuario | Oral | Seguro |
| 2026-12-21 | El tiempo de vuelta lo genera la simulación, sin cronómetro real | Usuario | Escrito (chat) | Seguro |
| 2026-12-21 | Seguir el plan por fases (autoriza escribir código) | Usuario | Escrito (chat) | Seguro |
| 2026-12-21 | Se usa `mcp-for-blender` 2.7.0 con 7 skills de `blender-skills`; `blenderwright` descartado | Claude (recomendación); instalación pedida por el usuario | Escrito (chat) | Seguro |
| 2026-12-21 | Hipótesis en código: puntos por circuito según la mejor vuelta de cada piloto; empate para quien marcó primero | Claude | — | No estoy seguro |
| 2026-12-21 | Hipótesis en código: en un lote, la vuelta inválida se rechaza sola; mínimo fijo, `lap_ms` > 40000 | Claude | — | No estoy seguro |
| 2026-12-21 | `/leaderboard?updated_after=` devuelve la clasificación completa si hubo cambios, o nada; usa la hora del servidor | Claude (diseño) | — | No estoy seguro |
| 2026-12-21 | Se prueba en el celular Android físico del usuario, por USB; sin emulador | Usuario | Escrito (chat) | Seguro |
| 2026-12-21 | Sin fecha de entrega (el profesor no la ha dicho): primero lo exigido con 3D sencillo; mejorar el 3D solo si queda tiempo | Claude (propuesta) | — | No estoy seguro |
| 2026-12-21 | Puertos en el PC: PostgreSQL 5433 y backend 8090, porque 5432 y 8080 los usan otros proyectos | Claude | — | Seguro |
| 2026-12-21 | El backend se compila y prueba en Docker; Smart App Control de Windows sigue activo | Usuario | Escrito (chat) | Seguro |
| 2026-12-21 | Auto 3D de diseño propio (violeta, amarillo, número 12), sin marcas ni colores de equipos reales. Fuente `arte/auto.blend`; la app usa `mobile/assets/models/auto.glb` con la animación `Rodar` | Claude (propuesta) | — | No estoy seguro (falta visto bueno) |
| 2026-12-21 | La app muestra la clasificación oficial guardada y, aparte, las vueltas sin sincronizar; no recalcula puntos (esa regla vive solo en `business/`) | Claude (diseño) | — | No estoy seguro |
| 2026-12-21 | Tres circuitos 3D propios (Costa, Sierra, Selva), escena `F1_Circuitos`. La animación `Vuelta` dura 6 s, igual que la simulación de la app: si cambia una, cambia la otra | Claude (propuesta) | — | No estoy seguro (falta visto bueno) |

**Contradicción a confirmar:** `pront.md` dice "motor 3D Blender", pero Blender es una herramienta de modelado, no un motor que se ejecute en Flutter. La lectura de arriba es nuestra hipótesis.

## 3. Preguntas abiertas
| # | Pregunta | A quién | Qué bloquea | Estado |
|---|---|---|---|---|
| 1 | Fecha y forma de entrega de la Semana #12 (repo, zip, exposición); ¿individual o grupal? | Docente / usuario | Plan y alcance | Abierta: el profesor aún no da fecha (2026-12-21) |
| 2 | ¿Qué espera el docente de "motor 3D Blender": solo modelos exportados vistos en la app, o animación de la vuelta? | Docente | Fase 3D | Abierta |
| 3 | ¿El tiempo de vuelta lo mide un cronómetro real (esperar ≥ 40 s) o la simulación lo genera? | Usuario | Pantalla de simulación | Cerrada: la genera la simulación |
| 4 | Puntos F1: ¿se reparten por circuito según el mejor tiempo de cada piloto, o se suman entre circuitos? | Usuario / docente | Lógica de `business/` | Abierta; hipótesis en código |
| 5 | Pilotos y circuitos: ¿catálogo fijo (seed en PostgreSQL) o se pueden crear? | Usuario | Modelo de datos | Abierta |
| 6 | En `/sync/batch`, ¿qué pasa con una vuelta inválida (< 40000 ms): se rechaza solo ella y el móvil la marca como `rejected`? | Usuario | Contrato API y móvil | Abierta; hipótesis en código |
| 7 | ¿El mínimo de 40000 ms es fijo o configurable por circuito? | Usuario | Invariante | Abierta; hipótesis en código |
| 8 | Flutter y Blender no están instalados en esta PC (Docker 29.8.1 sí). ¿Se aprueba instalarlos? ¿Celular físico o emulador? | Usuario | Fases móvil y 3D | Cerrada: instalación aprobada; celular Android físico por USB |
| 9 | ¿Hace falta usuario/login, o el piloto elegido en el selector basta como identidad? | Usuario | API | Abierta |
| 10 | Git: estás en `master`; ¿se trabaja ahí o se crea `main`? ¿Hay repositorio remoto? | Usuario | Commits | Cerrada: rama `master`; remoto público `formula-uno` en GitHub. El `push` lo hace el usuario |

## 4. Fuentes
- Dicho por el cliente/docente: `pront.md` (texto completo arriba).
- Verificado (2026-12-21): Rust/Cargo 1.100.1 y Docker 29.8.1 instalados; Blender 5.3.1, Flutter 3.50.3, addon, `.mcp.json` y skills instalados. Fases 1 y 2 hechas: 9 pruebas pasan sin PostgreSQL. Repo sin commits.
- Inferencia nuestra: rol de Blender/MCP (sección 2).
