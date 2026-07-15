---
type: validation
stage: manual-qa
status: pending
tags:
  - speccraft
  - sdd
  - clean-architecture
  - validation
  - manual-qa
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
  spec: "[[001-integracion-shinobi-codeproject-ai-rpi5]]"
  implementation_log: "[[001-integracion-shinobi-codeproject-ai-implementation]]"
  cycle_roadmap: "[[2026-07-poc-tecnico-v1]]"
  adr:
    - "[[001-compose-tres-servicios]]"
    - "[[002-plugin-parcheado-versiones-fijadas]]"
    - "[[003-github-dockerhub-distribucion-arm64]]"
---

# QA — Detección de objetos desde una cámara real

## Identificación

- **Cambio:** integración Shinobi → plugin → CodeProject.AI → evento visible.
- **Fecha inicial del QA:** 2026-07-14.
- **DRI:** Guille.
- **Spec:** [[001-integracion-shinobi-codeproject-ai-rpi5]].
- **Implementación:** [[001-integracion-shinobi-codeproject-ai-implementation]].
- **Ciclo:** [[2026-07-poc-tecnico-v1]].

## Qué cambió

Se añadió una imagen personalizada de Shinobi con un plugin parcheado para
CodeProject.AI 2.9.x, orquestada con MariaDB y CodeProject.AI mediante Compose.
La conducta observable esperada es que un frame de una cámara real termine como
evento de objeto visible en Shinobi.

## En alcance

- Raspberry Pi 5 con Ubuntu Server 24.04 ARM64.
- Una cámara visible en Shinobi.
- Un módulo `ObjectDetection...` iniciado.
- Movimiento como prefiltro y envío de frames habilitado.
- Evidencia backend, frontend y consistencia entre ambos.
- Persistencia después de reiniciar.

## Fuera de alcance

- Raspberry Pi OS.
- Varias cámaras o pruebas de carga.
- Retención prolongada y SSD.
- Acceso desde Internet.
- Precisión comparativa entre modelos.
- Automatización de instalación de una flota.

## Preparación

- **Hardware:** Raspberry Pi 5 con refrigeración; RAM y almacenamiento se
  registran al ejecutar.
- **Sistema:** Ubuntu Server 24.04 LTS ARM64 actualizado.
- **Repositorio:** `https://github.com/memoo77/shinobi-electron-v1`.
- **Imagen:** `gcortesvargas/shinobi-electron-v1:v1`.
- **Migraciones:** ninguna propia.
- **Datos requeridos:** `.env` con secretos únicos y una cámara accesible; no
  copiar credenciales a este documento.
- **Servicios:** `mariadb`, `codeproject-ai`, `shinobi`.
- **Cuentas:** cambiar `admin@shinobi.video / admin`; crear usuario operativo.
- **Evidencia a registrar:** modelo de cámara, resolución de análisis, FPS,
  timestamp, objeto, latencia y capturas/redacciones sin secretos.

## Validación automatizada previa

| Check | Resultado | Evidencia |
| --- | --- | --- |
| Resolución de Compose | OK | `docker compose --env-file .env.example config --quiet` sin errores. |
| Sintaxis de entrypoint | OK | `bash -n shinobi/entrypoint.sh`. |
| JSON del plugin | OK | Parseo mediante Node.js. |
| Build ARM64 | OK | Imagen construida como `arm64`. |
| Manifiesto Docker Hub | OK | Digest `sha256:ce4928d...d6f41`. |
| API y módulo de objetos local | OK | YOLO 5 6.2 en estado `Started`. |
| Inferencia directa | OK | La imagen de prueba devolvió objetos. |
| Worker del plugin local | OK | Logs `Connected to plugin` después del reinicio. |

Estas pruebas se ejecutaron en Docker Desktop ARM64, no en la Raspberry Pi con
Ubuntu. Son precondiciones, no sustituyen el QA físico.

## QA backend

