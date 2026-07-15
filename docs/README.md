---
type: navigation
stage: foundation
status: in-review
tags:
  - speccraft
  - sdd
  - clean-architecture
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
---

# Documentación SpecCraft

Este directorio adopta Spec-Driven Development y Clean Architecture de forma
retroactiva para `shinobi-electron-v1`. El código ya existía antes de esta
documentación; por eso la spec inicial permanece `In review` y la evidencia QA
registra con honestidad qué falta validar.

## Fundación

- [[00-project-constitution|Constitución del proyecto]]
- [[01-product-spec|Product spec]]
- [[02-roadmap|Roadmap estratégico]]
- [[03-clean-map|Mapa Clean Architecture]]
- [[2026-07-poc-tecnico-v1|Ciclo activo: PoC técnico v1]]

## Especificación

- [[001-integracion-shinobi-codeproject-ai-rpi5|001 — Integración Shinobi + CodeProject.AI en Raspberry Pi 5]]

## Decisiones

- [[001-compose-tres-servicios|ADR-001 — Compose con tres servicios]]
- [[002-plugin-parcheado-versiones-fijadas|ADR-002 — Plugin parcheado y versiones fijadas]]
- [[003-github-dockerhub-distribucion-arm64|ADR-003 — GitHub y Docker Hub para distribución ARM64]]

## Validación

- [[001-integracion-shinobi-codeproject-ai-implementation|Memoria de implementación]]
- [[001-integracion-shinobi-codeproject-ai-checklist|Checklist de aceptación]]
- [[QA-2026-07-14-deteccion-objetos-camara|QA end-to-end pendiente]]

## Regla de estado

La integración no está cerrada mientras no exista una detección proveniente de
una cámara real que pueda correlacionarse entre CodeProject.AI y la interfaz de
Shinobi en una Raspberry Pi 5 con Ubuntu Server 24.04 ARM64.
