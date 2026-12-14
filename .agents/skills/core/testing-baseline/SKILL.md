---
name: testing-baseline
description: Escribe y valida pruebas deterministicas junto al codigo fuente, sin red ni estado global compartido.
---

# Pruebas Base

## Cuando usar
- Al implementar o corregir comportamiento y antes de declarar un AC como completado.

## Reglas
1. Ubica las pruebas junto al codigo fuente que cubren.
2. Usa el framework y las utilidades definidas en `.agents/STACK.md`.
3. Prohibido depender de Internet, servicios externos o estado global compartido.
4. Usa datos locales por prueba, fakers o utilidades estandar en lugar de mocks globales.
5. Cada prueba valida un comportamiento observable y un caso borde o de error.
6. Cada AC del Issue debe tener evidencia de prueba.
7. Valida cobertura o resultados en local con los targets del `Makefile`.
8. Si una prueba es flaky, corrige la causa antes de repetirla o aumentar timeouts.

## Salida esperada
- Pruebas agregadas, comando ejecutado y resultado.
