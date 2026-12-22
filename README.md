# Fórmula Uno: 3 capas + app móvil offline-first

Juego de telemetría y tiempos de vuelta estilo Fórmula 1. La app móvil simula vueltas en 3D y las guarda en el celular aunque no haya conexión. Al sincronizar, el backend las valida, calcula los puntos y devuelve la clasificación.

| Costa | Sierra | Selva |
|---|---|---|
| ![Circuito Costa](arte/circuito_costa.png) | ![Circuito Sierra](arte/circuito_sierra.png) | ![Circuito Selva](arte/circuito_selva.png) |

**Backend:** Rust, axum, sqlx y PostgreSQL en Docker Compose. **App:** Flutter y sqflite. **3D:** modelos hechos en Blender y exportados a GLB.

## Arquitectura

```mermaid
flowchart LR
  subgraph Celular
    UI[Pantallas Flutter] --> Repo[RaceRepository]
    Repo --> SQLite[(SQLite)]
  end
  subgraph Backend
    P[presentation] --> B[business]
    D[persistence] -->|implementa el trait| B
    D --> PG[(PostgreSQL)]
  end
  Repo -->|solo al sincronizar| P
```

`business` no depende de ninguna otra capa ni importa `axum` o `sqlx`. Una prueba automática lo vigila (`backend/tests/architecture.rs`).

### Dónde vive cada regla

| Regla | Lugar | Por qué ahí |
|---|---|---|
| Rutas, JSON y códigos HTTP | `presentation/` | Son detalles del protocolo; el negocio no sabe qué es un 422 |
| La vuelta debe superar 40 000 ms | `business/` | Se cumple igual por `/laps`, por `/sync/batch` o por otra entrada |
| Puntos F1 y desempates | `business/` | Son reglas del deporte, no de una consulta SQL ni de una pantalla |
| Trait `RaceRepository` | `business/` | El negocio dice qué necesita y PostgreSQL se adapta |
| Guardar cada UUID una sola vez | `business/` lo exige, `persistence/` lo garantiza | Solo la base de datos evita duplicados si llegan dos envíos a la vez |
| Guardar primero y enviar después | `mobile/lib/data/` | La vuelta no puede depender de la red |

### Estructura

```text
├── backend/
│   ├── migrations/        tablas y catálogo de pilotos y circuitos
│   ├── src/
│   │   ├── presentation/  rutas HTTP y JSON
│   │   ├── business/      reglas, RaceService y trait RaceRepository
│   │   └── persistence/   PgRaceRepository (PostgreSQL)
│   └── tests/             arquitectura e integración con PostgreSQL
├── mobile/
│   ├── lib/domain/        modelos, catálogo y simulación
│   ├── lib/data/          SQLite, API y sincronización
│   ├── lib/ui/            pantallas y visor 3D
│   └── assets/models/     auto y circuitos (.glb)
├── arte/                  archivo fuente de Blender e imágenes
├── conectar-celular.cmd   enciende el backend y enlaza el celular
└── docker-compose.yml
```

## Cómo ejecutarlo

### 1. Backend
Requiere Docker.

```bash
docker compose up -d --build
```

La API queda en `http://localhost:8090`. No tiene página de inicio; para probarla abre `http://localhost:8090/leaderboard?track_id=circuito-costa`.

### 2. App en un celular Android
Requiere Flutter 3.50, el SDK de Android y un celular de 64 bits con la depuración USB activada.

```bash
cd mobile
flutter build apk --release --target-platform android-arm64
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb reverse tcp:8090 tcp:8090
```

`adb reverse` lleva la conexión del celular al PC por el cable y se pierde al desconectarlo. En Windows, `conectar-celular.cmd` lo restablece; espera el SDK en `C:\Android\Sdk`.

### 3. Probar el modo sin conexión
1. Activa el modo avión y **desconecta el cable USB**: con el cable puesto, la app sigue llegando al backend.
2. Registra una vuelta. Queda pendiente y se guarda en SQLite.
3. Pulsa **Sincronizar**: la app avisa que no hay conexión y conserva la vuelta.
4. Reconecta el cable, repite `adb reverse` y sincroniza. La vuelta pasa a la clasificación.

## API

| Ruta | Qué hace | Respuestas |
|---|---|---|
| `POST /laps` | Registra una vuelta | `201` nueva, `200` ya existía, `422` inválida |
| `POST /sync/batch` | Recibe `{"laps": [...]}` | `200` con `created`, `already_exists` o `rejected` por vuelta |
| `GET /leaderboard?track_id=&updated_after=` | Clasificación de un circuito; `updated_after` es opcional | `200` con `changed`, `updated_at` y `entries` |

Ejemplo de vuelta:

```json
{
  "id": "0b0f7a52-6c1e-4f0e-9a37-3a1f1f0c9d11",
  "pilot_id": "piloto-01",
  "track_id": "circuito-costa",
  "lap_ms": 81500,
  "recorded_at": "2026-12-21T10:00:00Z"
}
```

## Pruebas

```bash
docker compose run --rm test                   # backend completo, con PostgreSQL
cd backend && cargo test                       # reglas y HTTP, sin PostgreSQL
cd mobile && flutter test                      # app
```

## Decisiones propias
El enunciado no define estos puntos:

- Los puntos se reparten **por circuito**, según la mejor vuelta de cada piloto. En un empate gana quien marcó el tiempo primero.
- En un lote, una vuelta inválida se rechaza sola y no bloquea a las demás.
- Si hubo cambios, `updated_after` devuelve la clasificación **completa**, porque una vuelta nueva puede mover a todos los pilotos.
- La simulación genera el tiempo: una vuelta de minuto y medio se ve en 6 segundos.
- Blender se usa para modelar y animar; la app muestra los modelos con un visor 3D.

No hay inicio de sesión y la API solo escucha en el propio PC. La contraseña de `docker-compose.yml` es de desarrollo.
