---
name: docs-asd-ste100
description: Redacta documentacion y commits en ASCII con estilo ASD-STE100: voz activa, oraciones cortas y vocabulario controlado.
---

# Documentacion y Estilo ASD-STE100

## Cuando usar
- Al crear o editar documentacion, mensajes de commit, descripciones de Issue o PR.

## Reglas
1. Escribe 100% ASCII; no uses tildes, enes ni simbolos tipograficos.
2. Usa voz activa y di quien ejecuta la accion.
3. Escribe una instruccion por oracion.
4. Usa maximo 20 palabras por oracion en pasos y 25 en texto descriptivo.
5. Usa maximo 6 oraciones por parrafo.
6. Usa una sola palabra por concepto y evita sinonimos en acciones criticas.
7. No cambies el significado tecnico al simplificar; conserva el alcance exacto.
8. En commits usa Conventional Commits: `feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `test:` o `ci:`.
9. Un linter o agente propone cambios; una persona revisa que no se altere el contrato.

## Salida esperada
- Texto final ASCII, legible y fiel al significado original.
