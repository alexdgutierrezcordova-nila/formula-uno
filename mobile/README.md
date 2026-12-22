# App móvil (Flutter, offline-first)

- `lib/domain/`: modelos, catálogo y simulación de la vuelta.
- `lib/data/`: SQLite (`local_store`), API (`api_client`) y la regla offline-first (`race_repository`).
- `lib/ui/`: pantallas y visor 3D.

## Comandos
- Pruebas: `flutter test` · Revisión: `flutter analyze`
- Vista previa en el PC: `flutter build web` y, desde la raíz, `docker compose --profile web up -d` → http://localhost:8091
- Celular por USB: `adb reverse tcp:8090 tcp:8090` y `flutter run --release`
