# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Contexto
- Lee `CONTEXTO.md` al abrir: requisitos textuales de `pront.md`, decisiones (Seguro / No estoy seguro) y preguntas abiertas.
- Proyecto "Fórmula Uno" (Semana #12): backend Rust en 3 capas + app móvil Flutter offline-first (telemetría y tiempos de vuelta estilo F1).
- Estado: backend, app, auto y 3 circuitos 3D hechos y probados en el celular (Infinix X6837, Android 13). Revisión final hecha (2026-12-22); falta la fecha de entrega. Enlace USB: `conectar-celular.cmd`. Plan aprobado.

## Estructura
- `backend/` (Rust: axum, serde, sqlx+PostgreSQL, uuid, chrono) · `mobile/` (Flutter + sqflite) · `docker-compose.yml` en la raíz.
- Capas en `backend/src/`, dependencias solo hacia adentro:
  - `presentation/`: handlers axum (`POST /laps`, `POST /sync/batch`, `GET /leaderboard`). Traduce HTTP ↔ dominio; sin reglas.
  - `business/`: `RaceService`, trait `RaceRepository`, invariantes (`lap_ms` > 40000, UUID sin duplicar) y puntos F1 (25,18,15,12,10,8,6,4,2,1). **Prohibido importar axum o sqlx** (lo vigila `tests/architecture.rs`).
  - `persistence/`: `PgRaceRepository` implementa `RaceRepository`.
- Idempotencia por UUID del cliente: reenviar la misma vuelta no la duplica.
- Móvil: escribe primero en SQLite (`sync_status = 'pending'`), lee el leaderboard local primero y sincroniza con `/sync/batch` + `/leaderboard?updated_after=`.

## Comandos (desde `backend/`)
- En Windows solo revisar: `cargo clippy --all-targets` · `cargo fmt`. Smart App Control bloquea ejecutables sin firma (error 4551); no desactivarlo sin permiso.
- Todas las pruebas (desde la raíz): `docker compose run --rm test`; una sola: `docker compose run --rm test cargo test <nombre> -- --include-ignored`
- Levantar todo: `docker compose up -d --build` desde la raíz. API en 8090 y PostgreSQL en 5433 (5432 y 8080 son de otros proyectos).
- App (desde `mobile/`, Flutter en `C:\develop\flutter\bin`): ver `mobile/README.md`. Usa `material_ui`, no `flutter/material.dart`. Vista previa en 8091.

## Reglas del proyecto
- Responde en español; código, comandos y rutas sin traducir.
- Comentar en el código por qué cada regla vive en su capa (es entregable).
- La demostración es en celular Android (exigencia del profesor). SDK de Android en ruta sin espacios: `C:\Android\Sdk`.
- Blender solo crea los `.glb`; MCP `blender` en `.mcp.json`, en modo seguro. No usar `mcp-for-blender setup`.
- Pregunta antes de tocar Git (rama actual `master`).