| Caso | Operación | Entrada esperada | Respuesta esperada | Evidencia | Resultado |
| --- | --- | --- | --- | --- | --- |
| Servicios saludables | `docker compose ps` | Stack iniciado | Tres servicios `healthy` | Pendiente en Ubuntu | PENDING |
| Módulo iniciado | `GET /v1/status/analysis/list` | API local | `ObjectDetection...` en `Started` | Pendiente en Ubuntu | PENDING |
| Plugin conectado | Logs de Shinobi | Monitor guardado y Shinobi reiniciado | `Connected to plugin` y Worker iniciado | Pendiente en Ubuntu | PENDING |
| Inferencia de cámara | Movimiento frente a la cámara | Frame enviado por el plugin | Request y predicción de objeto | Pendiente | PENDING |
| Persistencia | Reiniciar Compose | Volúmenes existentes | Monitor y configuración conservados | Pendiente | PENDING |
| Límite de red | Acceso a puerto 32168 | Desde host y desde otro equipo LAN | Host responde; equipo LAN no responde | Pendiente | PENDING |

## QA frontend

| Caso | Ruta o pantalla | Acción manual | Resultado visible esperado | Evidencia | Resultado |
| --- | --- | --- | --- | --- | --- |
| Acceso seguro | `/super` y dashboard | Cambiar admin y entrar como usuario operativo | Acceso con credenciales nuevas | Pendiente | PENDING |
| Video de cámara | Monitor Shinobi | Abrir stream | Video actual visible | Pendiente | PENDING |
| Configuración detector | Ajustes del monitor | Activar detector, frames, movimiento y objetos | Ajustes guardados | Pendiente | PENDING |
| Evento de objeto | Timeline/eventos del monitor | Provocar movimiento con objeto reconocible | Evento atribuible a CodeProject.AI | Pendiente | PENDING |
| Persistencia UI | Dashboard tras reinicio | Volver a abrir monitor | Monitor y ajustes conservados | Pendiente | PENDING |

## Consistencia backend ↔ frontend

- [ ] Backend produjo el resultado correcto desde la cámara real.
- [ ] Frontend mostró el resultado correcto.
- [ ] Ambos corresponden al mismo monitor, timestamp y objeto.

| Caso | Sistema correcto / UI incorrecta | Sistema incorrecto / UI coherente | Ambos correctos | Evidencia |
| --- | --- | --- | --- | --- |
| Evento de objeto | Pendiente de clasificar | Pendiente de clasificar | Pendiente | Sin evidencia física aún |

La fuente de verdad operacional será la correlación entre la request/predicción
registrada por CodeProject.AI/plugin y el evento que Shinobi almacena y presenta.
Un evento de movimiento sin predicción de objeto no satisface el caso.

## Regresiones

- [ ] El detector no vuelve a tratar `ObjectDetectionYOLOv5-6.2` como módulo
  custom.
- [ ] El pipeline no queda bloqueado si no hay módulos activos.
- [ ] Recrear/reiniciar contenedores no elimina configuración.
- [ ] CodeProject.AI no queda expuesto a la LAN.
- [ ] No aparecen secretos en logs, capturas o documentos.

## Matriz de resultados

| Caso | Backend esperado | Frontend esperado | Resultado | Notas |
| --- | --- | --- | --- | --- |
| Arranque Ubuntu | Tres servicios saludables | Login disponible | PENDING | No ejecutado en hardware objetivo. |
| Detector listo | Módulo y Worker iniciados | Monitor activo | PENDING | Falta evidencia física. |
| Detección real | Predicción desde frame de cámara | Evento de objeto visible | PENDING | Criterio principal del PoC. |
| Consistencia | Monitor/tiempo/objeto identificables | Mismos valores observables | PENDING | No confundir con evento de movimiento. |
| Persistencia | Datos sobreviven reinicio | Monitor visible después | PENDING | Falta ejecutar. |
| Seguridad de red | CPAI solo en localhost | Shinobi accesible solo por LAN/VPN | PENDING | Falta prueba desde segundo equipo. |

## Veredicto

- **Estado:** Not validated.
- **Hallazgos:** backend, plugin e inferencia directa funcionan en ARM64 local;
  no se ha ejecutado el recorrido físico Ubuntu ni observado una detección de
  cámara real en Shinobi.
- **Advertencia aceptada:** ninguna; la ausencia de QA no se acepta como éxito.
- **Deuda futura:** validar Raspberry Pi OS, dimensionar almacenamiento, medir
  varias cámaras y diseñar operación replicable en specs posteriores.
