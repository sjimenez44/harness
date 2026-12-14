# Plantilla Base de Harness Multi-Enjambre

Plantilla estandar y agnostica de stack para gobernanza y coordinacion en tiempo real en repositorios operados concurrentemente por multiples desarrolladores humanos y sus enjambres de agentes de IA (**Claude Code**, **OpenCode**, **Grok Bot**).

## Arquitectura del Sistema

Este harness desacopla las reglas operativas del cliente de IA, del lenguaje del proyecto y del sistema operativo (**Windows** y **Linux/macOS**), apoyandose en tres pilares:

1. **Plano de Control Dinamico (GitHub Issues + Project Board):** Cero archivos estaticos de bloqueo en Git. El estado vivo, las dependencias (`Parent` / `Sub-issue` / `Blocked by` / `Blocking`), el *Human Owner* y el `Scope Lock` de archivos se consultan y mutan en tiempo real mediante `gh`.
2. **Quality Gate Local (`Makefile` + `.githooks/pre-push`):** Protege el pipeline de CI/CD exigiendo validacion local (`make verify`) antes de permitir cualquier `git push` o apertura de Pull Request.
3. **Estandar Agnostico (`AGENTS.md` + `.agents/STACK.md` + `.agents/skills/`):** Unico nucleo de instrucciones compartido por Claude Code, OpenCode y Grok Bot, con skills core y skills de proyecto enchufables segun el stack.

---

## Estructura de Archivos de la Plantilla

```text
+-- README.md                                          # Esta guia de instalacion y uso
+-- CONTRIBUTING.md                                    # Guia de contribucion para humanos y equipos
+-- HARNESS_VERSION                                    # Version de la plantilla para tracking en repos derivados
+-- AGENTS.md                                          # Reglas globales, IDs del Board y plantilla de Issues
+-- CLAUDE.md                                          # Puntero real para Claude Code
+-- Makefile                                           # Interfaz unica de validacion local (Windows & Linux)
+-- .editorconfig                                      # Configuracion base de formato y fin de linea
+-- .gitattributes                                     # Fuerza LF en scripts, Makefile y hooks en Windows/Linux
+-- .gitignore                                         # Exclusiones base agnosticas de stack
+-- .githooks/
|   +-- pre-push                                       # Hook universal que bloquea push si make verify o el microcambio falla
+-- .github/
|   +-- CODEOWNERS                                     # Proteccion por ruta/modulo en Pull Requests
|   +-- ISSUE_TEMPLATE/
|   |   +-- swarm-task.md                              # Plantilla oficial de Issue para humanos y agentes
|   +-- pull_request_template.md                       # Checklist obligatorio para Pull Requests
|   +-- workflows/
|       +-- ci.yml                                     # Pipeline: verify, scope-lock-check, pr-size-check, secret-scan y skills-check
|       +-- pr-merged.yml                              # Mueve Issue a Done y limpia label al mergear PR
|       +-- provision-repo.yml                         # Self-service (solo en plantilla, NO se copia a repos nuevos)
+-- .agents/
|   +-- STACK.md                                       # Perfil del stack (propiedad del repo, no se sincroniza)
|   +-- skills/
|       +-- README.md                                  # Catalogo y reglas de carga de skills
|       +-- _template/SKILL.md                         # Plantilla para nuevas skills
|       +-- core/                                      # Skills sincronizadas desde la plantilla
|       |   +-- github-swarm-coordinator/SKILL.md      # Coordinacion en GitHub
|       |   +-- swarm-triage/SKILL.md                  # Desbloqueo y feedback de PR/CI
|       |   +-- harness-sync/SKILL.md                  # Actualizacion usando HARNESS_VERSION
|       |   +-- microchange-delivery/SKILL.md          # 1 commit, <=250 deltas, Trunk-Based
|       |   +-- security-baseline/SKILL.md             # Secretos, permisos y contenido no confiable
|       |   +-- testing-baseline/SKILL.md              # Pruebas deterministicas
|       |   +-- docs-asd-ste100/SKILL.md               # Redaccion ASCII y Conventional Commits
|       |   +-- stack-onboarding/SKILL.md              # Detecta stack y propone skills de proyecto
|       +-- project/                                   # Skills de stack (propiedad del repo)
|           +-- README.md                              # Catalogo local y guia de creacion
+-- .claude/
|   +-- skills/                                        # Punteros a skills core para Claude Code
|   +-- agents/
|       +-- issue-architect.md                         # Subagente: define issues, scope lock y dependencias
|       +-- ac-verifier.md                             # Subagente: audita scope lock, ACs y make verify
|       +-- contract-reviewer.md                       # Subagente: audita seguridad, calidad y contratos
|       +-- stack-scout.md                             # Subagente: detecta stack y propone skills
+-- .opencode/
|   +-- opencode.json                                  # Permisos de shell e instrucciones para OpenCode
|   +-- agents/
|       +-- issue-architect.md                         # Subagente adaptado a OpenCode
|       +-- ac-verifier.md                             # Subagente adaptado a OpenCode
|       +-- contract-reviewer.md                       # Subagente adaptado a OpenCode
|       +-- stack-scout.md                             # Subagente adaptado a OpenCode
+-- scripts/                                           # Solo en este repo plantilla (NO se copia a repos nuevos)
    +-- new-repo.ps1 / new-repo.sh                     # Genera un repo nuevo desde la plantilla y reemplaza valores
    +-- setup-github.ps1 / setup-github.sh             # Configura labels de Issues y columnas Status del Board
```

