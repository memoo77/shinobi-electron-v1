---
type: foundation
stage: foundation
status: in-review
tags:
  - speccraft
  - sdd
  - clean-architecture
  - foundation
  - roadmap
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  clean_map: "[[03-clean-map]]"
---

# Roadmap estratégico

## Propósito

Orientar la evolución desde una integración técnicamente prometedora hacia una
base comprendida y eventualmente replicable. Este archivo no es un tablero de
tareas; los estados operativos viven en las specs.

## Visión

Construir conocimiento verificable sobre videovigilancia con detección de
objetos en Raspberry Pi 5 y usarlo, después del PoC, para decidir un modelo de
instalación repetible y mantenible.

## Estado actual

La imagen ARM64 y el backend de integración funcionan en el ambiente local. El
repositorio y Docker Hub permiten distribuir el stack. Aún falta validar en una
Raspberry Pi 5 física con Ubuntu Server 24.04 que una cámara real genera una
detección visible y persistente en Shinobi.

## Principios de priorización

1. Evidencia end-to-end antes de ampliar alcance.
2. Arquitectura mantenible antes de nuevas funcionalidades.
3. Seguridad, almacenamiento y recursos se consideran antes de escalar.
4. Cada afirmación de soporte se limita al ambiente realmente probado.
5. Los problemas futuros grandes se convierten en specs, no en agregados a la
   spec inicial.

## Fases macro

### 1. Cerrar el PoC técnico de una cámara — activa

- **Problema que resuelve:** confirmar que todos los componentes se conectan en
  hardware y sistema operativo objetivo.
- **Finalizado:** imagen ARM64, parche, distribución, backend e inferencia
  directa.
- **Falta:** QA físico Ubuntu, evento visible y consistencia backend ↔ UI.
- **Deuda aceptada:** reinicio manual tras el primer monitor y dependencias
  upstream vulnerables dentro de una LAN/VPN.

### 2. Estabilizar la base operativa — futura

- Elegir almacenamiento y retención en SSD.
- Medir latencia, temperatura y carga con el número de cámaras que se defina.
- Definir actualización, respaldo, recuperación y acceso remoto seguro.
- Validar Raspberry Pi OS solo si sigue siendo una plataforma necesaria.

Esta fase requiere nuevas specs; no comienza automáticamente al cerrar el PoC.

### 3. Diseñar el modelo replicable multi-Raspberry — futura

- Defender usuarios, escala y características del modelo replicable.
- Especificar aprovisionamiento, configuración por dispositivo y actualización.
- Decidir observabilidad, inventario, seguridad y operación centralizada.

No se elige tecnología de flota hasta conocer los resultados y deuda de las dos
fases anteriores.

## Regla para el próximo ciclo

Cerrar primero el ciclo [[2026-07-poc-tecnico-v1]]. Cada pendiente se evaluará
como mover, descartar, reformular o aceptar como deuda. La siguiente spec se
elige por el mayor riesgo operativo observado, no por la funcionalidad más
atractiva.

## Criterios para elegir la próxima spec

- El PoC tiene veredicto QA y evidencia reproducible.
- El problema siguiente fue observado o defendido por los usuarios.
- El alcance cabe en un contrato verificable.
- Sus dependencias y riesgos están explícitos.
- No mezcla almacenamiento, flota, seguridad y rendimiento en una sola entrega.

## Ciclos

- **Actual:** [[2026-07-poc-tecnico-v1]].
- **Cerrados:** ninguno.

## Dependencias estratégicas

- Disponibilidad de una Raspberry Pi 5 con Ubuntu Server 24.04 ARM64.
- Cámara accesible por red y compatible con Shinobi/FFmpeg.
- Disponibilidad de las imágenes de Docker Hub y del modelo de CodeProject.AI.
- Tiempo para ejecutar y registrar QA físico.

## Riesgos estratégicos

- Rendimiento insuficiente del detector en CPU para el uso futuro.
- Desgaste o falta de capacidad de almacenamiento local.
- Vulnerabilidades heredadas y versiones upstream antiguas.
- Acoplamiento al plugin y APIs de terceros.
- Falsas expectativas al confundir imagen ARM64 con soporte validado en todos
  los sistemas ARM64.
- Conocimiento operacional concentrado en pasos manuales.

## Decisiones pendientes

- Capacidad de SSD y política de retención después del PoC.
- Cantidad y resolución de cámaras del modelo futuro.
- Necesidad real de soportar Raspberry Pi OS además de Ubuntu.
- Estrategia de acceso remoto, actualización y recuperación.
- Requisitos de inventario y observabilidad para una futura flota.

## Nota de arquitectura

Los límites actuales están en [[03-clean-map]]. El diseño de flota no debe
introducirse en esos límites hasta existir una spec aprobada.
