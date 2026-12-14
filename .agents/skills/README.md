# Catalogo de Skills

## Reglas de carga
1. Lee siempre `AGENTS.md` y `.agents/STACK.md`.
2. Carga las skills `core/` obligatorias para la tarea.
3. Carga solo las skills `project/` que correspondan al stack y al modulo activo.
4. Si no existe skill aplicable, detente, reporta el vacio y propone una nueva skill al *Human Owner*.
5. Prioridad ante conflicto: `AGENTS.md` > `.agents/STACK.md` > skill de proyecto > conveniencia local.

## Skills core (sincronizadas por harness-sync)
- `github-swarm-coordinator`: coordinacion de Issues, Scope Lock y Project Board.
- `swarm-triage`: desbloqueo de Issues, feedback de PR y fallos de CI o `main`.
- `harness-sync`: actualizacion de HARNESS_VERSION sin pisar el proyecto.
- `microchange-delivery`: planificar y entregar 1 commit y <= 250 deltas bajo Trunk-Based, feature flags y Expand/Contract.
- `security-baseline`: secretos, dependencias fijadas, minimo privilegio y contenido no confiable.
- `testing-baseline`: pruebas deterministicas junto al codigo, sin red ni estado global.
- `docs-asd-ste100`: redaccion clara ASCII, commits convencionales y revision de docs.
- `stack-onboarding`: detectar stack y proponer `STACK.md` y skills de proyecto.

## Skills de proyecto (propiedad del repo, no se sincronizan)
Consulta `.agents/skills/project/README.md` y crea cada skill en `project/<nombre>/SKILL.md` usando `_template/SKILL.md`.
Cada skill debe tener frontmatter `name` y `description` con disparadores claros.