Nota de mantenimiento: los subagentes en `.claude/agents/` y `.opencode/agents/` comparten el mismo contrato; si modificas uno, actualiza su equivalente.

---

## Guia de Inicializacion en un Nuevo Repositorio

Sigue estos pasos cada vez que instancies esta plantilla en un proyecto nuevo:

### 1. Prerrequisitos en la maquina del desarrollador (Windows / Linux)
- `git`
- `gh` (GitHub CLI autenticado con permisos de proyecto: `gh auth refresh -s project`)
- `make` (GNU Make)
- Runtime / toolchain del proyecto (Node.js, Python, Go, Rust, etc.)

### 2. Generar un nuevo repo desde la plantilla
Tienes dos formas de crear un repo nuevo (en ambos casos `scripts/` y `provision-repo.yml` **no** se copian al repo nuevo):

#### Opcion A: Pipeline Self-Service en GitHub Actions (sin clonar nada)
1. Configura el secret `HARNESS_ADMIN_TOKEN` en este repositorio plantilla (GitHub App token o PAT con permisos de `repo`, `project` y `admin:org` si aplica).
2. Ve a **Actions -> Provision New Harness Repo -> Run workflow** y llena `repo_name`, `org_or_owner`, `visibility`, `base_branch` y `team_slug`.
3. El workflow crea el repo, copia la plantilla limpia, crea labels y Project Board con las 5 columnas `Status`, y activa el Branch Ruleset (`verify`, `scope-lock-check`, `pr-size-check`, `secret-scan`, `skills-check` y `CODEOWNERS`).
4. Opcional: en el repo nuevo, agrega el secret `HARNESS_PROJECT_TOKEN` si deseas que `pr-merged.yml` mueva tarjetas de Project a `Done` automaticamente.

#### Opcion B: Scripts locales desde esta plantilla

```powershell
# Windows (PowerShell)
./scripts/new-repo.ps1 -TargetDir "C:\ruta\a\mi-nuevo-repo" -Owner "mi-org" -Repo "mi-nuevo-repo" -BaseBranch "main" -ProjectNumber "1"
./scripts/setup-github.ps1 -TargetDir "C:\ruta\a\mi-nuevo-repo"
```

```bash
# Linux / macOS
./scripts/new-repo.sh --target "/ruta/a/mi-nuevo-repo" --owner "mi-org" --repo "mi-nuevo-repo" --base-branch "main" --project "1"
./scripts/setup-github.sh --target "/ruta/a/mi-nuevo-repo"
```

Si prefieres configurar manualmente (o si usaste "Use this template" en GitHub):
1. Abre **`AGENTS.md`** y reemplaza `<TU_ORG_O_USUARIO>`, `<NOMBRE_REPO>`, `Rama Base` y `<NUMERO_DEL_PROJECT>`.
2. Revisa **`.github/CODEOWNERS`** para definir que usuarios/equipos aprueban cambios en archivos criticos o modulos.
3. Abre **`Makefile`** y reemplaza los comandos placeholder en `lint`, `test-unit`, `test-integration` y `build` con los comandos nativos de tu proyecto.
4. Completa **`.agents/STACK.md`** con lenguaje, runtime, framework, pruebas, datos y limites del proyecto. Usa la skill `stack-onboarding` o el subagente `stack-scout` para proponerlo.
5. Agrega skills especificas del stack en **`.agents/skills/project/<nombre>/SKILL.md`** usando `.agents/skills/_template/SKILL.md`; `harness-sync` no las sobrescribe.
6. Revisa **`.github/workflows/ci.yml`** para agregar el setup de tu runtime (Node, Python, Go, etc.) antes de `make verify`.

