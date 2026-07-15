---
type: adr
stage: decision
status: accepted-retroactively
tags:
  - speccraft
  - sdd
  - clean-architecture
  - adr
  - distribution
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
  spec: "[[001-integracion-shinobi-codeproject-ai-rpi5]]"
---

# ADR-003 — GitHub como fuente y Docker Hub como artefacto ARM64

## Metadata

- **Fecha:** 2026-07-14.
- **Estado:** Accepted retroactively.
- **DRI:** Guille.
- **Spec relacionada:** [[001-integracion-shinobi-codeproject-ai-rpi5]].

## Contexto

Construir Shinobi y sus dependencias directamente en cada Raspberry Pi consume
tiempo, espacio de caché y red. A la vez, publicar solo una imagen oculta el
Compose, el parche, decisiones y procedimientos necesarios para operar el stack.

## Decisión

- Mantener código, configuración y documentación en
  `github.com/memoo77/shinobi-electron-v1`.
- Publicar la imagen ARM64 en
  `gcortesvargas/shinobi-electron-v1` en Docker Hub.
- Consumir desde Compose la etiqueta fija `v1`, no `latest`.
- Conservar el Dockerfile y parche en GitHub para auditoría/reconstrucción.
- Incluir etiquetas OCI que enlazan GitHub y Docker Hub.
- Mantener `.env` fuera de Git y de la imagen.

Digest registrado para la imagen validada antes de esta adopción documental:

```text
sha256:ce4928d0f8c0e7d5148c1a2c80d65309e0e01d9e90c1bd99eb463475b57d6f41
```

## Alternativas consideradas

- **Enviar únicamente un `.tar.gz`:** simple, pero sin historial, revisión ni
  fuente canónica.
- **Publicar únicamente en Docker Hub:** facilita el pull, pero pierde contexto
  operativo y trazabilidad del parche.
- **Construir siempre en la Raspberry Pi:** evita confiar en una imagen propia,
  pero consume recursos y aumenta variabilidad.

## Consecuencias

Positivas:

- El socio puede clonar, configurar y hacer pull sin compilar Shinobi.
- La fuente y el artefacto quedan vinculados y versionados.
- Las instalaciones usan una etiqueta reproducible.
- El repositorio puede alojar specs, ADRs y evidencia QA.

Negativas o tradeoffs:

- GitHub y Docker Hub son dependencias externas de distribución.
- La etiqueta `v1` todavía es técnicamente mutable; el digest debe registrarse
  cuando una validación requiera identidad exacta.
- Publicar una nueva imagen exige coordinar código, metadata y documentación.
- Un repositorio público requiere evitar datos de cámaras y secretos.

## Criterios de reconsideración

Revisar cuando exista CI multi-arquitectura, un registro privado, firma de
artefactos, versionado semántico o un sistema de despliegue de flota. El modelo
futuro debe preservar trazabilidad entre fuente, build y dispositivo.
