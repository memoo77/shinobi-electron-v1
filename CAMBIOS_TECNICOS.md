# Cambios técnicos de shinobi-electron-v1

Este documento registra qué se modificó respecto de una instalación directa de
Shinobi y por qué la imagen publicada funciona con CodeProject.AI 2.9.7.

Documentación relacionada:

- [Fundación SDD/Clean](docs/README.md).
- [Spec retroactiva de integración](docs/01-specs/001-integracion-shinobi-codeproject-ai-rpi5.md).
- [Memoria de implementación](docs/03-validation/001-integracion-shinobi-codeproject-ai-implementation.md).
- [QA end-to-end pendiente](docs/03-validation/QA-2026-07-14-deteccion-objetos-camara.md).

## Versiones fijadas

- Shinobi: `1a9cdc5ba53e5ef358573a073d6f86cb681e07a9`.
- Repositorio de plugins: `4f8b0f35f42041781e428deade8906da6f954180`.
- Plugin: `codeproject-ai-1-0-0`.
- CodeProject.AI para Raspberry Pi: `codeproject/ai-server:rpi64-2.9.7`.
- MariaDB: `mariadb:10.11`.
- Imagen publicada: `gcortesvargas/shinobi-electron-v1:v1`.
- Digest validado de `v1`: `sha256:ce4928d0f8c0e7d5148c1a2c80d65309e0e01d9e90c1bd99eb463475b57d6f41`.

Las revisiones de Shinobi y del plugin están fijadas para evitar que una
actualización no probada cambie la integración durante una reconstrucción.

## Compatibilidad agregada al plugin

El archivo `shinobi/codeproject-ai-2.9.patch` se aplica durante la construcción
de la imagen y contiene cinco correcciones acotadas.

### 1. Identificadores versionados de detectores

CodeProject.AI 2.9.x puede reportar módulos como
`ObjectDetectionYOLOv5-6.2`, mientras que el plugin esperaba coincidencias
exactas. El parche agrega soporte para `ObjectDetection*`, permitiendo usar
detectores presentes y futuros cuyo identificador comience con ese prefijo.

### 2. Endpoint estándar de objetos

Los módulos `ObjectDetection...` se envían a `/vision/detection`. Sin este
cambio, un identificador versionado podía tratarse como módulo personalizado y
generar una ruta `/vision/custom/...` incorrecta.

### 3. Tipo de evento compatible con Shinobi

Las predicciones provenientes de cualquier módulo `ObjectDetection...` se
traducen al motivo `object`, para que Shinobi las procese como detecciones de
objetos.

### 4. Estado de inicialización

Después de cargar la lista de módulos, el administrador del plugin pasa
explícitamente al estado `Loaded`. Esto evita que el plugin descubra YOLO pero
rechace posteriormente los frames por considerarse todavía no inicializado.

### 5. Finalización segura de frames

El callback de procesamiento se ejecuta aunque no haya módulos activos o el
administrador todavía no esté listo. Así se evita que la cola de imágenes quede
bloqueada.

## Configuración de red

El plugin utiliza `codeproject-ai:32168`, que es el nombre DNS interno creado
por Docker Compose. CodeProject.AI queda publicado en `127.0.0.1:32168`, por lo
que no se expone directamente a otros equipos de la red local.

Shinobi se publica en `0.0.0.0:8080` para permitir el acceso desde la LAN. La
contraseña inicial del superusuario debe cambiarse inmediatamente.

## Persistencia y arranque

El entrypoint personalizado:

1. Espera que MariaDB acepte conexiones.
2. Conserva `conf.json`, `super.json` y la configuración del plugin.
3. Sincroniza la aplicación incluida en la imagen con el volumen persistente.
4. Inyecta la conexión de MariaDB desde variables de entorno.
5. Ejecuta Shinobi mediante `pm2-runtime`.

Los secretos no están incorporados en la imagen. Cada instalación debe crear su
propio `.env` a partir de `.env.example`.

## Inicialización después del primer monitor

En una base nueva, Shinobi puede arrancar antes de que existan usuarios o
monitores y no iniciar el Worker del plugin. Después de crear el primer monitor
se debe ejecutar:

```bash
docker compose restart shinobi
```

La conexión correcta queda confirmada por estas líneas en los logs:

```text
Connected to plugin : Detector - CodeProject-AI - detector
CodeProject-AI Plugin started as Worker
```

## Validación realizada

Las verificaciones siguientes se ejecutaron en Docker Desktop ARM64. Confirman
la construcción y el backend, pero no sustituyen la prueba física pendiente en
Raspberry Pi 5 con Ubuntu Server 24.04.

- Construcción completa de la imagen en ARM64.
- Validación sintáctica del entrypoint.
- Validación JSON de la configuración del plugin.
- Resolución correcta del Compose.
- Comunicación HTTP desde Shinobi hacia CodeProject.AI.
- Carga de `ObjectDetectionYOLOv5-6.2`.
- Inferencia real con detecciones de objetos.
- Arranque saludable de MariaDB, CodeProject.AI y Shinobi.

Pendiente para cerrar el PoC:

- Ejecutar el stack en la Raspberry Pi física con Ubuntu Server 24.04 ARM64.
- Provocar inferencia desde una cámara real.
- Observar el evento de objeto en Shinobi.
- Correlacionar monitor, timestamp y objeto entre backend e interfaz.
- Confirmar persistencia después de reiniciar.

## Riesgos conocidos de dependencias

El build de la revisión fijada reporta vulnerabilidades npm heredadas del código
upstream: 7 en Shinobi (`1 moderate`, `6 high`) y 5 en el plugin (`3 moderate`,
`2 critical`). No se ejecutó `npm audit fix` porque puede introducir cambios
incompatibles y la integración debe volver a validarse antes de actualizar esas
dependencias.

Como mitigación operativa, Shinobi debe permanecer en una LAN o detrás de una
VPN y no publicarse directamente en Internet. CodeProject.AI ya está limitado a
`127.0.0.1` por defecto. Las credenciales iniciales de Shinobi deben cambiarse
inmediatamente.
