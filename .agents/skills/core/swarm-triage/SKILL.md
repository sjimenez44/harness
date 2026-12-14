---
name: swarm-triage
description: Protocolo operativo para desbloquear Issues cuando cierran sus dependencias y atender feedback de PR o fallos de CI respetando el Scope Lock.
---

# Protocolo de Triage: Desbloqueo y Respuesta a PRs

## Flujo A: Deteccion y Desbloqueo de Issues (`Blocked` -> `Ready`)
Cuando se cierre un Issue o se mergee un PR bloqueante:
1. Lista los issues abiertos con etiqueta `blocked` o que mencionen `Blocked by:`:
   `gh issue list --state open --json number,title,body,labels,assignees`
2. Para cada Issue bloqueado, verifica el estado de los `#<NUM>` listados en `Blocked by` con:
   `gh issue view <NUM> --json state --jq ".state"`
3. Si **todas** sus dependencias estan `CLOSED`:
   - Remueve la etiqueta `blocked`: `gh issue edit <ISSUE> --remove-label "blocked"`.
   - Agrega la etiqueta `ready`: `gh issue edit <ISSUE> --add-label "ready"`.
   - Mueve la tarjeta del Project Board a `Ready` con `gh project item-edit`.
   - Comenta en el Issue mencionando al *Human Owner*: `gh issue comment <ISSUE> --body "Dependencias resueltas. Issue desbloqueado y movido a Ready para @<human-owner>."`

## Flujo B: Respuesta a Feedback de PR o Fallos de CI
Cuando un PR en `In Review` reciba comentarios de `CODEOWNERS` o falle `verify` / `scope-lock-check` / `pr-size-check` / `secret-scan`:
1. Lee los comentarios y checks del PR:
   `gh pr view <PR_NUM> --json reviews,comments,statusCheckRollup`
2. Verifica si la correccion solicitada cae dentro del `Scope Lock` del Issue vinculado:
   - Si esta dentro del scope: aplica los cambios en el worktree del Issue.
   - Si exige tocar archivos fuera del scope: **detente y escala al Human Owner** antes de editar.
3. Sincroniza contra la rama base (`git fetch origin && git rebase origin/<RAMA_BASE>`), ejecuta `make verify` en local y confirma salida `0`.
4. Sube los cambios (`git push`) y responde en el PR resumiendo las correcciones aplicadas.
5. Tras el merge, elimina el worktree (`git worktree remove <RUTA>`) y la rama local (`git branch -d <RAMA>`).

## Flujo C: Fallo en Produccion o en `main`
1. Si `main` queda rojo, corrige o revierte el microcambio de inmediato; no acumules cambios.
2. Crea un Issue para agregar una prueba de regresion y un control determinista al pipeline que impida la misma falla.
3. Corrige con otro microcambio (1 commit, <= 250 deltas) con su Issue, revision y `make verify`.