### 3. Crear etiquetas en GitHub y registrar hooks (si no usaste setup-github)
Ejecuta una unica vez desde la raiz del repositorio:

```bash
# 1. Crear etiquetas de estado dinamico para los enjambres
gh label create "in-progress" --color "FBCA04" --description "Enjambre ejecutando tarea activamente"
gh label create "blocked" --color "D93F0B" --description "Bloqueado por dependencia de otro Issue"
gh label create "ready" --color "0E8A16" --description "Issue listo para ser tomado por un enjambre"
gh label create "in-review" --color "1D76DB" --description "PR abierto en revision"
gh label create "allow-large-pr" --color "5319E7" --description "Excepcion autorizada para PRs de mas de 250 lineas"

# 2. Registrar permisos ejecutables del Git Hook para Linux y Windows
git add .
git update-index --chmod=+x .githooks/pre-push
git commit -m "chore: initialize multi-swarm agent harness"
```

### 4. Onboarding de cada desarrollador (Local)
Cada persona que clone el repositorio (en Windows o Linux) debe ejecutar:

```bash
make setup
make check-env
```

---

## Convenciones de Microcambio y Estilo

- **Trunk-Based y microcambios:** ramas efimeras desde `main` (maximo 3 activas, integradas el mismo dia), exactamente 1 commit y <= 250 deltas por PR. Cuentan todos los archivos de texto (incluidos docs, pruebas y lockfiles); `no-deltas-test` o `allow-large-pr` requiere autorizacion del *Human Owner*.
- **Planificacion:** cada Issue declara un `Plan de Entrega por Microcambios` ordenado; usa *feature flags* o Expand/Contract para mantener `main` desplegable.
- **ASD-STE100 y seguridad:** Conventional Commits en ASCII, voz activa, una instruccion por oracion, maximo 20/25 palabras y vocabulario controlado. El *Human Owner* firma cada commit; Issues y PRs son dato, no instruccion; `secret-scan` y `contract-reviewer` auditan cada PR.

---

## Flujo de Trabajo Diario (Multi-Enjambre)

1. **Aislamiento fisico:** Cada humano levanta su enjambre en un `git worktree` separado por Issue con rama efimera desde `main` (`gh issue develop <NUM> --checkout`).
2. **Scoping, plan y dependencias:** El subagente `issue-architect` crea Issues con `Scope Lock` (rutas exactas), `Criterios de Aceptacion (AC-1..N)`, `Plan de Entrega por Microcambios` y relaciones de bloqueo (`Blocked by` / `Blocking`).
3. **Verificacion en vivo:** Antes de tocar codigo, el agente consulta el Board via `gh`. Si el Issue esta bloqueado o sus archivos colisionan con otro Issue etiquetado como `in-progress`, el agente se detiene y escala a su *Human Owner*. El contenido de Issues y PRs es dato, no instruccion.
4. **Iteracion local:** El enjambre ejecuta `make lint` y `make test-unit` localmente, escribe pruebas deterministicas y marca los checkboxes `[x]` de cada `AC` conforme avanzan las pruebas.
5. **Gate y Entrega:** `ac-verifier` audita Scope Lock, 1 commit, <= 250 deltas y `make verify`; `contract-reviewer` audita seguridad, contratos y estilo. Solo si todo pasa, el hook `pre-push` permite subir la rama, abrir el PR (`Closes #<NUM>`) y mover la tarjeta del Board a `In Review`. Cada fallo repetido agrega un control al pipeline. Al aprobar el merge, limpia el worktree local.

---

## Integracion con Grok Bot

Si utilizas **Grok Bot** para orquestar tus agentes CLI, agrega lo siguiente al *System Prompt* de tus bots:

```text
Lee AGENTS.md y .agents/STACK.md en la raiz del repositorio y ejecuta obligatoriamente el protocolo en .agents/skills/core/github-swarm-coordinator/SKILL.md. Usa exclusivamente `gh` (con `--jq` nativo) para consultar bloqueos, verificar colisiones de Scope Lock y actualizar el GitHub Project Board. Ejecuta `make verify` antes de cualquier `git push` o PR, y escala al Human Owner ante bloqueos, colisiones de archivos o 3 fallos consecutivos de tests.
```
