---
name: stack-onboarding
description: Detecta el stack del repositorio y propone o actualiza STACK.md y las skills de proyecto sin escribir codigo de negocio.
---

# Onboarding de Stack

## Cuando usar
- Al iniciar un repositorio derivado o al adoptar un lenguaje, framework o base de datos nueva.
- No usar para implementar funcionalidades.

## Flujo
1. Inspecciona manifiestos y configuracion: package.json, pyproject.toml, go.mod, Cargo.toml, Dockerfile, CI y Makefile.
2. Detecta lenguaje, runtime, gestor de paquetes, framework, pruebas, linter, build, datos y despliegue.
3. Completa `.agents/STACK.md` con comandos reales detras de los targets del `Makefile`.
4. Propone skills en `.agents/skills/project/<nombre>/SKILL.md` solo para conocimiento especifico del stack.
5. No dupliques reglas de microcambio, seguridad o pruebas; referencialas.
6. Presenta la propuesta al *Human Owner* y espera aprobacion antes de ampliar el alcance.
7. Si falta informacion, deja marcadores explicitos y pregunta; no inventes comandos.

## Salida esperada
- `STACK.md` actualizado y lista de skills de proyecto propuestas con su disparador.
