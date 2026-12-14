# Perfil de Stack del Proyecto (STACK.md)

Este archivo es propiedad del proyecto. `harness-sync` no lo sobrescribe.
Los agentes lo leen antes de cargar skills de `.agents/skills/project/`.

## 1. Runtime y dependencias
- **Lenguaje / version:** `<lenguaje> <version>`
- **Gestor de paquetes:** `<npm|pnpm|uv|poetry|go|cargo>`
- **Politica de dependencias:** versiones fijadas; sin auto-update.

## 2. Comandos (via Makefile)
- **Lint / tipos:** `make lint`
- **Pruebas unitarias:** `make test-unit`
- **Integracion:** `make test-integration`
- **Build:** `make build`
- **Gate completo:** `make verify`

## 3. Pruebas y calidad
- **Ubicacion:** `<junto al codigo | tests/>`
- **Framework:** `<vitest|pytest|go test|...>`
- **Reglas:** deterministicas, sin red, sin estado global compartido.

## 4. Arquitectura y datos
- **Framework / capas:** `<...>`
- **Base de datos / migraciones:** `<...>`
- **Contratos compartidos:** `<...>`
- **Feature flags:** `<...>`

## 5. Limites y seguridad
- **Rutas prohibidas:** `<...>`
- **Comandos prohibidos:** `<...>`
- **Secretos:** solo via variables ya configuradas; nunca en el repo.
