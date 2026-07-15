---
type: foundation
stage: roadmap-cycle
status: active
tags:
  - speccraft
  - sdd
  - roadmap
  - cycle
links:
  strategic_roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
  selected_spec: "[[001-integracion-shinobi-codeproject-ai-rpi5]]"
---

# Ciclo 2026-07 — PoC técnico v1

## Metadata

- **Nombre:** PoC técnico de detección de objetos con una cámara.
- **Estado:** Active.
- **Horizonte:** ciclo por hito; termina cuando exista veredicto QA del flujo
  end-to-end en Ubuntu Server 24.04 ARM64.
- **Inicio:** 2026-07-13.
- **Cierre objetivo:** sin fecha fija; depende de acceso al hardware y cámara.
- **DRI:** Guille.

## Propósito

Cerrar la brecha entre una integración backend funcional y una detección real
visible en Shinobi sobre la Raspberry Pi 5 objetivo.

## Objetivos

- [x] Construir y publicar la imagen ARM64 con el parche compatible.
- [x] Confirmar conexión del plugin, carga de YOLO e inferencia directa.
- [x] Adoptar documentación SDD/Clean de forma retroactiva.
- [ ] Ejecutar el stack en Raspberry Pi 5 con Ubuntu Server 24.04 ARM64.
- [ ] Correlacionar una detección de cámara real entre backend y Shinobi Web.
- [ ] Confirmar persistencia después de reiniciar el stack.

## Specs seleccionadas

| Spec | Razón del ciclo | Estado |
| --- | --- | --- |
| [[001-integracion-shinobi-codeproject-ai-rpi5]] | Es el único flujo crítico del PoC actual. | In review |

## Criterios de cierre

- [ ] La spec fue aprobada por Guille y pasó a `In validation`.
- [ ] Los tres servicios quedan saludables en Ubuntu Server 24.04 ARM64.
- [ ] El módulo de objetos y el Worker del plugin quedan iniciados.
- [ ] Una cámara real produce inferencia y evento visible correlacionados.
- [ ] Configuración y monitor persisten después de reiniciar.
- [ ] El QA tiene veredicto y clasifica toda advertencia o deuda.
- [ ] Los pendientes se reevaluaron antes de proponer el próximo ciclo.

## Riesgos del ciclo

- La latencia de CPU puede dificultar observar el evento dentro del tiempo
  esperado.
- Un stream o región de movimiento mal configurados pueden ocultar un backend
  correcto.
- Los logs pueden demostrar inferencia sin demostrar que la UI recibió el mismo
  evento.
- El almacenamiento de 64 GB puede llenarse si se habilita grabación continua
  durante pruebas extensas.

## Decisiones pendientes durante el ciclo

- Registrar en el QA el modelo de cámara, resolución de análisis, FPS y latencia
  observada; son evidencia, no decisiones de producto.
- Clasificar cualquier ajuste necesario como corrección del PoC o candidato a
  una nueva spec.

## Revisión de cierre

### Completado

Pendiente al cerrar el ciclo.

### No completado

Pendiente al cerrar el ciclo.

### Deuda aceptada

Pendiente al cerrar el ciclo.

### Reevaluación de pendientes

| Ítem | Decisión: Move / Discard / Reformulate / Debt | Razón |
| --- | --- | --- |
| Validar Raspberry Pi OS | Pendiente | No es requisito de cierre del PoC Ubuntu. |
| Modelo de despliegue multi-Raspberry | Pendiente | Requiere una nueva defensa de producto. |

## Recomendación de próximo ciclo

No definida hasta ejecutar QA. El mayor riesgo observado determinará si el
próximo ciclo trata almacenamiento, rendimiento, seguridad o replicación.
