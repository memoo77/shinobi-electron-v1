---
type: spec
stage: specification
status: in-review
tags:
  - speccraft
  - sdd
  - clean-architecture
  - spec
  - object-detection
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  cycle_roadmap: "[[2026-07-poc-tecnico-v1]]"
  clean_map: "[[03-clean-map]]"
  implementation_log: "[[001-integracion-shinobi-codeproject-ai-implementation]]"
  manual_qa: "[[QA-2026-07-14-deteccion-objetos-camara]]"
---

# 001 — Integración Shinobi + CodeProject.AI en Raspberry Pi 5

## Metadata

- **Nombre:** detección de objetos end-to-end con una cámara.
- **Estado:** In review.
- **DRI:** Guille.
- **Fecha:** 2026-07-14.
- **Proyecto:** shinobi-electron-v1.
- **Naturaleza:** spec retroactiva; la implementación precede la adopción SDD.

Enlaces de fundación:

- Constitución: [[00-project-constitution]]
- Product spec: [[01-product-spec]]
- Roadmap: [[02-roadmap]]
- Ciclo: [[2026-07-poc-tecnico-v1]]
- Clean map: [[03-clean-map]]

Regla de estado: esta spec requiere aprobación humana antes de pasar a
`In validation`. La implementación existente no equivale a aprobación ni a
cierre.

## Contexto

Shinobi y CodeProject.AI tienen imágenes ARM64, pero el plugin oficial de
Shinobi no reconoce correctamente todos los IDs y rutas de módulos de
CodeProject.AI 2.9.x. Además, el Worker del plugin puede no iniciarse si Shinobi
arranca con una base vacía antes de que exista el primer monitor.

Ya existe una imagen parcheada, un Compose de tres servicios y evidencia de
comunicación backend. Falta demostrar el comportamiento observable completo en
una Raspberry Pi física con una cámara real.

## Objetivo

Permitir que Guille o su socio clone el repositorio en una Raspberry Pi 5 con
Ubuntu Server 24.04 ARM64, configure una cámara y observe en Shinobi un evento de
objeto que pueda correlacionarse con la inferencia realizada por CodeProject.AI.

## No objetivos

- Soportar varias cámaras o definir capacidad máxima.
- Diseñar almacenamiento, retención o respaldos en SSD.
- Automatizar el aprovisionamiento de múltiples Raspberry Pi.
- Crear dashboard, inventario u observabilidad central.
- Validar Raspberry Pi OS en este ciclo.
- Exponer Shinobi o CodeProject.AI directamente a Internet.
- Actualizar automáticamente dependencias upstream vulnerables.
- Eliminar todos los pasos manuales del primer arranque.

## Usuarios afectados

- **Usuario principal:** evaluador técnico que instala y diagnostica el stack.
- **Usuario secundario:** operador que observa cámara y eventos en Shinobi.
- **Roles/permisos relevantes:** superusuario inicial para crear cuentas y
  usuario Shinobi con permisos sobre el monitor de prueba.

## Alcance

- Raspberry Pi 5 ARM64 con Ubuntu Server 24.04 LTS.
- Una cámara que Shinobi pueda leer mediante FFmpeg/RTSP u otro protocolo ya
  compatible.
- MariaDB, CodeProject.AI y Shinobi administrados por Docker Compose.
- Plugin `codeproject-ai-1-0-0` con parche de compatibilidad.
- Movimiento de Shinobi como prefiltro de inferencia.
- Persistencia de usuario, monitor, configuración, módulos y datos del stack.
- Distribución por GitHub y Docker Hub con etiqueta fija `v1`.

## Criterios de aceptación

### Evidencia ya disponible

- [x] La imagen personalizada se construye como ARM64.
- [x] Compose resuelve MariaDB, CodeProject.AI `rpi64-2.9.7` y la imagen `v1`.
- [x] Shinobi puede consultar la lista de módulos de CodeProject.AI.
- [x] `ObjectDetectionYOLOv5-6.2` se carga y una inferencia directa devuelve
  predicciones.
- [x] Después de reiniciar Shinobi con un monitor existente, el Worker informa
  `Connected to plugin`.

