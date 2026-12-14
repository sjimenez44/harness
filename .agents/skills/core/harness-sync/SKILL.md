---
name: harness-sync
description: Protocolo seguro para actualizar la version del harness en un repositorio derivado usando HARNESS_VERSION sin sobrescribir configuraciones del proyecto.
---

# Protocolo de Actualizacion de Harness (`HARNESS_VERSION`)

Usa esta skill cuando el Human Owner solicite actualizar el harness de un repositorio derivado hacia una nueva version de la plantilla central.

## 1. Comparacion de Versiones
1. Lee el archivo `HARNESS_VERSION` en la raiz del repositorio actual.
2. Consulta la version disponible en el repositorio plantilla central (local o remoto via `gh api`).
3. Si las versiones coinciden, informa que el harness ya esta actualizado y detente.

## 2. Reglas de Preservacion (Prohibido Sobrescribir)
Antes de aplicar cambios, protege explicitamente las personalizaciones del proyecto:
- **`AGENTS.md`:** conserva la seccion `1. Configuracion del Plano de Control (GitHub)` (`Owner / Org`, `Repositorio`, `Rama Base`, `Project Board Number`).
- **`Makefile`:** conserva los comandos nativos de `lint`, `test-unit`, `test-integration` y `build` del proyecto; solo agrega nuevos targets utilitarios si no existen.
- **`.github/CODEOWNERS`:** conserva los equipos y usuarios asignados por modulo.
- **`.github/workflows/ci.yml`:** conserva la configuracion de runtime/lenguaje (Node, Python, Go, etc.) en el job `verify`.
- **`.agents/STACK.md` y `.agents/skills/project/*`:** son propiedad del proyecto; no los sobrescribas ni borres skills de stack.

## 3. Archivos Actualizables desde la Plantilla
Sincroniza en una rama dedicada (`chore/harness-sync-<VERSION>`):
- `.agents/skills/core/*`, `.agents/skills/_template/*`, `.agents/skills/README.md`
- `.claude/agents/*`, `.claude/skills/*`
- `.opencode/agents/*`, `.opencode/opencode.json` (combina permisos nuevos sin borrar permisos propios del proyecto)
- `.githooks/pre-push`, `.editorconfig`, `.gitattributes`
- `.github/ISSUE_TEMPLATE/*`, `.github/pull_request_template.md`, `.github/workflows/pr-merged.yml` y el job `scope-lock-check` en `ci.yml`
- Actualiza `HARNESS_VERSION` con la nueva version aplicada.

## 4. Validacion y Entrega
1. Ejecuta `make verify` y confirma salida `0`.
2. Abre un PR explicando la transicion de `HARNESS_VERSION` (`<OLD>` -> `<NEW>`) y los archivos actualizados para revision del *Human Owner*.
