---
type: validation
stage: validation
status: incomplete
tags:
  - speccraft
  - sdd
  - clean-architecture
  - validation
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
  spec: "[[001-integracion-shinobi-codeproject-ai-rpi5]]"
  manual_qa: "[[QA-2026-07-14-deteccion-objetos-camara]]"
---

# Checklist de aceptación — Integración Shinobi + CodeProject.AI

## Identificación

- **Feature:** detección de objetos end-to-end con una cámara.
- **Spec:** [[001-integracion-shinobi-codeproject-ai-rpi5]].
- **QA:** [[QA-2026-07-14-deteccion-objetos-camara]].
- **DRI:** Guille.
- **Fecha de revisión inicial:** 2026-07-14.

## Spec

- [x] Describe el comportamiento implementado y el comportamiento pendiente.
- [x] El objetivo es observable y verificable.
- [x] Los criterios de aceptación están actualizados.
- [x] Alcance y no objetivos son explícitos.
- [x] Las preguntas abiertas no bloquean la ejecución.
- [x] Los cambios previos están documentados.
- [ ] Guille aprobó humanamente la spec.

## Memoria de implementación

- [x] Los archivos cambiados están listados por responsabilidad.
- [x] La razón de cada cambio significativo está registrada.
- [x] La adopción retroactiva figura como desviación de proceso.
- [x] La deuda y specs candidatas están enlazadas.

## Clean Architecture

- [x] Las invariantes operativas están separadas de data y presentación.
- [x] La presentación no define por sí sola el éxito del detector.
- [x] MariaDB, API, volúmenes y registros están tratados como detalles externos.
- [x] Los acoplamientos con Shinobi/plugin/CodeProject.AI están documentados.
- [x] La arquitectura es proporcional al PoC de una cámara.

## Pruebas

- [ ] Existe evidencia del flujo principal en Raspberry Pi 5 con Ubuntu.
- [x] La inferencia directa cubre el contrato backend básico.
- [x] Se validaron build, Compose, shell y JSON.
- [ ] Se verificó persistencia en el hardware objetivo.
- [ ] Se verificó que el evento visible provenga de CodeProject.AI.

No se añadió framework de tests porque el repositorio es un paquete de
infraestructura y no tenía un patrón de pruebas. Las comprobaciones son estáticas,
de build, API y QA manual reproducible.

## Artefacto QA

- [x] Existe QA para el cambio conductual.
- [x] El QA tiene veredicto explícito: `Not validated`.
- [ ] Backend de cámara real produjo el resultado correcto en Ubuntu.
- [ ] Frontend mostró el resultado correcto.
- [ ] Backend y frontend se correlacionaron con la misma fuente de verdad.
- [x] Los hallazgos restantes están clasificados como pendientes o deuda futura.

## Demo

- [ ] La demo cubre el comportamiento principal.
- [ ] Muestra estado inicial y resultado esperado.
- [ ] Verifica los criterios de aceptación físicos.
- [x] Las dependencias manuales están documentadas.

## Replan

- [x] Los aprendizajes están registrados.
- [x] La deuda técnica aceptada es explícita.
- [x] Las próximas decisiones están documentadas.
- [x] Las mejoras grandes son candidatas a nuevas specs.

## Decisión de cierre

- [ ] Aprobado para cerrar.
- [x] Requiere validación física y aprobación antes de cerrar.

Notas: no convertir la falta de QA en una advertencia aceptada sin decisión
explícita de Guille.