### Evidencia requerida para cerrar

- [ ] En Ubuntu Server 24.04 ARM64, los tres servicios quedan `healthy`.
- [ ] El superusuario inicial fue reemplazado y `.env` usa secretos propios.
- [ ] CodeProject.AI solo responde mediante `127.0.0.1:32168` en el host.
- [ ] Una cámara real muestra video en Shinobi y tiene detección, envío de
  frames, movimiento y detección de objetos habilitados.
- [ ] Movimiento real incrementa la actividad del módulo
  `ObjectDetection...`.
- [ ] Shinobi muestra un evento de objeto atribuible a esa cámara.
- [ ] Monitor, timestamp y objeto coinciden entre backend y presentación.
- [ ] Después de reiniciar el stack, usuario, monitor y configuración persisten.
- [ ] El QA registra ambiente, cámara, resolución, FPS, latencia, evidencia y
  veredicto.

## Segmentación Clean Architecture

### Domain

- Condiciones de instalación lista.
- Condiciones de detector listo.
- Flujo válido desde cámara hasta evento visible.
- Correlación requerida entre inferencia y presentación.
- Invariantes de persistencia, secretos y afirmaciones de compatibilidad.

### Data

- MariaDB y volumen de Shinobi para usuarios, monitores y configuración.
- Volúmenes de CodeProject.AI para modelos y módulos.
- API HTTP para estado e inferencia.
- Logs de Shinobi y CodeProject.AI como evidencia backend.
- Docker Hub como fuente del artefacto ejecutable ARM64.

Si un servicio falla, Compose y sus healthchecks deben mostrarlo; no se considera
válido continuar con éxito parcial silencioso.

### Presentation

- Shinobi Web muestra video, estado del monitor y evento de objetos.
- CLI permite observar salud, logs y reiniciar el Worker.
- README conduce la instalación.
- QA correlaciona lo mostrado con el backend.

## Plan técnico implementado

1. Ejecutar MariaDB 10.11 y CodeProject.AI 2.9.7 en contenedores separados.
2. Construir Shinobi desde una revisión fijada sobre Node 22/Bookworm.
3. Copiar el plugin oficial desde una revisión fijada y aplicar un parche
   versionado durante el build.
4. Configurar `ObjectDetection*`, `/vision/detection`, razón `object`, estado
   `Loaded` y callbacks seguros.
5. Conectar el plugin a `codeproject-ai:32168` mediante la red interna.
6. Esperar servicios saludables y conservar configuración en volúmenes.
7. Publicar la imagen ARM64 en Docker Hub y consumir la etiqueta fija `v1`.
8. Reiniciar Shinobi después del primer monitor para activar el Worker.

## Memoria de implementación

- Log: [[001-integracion-shinobi-codeproject-ai-implementation]].
- QA: [[QA-2026-07-14-deteccion-objetos-camara]].
- Checklist: [[001-integracion-shinobi-codeproject-ai-checklist]].

## Archivos modificados por la implementación retroactiva

| Ruta | Capa | Cambio | Razón |
| --- | --- | --- | --- |
| `compose.yaml` | Infrastructure/Data | Tres servicios, redes, volúmenes y healthchecks. | Orquestación reproducible. |
| `shinobi/Dockerfile` | Infrastructure | Construcción fijada y aplicación del parche. | Imagen ARM64 auditable. |
| `shinobi/codeproject-ai-2.9.patch` | Domain/Adapter | Compatibilidad de módulos, endpoint, evento y callbacks. | Integrar CodeProject.AI 2.9.x. |
| `shinobi/codeproject-ai.conf.json` | Data/Adapter | Host interno, confianza y handlers wildcard. | Enrutar inferencia. |
| `shinobi/entrypoint.sh` | Infrastructure | Espera, persistencia y configuración de DB. | Arranque repetible. |
| `.env.example` | Infrastructure | Contrato de configuración sin secretos reales. | Instalación segura. |
| `README.md` | Presentation/Docs | Instalación, operación y diagnóstico. | Recorrido del evaluador. |
| `CAMBIOS_TECNICOS.md` | Docs | Explicación de compatibilidad y riesgos. | Trazabilidad técnica. |

