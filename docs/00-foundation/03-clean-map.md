---
type: foundation
stage: foundation
status: in-review
tags:
  - speccraft
  - sdd
  - clean-architecture
  - foundation
  - domain
  - data
  - presentation
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
---

# Mapa Clean Architecture

## Propósito

Mapear responsabilidades del PoC sin fingir que un paquete de infraestructura
es una aplicación Clean tradicional. El dominio representa invariantes
operativas; Docker, bases de datos, APIs y UI son detalles externos.

## Domain

Reglas que deben mantenerse aunque cambien imágenes, almacenamiento o UI:

- Una instalación solo está lista cuando MariaDB, CodeProject.AI y Shinobi están
  saludables.
- El detector solo está listo cuando existe un módulo `ObjectDetection...` y el
  Worker del plugin está conectado.
- El flujo válido de una cámara es: frame/movimiento → plugin → inferencia →
  evento de objeto → evidencia visible en Shinobi.
- El movimiento de Shinobi actúa como prefiltro para proteger recursos de CPU.
- Una detección end-to-end exige correlación de monitor, tiempo y objeto entre
  backend y presentación.
- La persistencia debe sobrevivir al reinicio de contenedores.
- Una plataforma no se declara validada solo porque la imagen sea ARM64.
- Los secretos nunca forman parte de la imagen o del repositorio.

## Data

- **MariaDB:** usuarios, monitores, configuración y metadatos administrados por
  Shinobi.
- **Volumen de Shinobi:** aplicación sincronizada, configuración y grabaciones.
- **Volúmenes de CodeProject.AI:** configuración, módulos y modelos.
- **API HTTP de CodeProject.AI:** estado de módulos e inferencia de imágenes.
- **Docker Hub:** artefacto ARM64 versionado que consume Compose.
- **GitHub:** fuente auditable de configuración, parche y documentación.
- **Logs:** evidencia operacional; no sustituyen una prueba visible completa.

La pérdida o indisponibilidad de un proveedor externo debe aparecer como un
fallo observable del servicio correspondiente, no como éxito parcial silencioso.

## Presentation

- **Shinobi Web:** acceso, configuración del monitor, video, eventos y resultado
  visible de detección.
- **CLI Docker:** instalación, salud, logs, reinicio y diagnóstico.
- **README:** recorrido operativo para el evaluador técnico.
- **Artefacto QA:** recorrido reproducible y correlación entre backend y UI.

La presentación no puede afirmar “detección validada” si solo existe una
respuesta directa de la API de CodeProject.AI.

## Reglas de dependencia

- Compose coordina detalles de infraestructura, pero no redefine los criterios
  de éxito del dominio.
- El plugin depende del contrato HTTP de CodeProject.AI; Shinobi no debe conocer
  detalles internos del modelo YOLO.
- La UI consume el estado producido por Shinobi y el plugin; no reemplaza la
  evidencia del backend.
- El dominio documental no depende de credenciales, rutas de cámara ni datos de
  una instalación específica.
- Las decisiones futuras de flota deben depender de estas invariantes, no
  incorporarse dentro del parche actual.

## Riesgos de acoplamiento

- El parche depende de la estructura interna de un plugin upstream.
- Los IDs y endpoints de módulos dependen de CodeProject.AI 2.9.x.
- El arranque del Worker depende del ciclo de carga de monitores de Shinobi.
- El volumen `/home/Shinobi` agrupa aplicación, configuración y grabaciones.
- Los ajustes del detector viven en el modelo de monitor de Shinobi.
- La evidencia de diagnóstico está distribuida entre dos contenedores y la UI.

## Decisiones de límites a considerar

- Separar grabaciones a un SSD mediante bind mount en una spec de
  almacenamiento.
- Automatizar el reinicio/inicialización del plugin solo después de comprender
  el ciclo de vida de Shinobi.
- Definir una capa de configuración por dispositivo antes de gestionar una
  flota.
- Añadir observabilidad central solo cuando existan métricas y operadores
  definidos.

## ADRs relacionados

- [[001-compose-tres-servicios]]
- [[002-plugin-parcheado-versiones-fijadas]]
- [[003-github-dockerhub-distribucion-arm64]]
