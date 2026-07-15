---
type: validation
stage: implementation
status: complete-retroactive
tags:
  - speccraft
  - sdd
  - clean-architecture
  - implementation
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
  spec: "[[001-integracion-shinobi-codeproject-ai-rpi5]]"
  manual_qa: "[[QA-2026-07-14-deteccion-objetos-camara]]"
---

# Memoria de implementación — Integración Shinobi + CodeProject.AI

## Identificación

- **Feature:** detección de objetos end-to-end en Raspberry Pi 5.
- **Spec:** [[001-integracion-shinobi-codeproject-ai-rpi5]].
- **DRI:** Guille.
- **Fecha de implementación:** 2026-07-13 a 2026-07-14.
- **Change set inicial:** `a3de9df Add Raspberry Pi Shinobi deployment`.
- **Imagen:** `gcortesvargas/shinobi-electron-v1:v1`.
- **Digest registrado:**
  `sha256:ce4928d0f8c0e7d5148c1a2c80d65309e0e01d9e90c1bd99eb463475b57d6f41`.

## Resumen

Se construyó un stack Docker Compose ARM64 con MariaDB, CodeProject.AI y una
imagen personalizada de Shinobi. La imagen incorpora el plugin oficial
`codeproject-ai-1-0-0` y un parche pequeño para compatibilidad con los IDs y
endpoints de detección de CodeProject.AI 2.9.x.

Durante el diagnóstico se comprobó que el plugin no se había inicializado en el
primer arranque con una base sin monitores. Reiniciar Shinobi después de crear el
monitor activó el Worker y cargó YOLO. Una inferencia directa real devolvió
objetos, pero no se completó una verificación visual end-to-end desde cámara.

## Archivos modificados

| Ruta | Capa | Cambio | Razón |
| --- | --- | --- | --- |
| `compose.yaml` | Infrastructure/Data | Servicios, redes, volúmenes, puertos y healthchecks. | Reproducibilidad y aislamiento. |
| `.env.example` | Infrastructure | Contrato de secretos, puertos e imagen CPAI. | Configuración por instalación. |
| `.gitignore` | Infrastructure | Exclusión de `.env`. | Evitar versionar secretos. |
| `shinobi/Dockerfile` | Infrastructure | Build fijado, plugin, parche y metadata OCI. | Imagen auditable ARM64. |
| `shinobi/codeproject-ai-2.9.patch` | Domain/Adapter | Wildcards, endpoint, razón, estado y callbacks. | Compatibilidad funcional. |
| `shinobi/codeproject-ai.conf.json` | Data/Adapter | DNS interno, puerto, confianza y handlers. | Conectar el detector. |
| `shinobi/entrypoint.sh` | Infrastructure | Espera DB, preservación e inicio PM2. | Arranque y persistencia. |
| `README.md` | Presentation/Docs | Instalación, configuración, verificación y operación. | Recorrido del evaluador. |
| `CAMBIOS_TECNICOS.md` | Docs | Explicación de cambios y deuda. | Memoria técnica. |

## Impacto Domain

- Se formalizó que cualquier módulo `ObjectDetection...` es un detector de
  objetos válido.
- Se usa el endpoint estándar `/vision/detection` y la razón `object`.
- El administrador solo procesa frames después de quedar `Loaded`.
- El pipeline finaliza el callback aunque no existan módulos activos.
- El movimiento se usa como condición previa a enviar frames al detector.

## Impacto Data

- MariaDB guarda estado de Shinobi en un volumen persistente.
- Configuración de Shinobi y plugin se conserva al recrear el contenedor.
- Modelos/configuración de CodeProject.AI usan volúmenes independientes.
- Shinobi consulta CodeProject.AI por DNS interno `codeproject-ai:32168`.
- CodeProject.AI se publica solo en `127.0.0.1` del host.

No se modificó el esquema de base de datos ni se migraron datos.

## Impacto Presentation

- Shinobi continúa siendo la interfaz del operador.
- El README añade el reinicio requerido tras crear el primer monitor.
- Los logs permiten distinguir conexión del plugin y carga del modelo.
- Todavía falta demostrar un evento de cámara real en la UI.

## Desviaciones de la spec aprobada

| Desviación | Razón | Resolución |
| --- | --- | --- |
| La implementación precedió una spec aprobada. | SpecCraft se adoptó después de construir el PoC. | Se creó una spec retroactiva `In review`; no se declara cerrada. |
| El reinicio del plugin es manual. | Shinobi no recargó el Worker después de crear el primer monitor. | Documentado como workaround y deuda; no se amplió el parche sin otra spec. |
| No hubo QA físico Ubuntu. | El ambiente disponible fue Docker Desktop ARM64. | QA separado queda `Not validated` hasta usar la Raspberry Pi. |

## Validación realizada

- [x] `docker compose --env-file .env.example config` resolvió los servicios.
- [x] `bash -n shinobi/entrypoint.sh` pasó.
- [x] La configuración del plugin se parseó como JSON.
- [x] El parche se aplicó durante un build completo.
- [x] La imagen resultante se inspeccionó como `arm64`.
- [x] Docker Hub confirmó el manifiesto y digest de `v1`.
- [x] MariaDB, CodeProject.AI y Shinobi quedaron saludables localmente.
- [x] Shinobi resolvió `codeproject-ai` y consultó su API.
- [x] El Worker cargó `ObjectDetectionYOLOv5-6.2` después del reinicio.
- [x] Una imagen de prueba detectó objetos mediante `/v1/vision/detection`.
- [ ] No existe suite automatizada propia del proyecto.
- [ ] Verificación manual física:
  [[QA-2026-07-14-deteccion-objetos-camara]].
- [ ] Demo end-to-end con cámara real pendiente.

## Riesgos y seguimiento

### Deuda aceptada

- Shinobi reportó 7 vulnerabilidades npm (`1 moderate`, `6 high`).
- El plugin reportó 5 vulnerabilidades (`3 moderate`, `2 critical`).
- No se ejecutó `npm audit fix` para no cambiar la integración sin validación.
- Reinicio manual posterior al primer monitor.
- Rendimiento CPU y almacenamiento no dimensionados para operación continua.
- Raspberry Pi OS continúa sin validación.

### Specs candidatas

- Provisionamiento y configuración multi-Raspberry.
- Almacenamiento/retención en SSD.
- Capacidad multi-cámara y rendimiento.
- Seguridad, acceso remoto y ciclo de actualización.

### ADRs

- [[001-compose-tres-servicios]]
- [[002-plugin-parcheado-versiones-fijadas]]
- [[003-github-dockerhub-distribucion-arm64]]
