---
name: Swarm Task
about: Plantilla estandar de Issue para coordinacion multi-enjambre
title: "[TASK] "
labels: ""
assignees: ""
---

## Contexto Tecnico y Objetivo
[Descripcion detallada del problema, comportamiento esperado y arquitectura involucrada]

## Scope Lock (Mapa de Impacto)
- **Modulos / Paths autorizados:** `src/modulo/*`, `src/archivo.ext`
- **Contratos compartidos modificados:** `None` / `[Nombre de interfaz/esquema]`

## Criterios de Aceptacion (Verificables)
- [ ] **AC-1:** [Comportamiento especifico y comprobable mediante test]
- [ ] **AC-2:** [Manejo de casos borde / errores]
- [ ] **AC-3:** `make verify` ejecutado con exito (lint, unit, integration y build).

## Grafo de Dependencias y Responsable
- **Human Owner:** @usuario-github
- **Parent Issue:** #<NUM> (o `None`)
- **Blocked by:** #<NUM> (o `None`)
- **Blocking:** #<NUM> (o `None`)
