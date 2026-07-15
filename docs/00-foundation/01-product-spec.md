---
type: foundation
stage: foundation
status: in-review
tags:
  - speccraft
  - sdd
  - clean-architecture
  - foundation
  - product
links:
  constitution: "[[00-project-constitution]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
---

# Product spec

## Resumen

`shinobi-electron-v1` es un PoC técnico distribuido mediante GitHub y Docker
Hub. Combina Shinobi DVR, MariaDB y CodeProject.AI en ARM64, con un parche
acotado para conectar el plugin oficial de Shinobi con los módulos de detección
de objetos de CodeProject.AI 2.9.x.

## Intención confirmada

- **Inferencia del repositorio:** instalación reproducible para Raspberry Pi 5.
- **Intención confirmada:** entender y validar el proceso completo antes de
  diseñar un producto replicable a múltiples Raspberry Pi.
- **Problema principal:** demostrar que una cámara real puede recorrer el flujo
  Shinobi → plugin → CodeProject.AI → evento visible en Shinobi, conservando
  configuración y límites de red.
- **Criterio de éxito:** Guille o su socio clona el repositorio en una Raspberry
  Pi 5 con Ubuntu Server 24.04 ARM64, levanta el stack y observa una detección de
  objetos real en Shinobi.
- **Usuarios confirmados:** Guille y su socio como evaluadores técnicos.
- **Flujos actuales confirmados:** configuración de secretos, arranque de
  Compose, alta de cámara, activación de detección, reinicio inicial del plugin y
  revisión de logs/API.
- **Brecha actual:** backend, plugin e inferencia directa fueron comprobados,
  pero no existe evidencia del evento end-to-end visible desde una cámara real
  en una Raspberry Pi física.

## Usuarios

### Evaluador técnico

Instala, configura y diagnostica el stack; puede operar Docker, editar `.env`,
agregar cámaras y revisar logs.

### Operador de la prueba

Accede a Shinobi, observa la cámara y confirma que la detección de objetos sea
visible y correlacionable con la respuesta del backend.

El instalador de una futura flota no está definido todavía.

## Problema

La integración funciona mediante componentes externos con contratos y ciclos de
arranque distintos. Sin una prueba reproducible, no se puede saber si una falla
pertenece a la cámara, Shinobi, el plugin, Docker, CodeProject.AI o los recursos
de la Raspberry Pi.

## Criterios de éxito del producto actual

- Los tres contenedores quedan saludables en Ubuntu Server 24.04 ARM64.
- CodeProject.AI inicia un módulo `ObjectDetection...`.
- El Worker del plugin se conecta después de crear el primer monitor.
- Una cámara real provoca inferencia y un evento visible en Shinobi.
- Backend y UI se correlacionan por monitor, tiempo y objeto detectado.
- La configuración persiste tras reiniciar el stack.
- No se versionan secretos y CodeProject.AI no se expone a la LAN.

## Estado actual

- Repositorio público con Compose, Dockerfile, parche, configuración y README.
- Imagen ARM64 pública `gcortesvargas/shinobi-electron-v1:v1`.
- Construcción ARM64 y validaciones estáticas completadas.
- Comunicación Shinobi → CodeProject.AI y carga de YOLO comprobadas.
- Inferencia directa comprobada con una imagen de prueba.
- Reinicio de Shinobi identificado como requisito después del primer monitor.
- Prueba física Ubuntu y evidencia visual end-to-end pendientes.

## Dirección deseada

1. Cerrar el PoC de una cámara en Ubuntu Server 24.04.
2. Estabilizar decisiones de almacenamiento, seguridad y rendimiento.
3. Especificar por separado un modelo repetible para múltiples Raspberry Pi 5.

La dirección futura no presupone todavía aprovisionamiento, administración
central ni una cantidad de cámaras.

## Flujos principales

1. Clonar GitHub, crear `.env`, descargar imágenes y levantar Compose.
2. Acceder a Shinobi, cambiar credenciales, agregar una cámara y habilitar el
   detector con movimiento como prefiltro.
3. Reiniciar Shinobi, provocar movimiento y correlacionar inferencia backend con
   el evento visible.
4. Reiniciar el stack y confirmar persistencia.

## Roadmap

Roadmap estratégico: [[02-roadmap]].

## Fuera de alcance

- Despliegue automático de varias Raspberry Pi.
- Operación multi-cámara y benchmarks de capacidad.
- Diseño definitivo de SSD, retención o respaldo.
- Dashboard central y observabilidad de flota.
- Exposición directa del servicio a Internet.
- Declarar Raspberry Pi OS como validado.
- Remediar dependencias upstream sin una spec y una nueva validación.

## Supuestos

- La cámara usada para QA ya es accesible por Shinobi en la red local.
- La Raspberry Pi 5 dispone de refrigeración y sistema ARM64.
- El operador conoce la URL y credenciales de su cámara; no se documentan en Git.
- Una sola plataforma validada basta para cerrar el PoC, pero no para prometer
  compatibilidad con la otra plataforma candidata.