## Notas de implementación

- La primera inferencia CPU observada tardó aproximadamente ocho segundos en el
  ambiente local; no se adopta como SLA.
- El reinicio posterior al primer monitor es un workaround operacional
  documentado, no una solución definitiva del ciclo de vida del plugin.
- El Compose usa `v1`; `latest` existe solo como conveniencia y no debe utilizarse
  para instalaciones reproducibles.

## Desviaciones respecto de una spec aprobada

No existió una spec aprobada antes de implementar. La adopción es retroactiva y
esta circunstancia queda registrada como desviación de proceso, no como cambio
funcional. La spec permanece `In review` hasta aprobación humana.

## Validación esperada

- [x] Compose resuelve sin errores.
- [x] Entrypoint pasa validación de shell.
- [x] Configuración del plugin es JSON válido.
- [x] La imagen ARM64 se construye y publica.
- [x] Inferencia directa y conexión del plugin funcionan.
- [ ] Flujo principal con cámara real en Ubuntu Server 24.04.
- [ ] Error de módulo no iniciado observable en health/logs.
- [ ] Persistencia después de reinicio.
- [ ] Regresión: el plugin no vuelve a tratar YOLO como módulo custom.

## Validación manual

Artefacto: [[QA-2026-07-14-deteccion-objetos-camara]].

1. Preparar Raspberry Pi, secretos y cámara.
2. Levantar y comprobar los tres servicios.
3. Crear monitor, configurar detector y reiniciar Shinobi.
4. Provocar movimiento y capturar evidencia backend.
5. Capturar el evento visible y correlacionarlo.
6. Reiniciar y comprobar persistencia.

## Demo verificable

1. Mostrar `docker compose ps` con tres servicios saludables.
2. Mostrar la cámara activa en Shinobi.
3. Provocar movimiento con un objeto reconocible.
4. Mostrar inferencia en CodeProject.AI y evento de objeto en Shinobi con
   monitor/timestamp coincidentes.
5. Reiniciar el stack y mostrar el monitor preservado.

## Preguntas abiertas

No hay preguntas que bloqueen este alcance. El modelo de cámara, resolución,
FPS y latencia se registrarán como evidencia de ejecución, no como decisiones
de producto.

## Cambios durante el desarrollo

| Fecha | Cambio | Razón | Aprobado por |
| --- | --- | --- | --- |
| 2026-07-13 | Se añadió compatibilidad `ObjectDetection*` y endpoint estándar. | El ID de YOLO 2.9.x no coincidía con el plugin. | Implementación previa a SDD. |
| 2026-07-13 | Se documentó reiniciar Shinobi después del primer monitor. | El Worker no se cargó en el arranque con DB vacía. | Guille autorizó el reinicio diagnóstico. |
| 2026-07-14 | Se separó GitHub como fuente y Docker Hub como artefacto. | Evitar builds pesados en la Raspberry Pi del socio. | Guille. |

## Replan

### Aprendizajes

- Que la API responda no demuestra integración visible.
- Los IDs de módulos de IA forman parte del contrato efectivo.
- El orden de creación de monitores afecta la inicialización del plugin.
- ARM64 compatible no significa SO/hardware validado.

### Deuda técnica aceptada

- Reinicio manual posterior al primer monitor.
- Dependencias upstream con vulnerabilidades conocidas dentro de LAN/VPN.
- Rendimiento CPU sin SLA.
- Raspberry Pi OS no validado.
- Grabaciones aún dentro del volumen general de Shinobi.

### Próximas decisiones

- Ejecutar el QA físico Ubuntu y clasificar hallazgos.
- Elegir el siguiente riesgo solo después de cerrar el ciclo.

### Candidatos para nuevas specs

- Modelo de provisionamiento repetible multi-Raspberry.
- Almacenamiento, retención y respaldo en SSD.
- Rendimiento y capacidad multi-cámara.
- Actualización, seguridad y acceso remoto.
- Observabilidad e inventario de flota.
