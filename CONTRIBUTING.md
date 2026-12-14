# Guia de Contribucion (CONTRIBUTING.md)

Gracias por contribuir a este repositorio. Este proyecto utiliza un **Harness Multi-Enjambre** para coordinar cambios en paralelo entre desarrolladores humanos y agentes de IA.

## 1. Setup inicial en tu maquina
Despues de clonar el repositorio, ejecuta una sola vez:

```bash
make setup
make check-env
```

Asegurate de tener instalados `git`, `make` y `gh` (GitHub CLI autenticado con permisos de `project`: `gh auth refresh -s project`).

## 2. Reglas antes de escribir codigo
1. **Todo cambio requiere un Issue:** abre o toma un Issue en estado `Ready` usando la plantilla oficial (`Swarm Task`).
2. **Respeta el `Scope Lock`:** solo modifica los archivos o rutas declarados en la seccion `Modulos / Paths autorizados` del Issue. Si necesitas ampliar el alcance, actualiza el Issue y verifica que no choque con otros Issues etiquetados como `in-progress`.
3. **Tareas chicas y microcambios (<= 250 lineas):** manten cada PR debajo de **250 lineas modificadas** (excluyendo lockfiles). Si un cambio toca mas de 1 modulo/capa, mezcla contratos compartidos con consumidores o supera 5 `AC`, dividelo en un `Parent Issue` y `Sub-issues`. Para excepciones justificadas (ej. migraciones), usa `no-deltas-test` en el mensaje de commit o la etiqueta `allow-large-pr` previa aprobacion de un maintainer.
4. **Verifica bloqueos:** si el Issue tiene dependencias abiertas en `Blocked by`, no inicies implementacion hasta que esten cerradas.

## 3. Flujo de trabajo recomendado
1. **Aisla tu espacio de trabajo:**
   ```bash
   gh issue edit <NUM> --add-label "in-progress"
   gh issue develop <NUM> --checkout
   ```
   (O usa `git worktree add ../wt-issue-<NUM> <RAMA>` para trabajar en paralelo sin mezclar ramas).
2. **Itera localmente con `Makefile`:**
   - Usa `make lint` y `make test-unit` durante el desarrollo.
   - Marca cada `[x]` en los `AC-1..N` del Issue conforme pasen las pruebas.
3. **Sincroniza y valida antes de subir:**
   ```bash
   git fetch origin
   git rebase origin/main
   make verify
   ```
   El hook `.githooks/pre-push` bloqueara el `git push` si `make verify` falla.

## 4. Pull Requests y Revision
- Incluye siempre `Closes #<NUM>` en la descripcion del PR usando `.github/pull_request_template.md`.
- El pipeline de CI ejecutara `verify` y `scope-lock-check` de forma automatica.
- Si modificas archivos protegidos en `.github/CODEOWNERS` (como `AGENTS.md`, `Makefile`, `.githooks/` o modulos criticos), solicita aprobacion de los responsables asignados.
- Al aprobarse y mergearse el PR, `pr-merged.yml` limpiara la etiqueta `in-progress` y movera la tarjeta a `Done`. Elimina tu worktree y rama local al terminar.

## 5. Convenciones generales
- Escribe rutas de archivos en Issues y PRs siempre con barra inclinada (`/`, ej. `src/auth/service.ts`).
- Nunca subas archivos locales de bloqueo, secretos (`.env`) ni credenciales al repositorio.
