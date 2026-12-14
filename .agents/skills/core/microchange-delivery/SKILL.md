---
name: microchange-delivery
description: Planifica y entrega un microcambio de 1 commit y <= 250 deltas bajo Trunk-Based Development, feature flags y Expand/Contract.
---

# Entrega de Microcambios

## Cuando usar
- Antes de planificar un Issue, dividir una tarea o preparar un commit o PR.
- No usar para cambios masivos; requieren excepcion autorizada del *Human Owner*.

## Flujo
1. Lee `.agents/STACK.md`, el Issue y su `Plan de Entrega por Microcambios`.
2. Divide el trabajo en pasos que dejen `main` desplegable.
3. Empieza por lo que nada usa: tipos, funciones con pruebas y campos nuevos.
4. Agrega consumidores y al final activa con feature flag o retira la forma anterior.
5. Para APIs o datos usa Expand/Contract: forma nueva, migrar consumidores, retirar anterior.
6. Agrupa el paso en 1 commit Conventional Commits en ASCII (ASD-STE100).
7. Cuenta deltas con `git diff --numstat <BASE_REF>...HEAD`; todos los archivos de texto cuentan.
8. Ejecuta `make verify` y confirma que `main` sigue verde.

## Reglas
- Si superas 250 deltas, divide en otro microcambio o pide autorizacion al *Human Owner*.
- Nunca agregues `no-deltas-test` por iniciativa propia.
- Las ramas viven horas y se integran el mismo dia.
