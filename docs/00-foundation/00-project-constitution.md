---
type: foundation
stage: foundation
status: in-review
tags:
  - speccraft
  - sdd
  - clean-architecture
  - foundation
  - constitution
links:
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
---

# Constitución del proyecto

## Propósito

Definir la misión, principios y reglas de trabajo de `shinobi-electron-v1`
durante su etapa de prueba técnica. Esta constitución evita confundir evidencia
parcial con soporte productivo y deja memoria para las decisiones futuras.

## Misión

Comprender y validar de extremo a extremo cómo ejecutar Shinobi DVR, MariaDB y
CodeProject.AI en una Raspberry Pi 5 ARM64, incluida la detección de objetos de
una cámara real visible desde Shinobi.

La misión actual es aprender y cerrar el PoC técnico. Construir un sistema
replicable para múltiples Raspberry Pi será una iniciativa posterior con su
propia especificación.

## Resumen de defensa guiada

- **Inferencia del repositorio:** paquete Docker Compose transportable para
  ejecutar videovigilancia con IA en Raspberry Pi 5.
- **Intención confirmada por el usuario:** prueba técnica para comprender el
  proceso completo antes de diseñar un modelo replicable a múltiples equipos.
- **Problema defendido:** la integración depende de versiones, red, orden de
  arranque, configuración de monitor y comportamiento del plugin que deben
  entenderse y verificarse, no quedar como conocimiento informal.
- **Usuarios reales:** Guille y su socio como evaluadores y operadores técnicos.
- **Principio rector:** arquitectura mantenible antes que nuevas
  funcionalidades.
- **Restricciones:** ARM64, Raspberry Pi 5, CPU limitada, almacenamiento local
  reducido, dependencias upstream y operación dentro de LAN o VPN.
- **Deuda a evitar:** secretos versionados, afirmaciones de soporte sin QA,
  pasos manuales sin documentar y crecimiento hacia flota antes de cerrar el
  flujo de una cámara.

## Usuarios y partes interesadas

- **DRI técnico y documental:** Guille.
- **Evaluador secundario:** socio de Guille con una Raspberry Pi 5 propia.
- **Futuro usuario posible:** persona responsable de provisionar y operar varias
  Raspberry Pi; no forma parte del alcance actual.

## Principios

1. La arquitectura mantenible tiene prioridad sobre agregar funcionalidades.
2. Las afirmaciones de compatibilidad requieren evidencia reproducible.
3. Los secretos pertenecen al entorno de cada instalación, nunca a Git o a la
   imagen Docker.
4. Las dependencias externas, parches y pasos manuales deben quedar trazables.
5. El PoC se mantiene pequeño: una Raspberry Pi, una cámara y un flujo
   end-to-end observable.
6. Los servicios no se exponen directamente a Internet; el acceso remoto debe
   usar una red privada o VPN.

## Plataformas y restricciones operativas

- Ubuntu Server 24.04 LTS ARM64 es el baseline elegido para cerrar el PoC.
- Raspberry Pi OS 64-bit es una plataforma candidata, no validada.
- Un QA satisfactorio en Ubuntu basta para cerrar esta prueba técnica, pero no
  autoriza a declarar Raspberry Pi OS como soportado.
- Los 64 GB del sistema son suficientes para el stack y pruebas breves, no para
  retención sostenida de video. El diseño de almacenamiento en SSD queda fuera
  de la spec inicial.
- La detección usa CPU y movimiento como prefiltro; no se promete rendimiento
  multi-cámara.
- Las dependencias npm upstream reportan vulnerabilidades conocidas. No se
  aplican actualizaciones automáticas sin repetir la validación de integración.

## Reglas de trabajo SDD

- Toda funcionalidad mediana o grande requiere una spec antes de implementarse.
- Solo una persona puede mover una spec a `Approved`.
- No se implementan specs nuevas antes de `Approved`.
- Los no objetivos deben ser explícitos para proteger el alcance.
- Cada criterio de aceptación debe ser observable o verificable.
- Todo cambio conductual requiere un artefacto QA separado de la memoria de
  implementación.
- Una spec solo se cierra con implementación, validación, veredicto QA y replan.
- El roadmap es una brújula estratégica, no un tablero de tareas.

## Reglas Clean Architecture

- Las invariantes operativas se documentan como dominio y no se esconden en la
  UI o en comandos incidentales.
- MariaDB, Docker, CodeProject.AI y los registros son detalles externos.
- Shinobi Web presenta y opera el flujo, pero no redefine las condiciones de
  éxito del PoC.
- Los límites crecen desde casos reales validados, no desde una flota futura
  todavía indefinida.

## Decisiones existentes

- [[001-compose-tres-servicios|Tres servicios separados mediante Compose]].
- [[002-plugin-parcheado-versiones-fijadas|Plugin parcheado y revisiones fijadas]].
- [[003-github-dockerhub-distribucion-arm64|GitHub como fuente y Docker Hub como artefacto]].
- CodeProject.AI se limita a localhost; Shinobi se publica en la LAN.
- El monitor utiliza detección de movimiento como prefiltro de objetos.

## Definición de terminado

- [ ] La spec describe el comportamiento final.
- [ ] Se revisó la separación domain/data/presentation.
- [ ] La memoria de implementación registra qué cambió, dónde y por qué.
- [ ] La validación fue ejecutada o justificada explícitamente.
- [ ] El QA requerido tiene veredicto y clasifica los hallazgos restantes.
- [ ] Existe una demostración reproducible.
- [ ] El replan registra aprendizajes, deuda y próximas decisiones.
