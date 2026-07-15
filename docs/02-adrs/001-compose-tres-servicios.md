---
type: adr
stage: decision
status: accepted-retroactively
tags:
  - speccraft
  - sdd
  - clean-architecture
  - adr
  - docker
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
  spec: "[[001-integracion-shinobi-codeproject-ai-rpi5]]"
---

# ADR-001 — Compose con tres servicios separados

## Metadata

- **Fecha:** 2026-07-14.
- **Estado:** Accepted retroactively.
- **DRI:** Guille.
- **Spec relacionada:** [[001-integracion-shinobi-codeproject-ai-rpi5]].

## Contexto

Shinobi, MariaDB y CodeProject.AI tienen ciclos de vida, persistencia,
healthchecks y necesidades de actualización distintas. La integración debe ser
transportable a Raspberry Pi 5 sin instalar estos componentes directamente en
el host.

## Decisión

Usar Docker Compose con tres servicios separados:

- MariaDB 10.11 en una red backend interna.
- CodeProject.AI 2.9.7 en backend y frontend, publicado solo en localhost.
- Shinobi en ambas redes y publicado en la LAN.

Cada servicio tiene healthcheck y volumen persistente. Shinobi depende de que
MariaDB y CodeProject.AI estén saludables. El proyecto tiene nombre fijo
`shinobi-electron-v1` para mantener volúmenes identificables.

## Alternativas consideradas

- **Instalación directa en Ubuntu:** reduce capas, pero mezcla dependencias y
  dificulta reproducibilidad y limpieza.
- **Una imagen monolítica:** simplifica un comando, pero acopla procesos,
  persistencia y actualizaciones sin aislamiento.
- **Servicios administrados externos:** elimina parte de la carga del host, pero
  introduce dependencia de red, costo y un alcance distinto al PoC local.

## Consecuencias

Positivas:

- Responsabilidades, salud y logs quedan separados.
- El despliegue es portable y los datos sobreviven a recrear contenedores.
- CodeProject.AI no necesita exponerse a la LAN.
- Cada dependencia puede diagnosticarse de forma independiente.

Negativas o tradeoffs:

- Las imágenes ocupan varios GB y requieren Docker en el host.
- Los volúmenes necesitan estrategia explícita de respaldo.
- El orden saludable no cubre todos los eventos del ciclo de vida de monitores.
- El volumen general de Shinobi aún mezcla responsabilidades de almacenamiento.

## Criterios de reconsideración

Revisar si la medición en Raspberry Pi demuestra que Docker impide cumplir el
rendimiento requerido, si se adopta almacenamiento/DB externos o si un modelo de
flota exige un orquestador diferente. Esa decisión requerirá una nueva ADR.
