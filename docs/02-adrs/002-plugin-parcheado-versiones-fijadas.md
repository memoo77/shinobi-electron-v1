---
type: adr
stage: decision
status: accepted-retroactively
tags:
  - speccraft
  - sdd
  - clean-architecture
  - adr
  - integration
links:
  constitution: "[[00-project-constitution]]"
  product: "[[01-product-spec]]"
  roadmap: "[[02-roadmap]]"
  clean_map: "[[03-clean-map]]"
  spec: "[[001-integracion-shinobi-codeproject-ai-rpi5]]"
---

# ADR-002 — Plugin parcheado y versiones fijadas

## Metadata

- **Fecha:** 2026-07-14.
- **Estado:** Accepted retroactively.
- **DRI:** Guille.
- **Spec relacionada:** [[001-integracion-shinobi-codeproject-ai-rpi5]].

## Contexto

El plugin oficial `codeproject-ai-1-0-0` no reconoce de forma exacta IDs como
`ObjectDetectionYOLOv5-6.2`, puede construir un endpoint custom incorrecto y no
completa siempre el estado/callback de procesamiento. Actualizar componentes sin
control también puede invalidar el parche.

## Decisión

- Fijar Shinobi en `1a9cdc5ba53e5ef358573a073d6f86cb681e07a9`.
- Fijar el repositorio de plugins en
  `4f8b0f35f42041781e428deade8906da6f954180`.
- Copiar el plugin oficial durante el build.
- Aplicar `codeproject-ai-2.9.patch` como artefacto auditable.
- Aceptar `ObjectDetection*`, usar `/vision/detection`, producir razón `object`,
  marcar el manager `Loaded` y finalizar callbacks aun sin módulos activos.
- No ejecutar `npm audit fix` automáticamente sobre las revisiones validadas.

## Alternativas consideradas

- **Esperar una corrección upstream:** reduce mantenimiento propio, pero no
  resuelve la prueba actual ni ofrece fecha cierta.
- **Mantener un fork completo del plugin:** da control total, pero aumenta
  superficie de divergencia y mantenimiento.
- **Modificar archivos en cada arranque:** evita reconstruir, pero hace el cambio
  menos auditable y más frágil.

## Consecuencias

Positivas:

- La integración se construye de forma determinista respecto de Shinobi/plugin.
- El cambio propio es pequeño, visible y reaplicable.
- Los IDs versionados de detectores usan el contrato estándar.
- Se evitan frames bloqueados por callbacks omitidos.

Negativas o tradeoffs:

- El parche está acoplado a líneas internas del plugin fijado.
- Actualizar Shinobi, el plugin o CodeProject.AI requiere volver a aplicar,
  revisar y validar.
- Se conserva deuda de seguridad npm upstream.
- El workaround de reinicio después del primer monitor sigue siendo operacional.

## Criterios de reconsideración

Reemplazar o retirar el parche si upstream incorpora funcionalidad equivalente,
si CodeProject.AI cambia el contrato de módulos/endpoints o si una auditoría de
seguridad exige actualizar dependencias. Toda actualización debe repetir build,
inferencia, integración y QA visible.
