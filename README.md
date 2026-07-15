# shinobi-electron-v1 — PoC técnico

Paquete Docker Compose para comprender y validar detección de objetos en una
Raspberry Pi 5 de 64 bits:

- Shinobi DVR con FFmpeg.
- MariaDB 10.11.
- CodeProject.AI Server 2.9.7 para Raspberry Pi 64-bit.
- Plugin oficial `codeproject-ai-1-0-0` con el parche de compatibilidad ya validado para los módulos `ObjectDetection*` de CodeProject.AI 2.9.x.

La imagen personalizada está publicada en Docker Hub como
`gcortesvargas/shinobi-electron-v1:v1`. La Raspberry Pi sólo debe descargarla;
no necesita compilar Shinobi ni el plugin.

Este repositorio está en etapa de prueba técnica. Backend, plugin e inferencia
directa están comprobados, pero la validación end-to-end con una cámara real en
Raspberry Pi 5 y Ubuntu Server 24.04 permanece pendiente.

## Enlaces oficiales del proyecto

- Código, Compose y documentación: <https://github.com/memoo77/shinobi-electron-v1>
- Imagen ARM64: <https://hub.docker.com/r/gcortesvargas/shinobi-electron-v1>
- Cambios técnicos aplicados al plugin: [CAMBIOS_TECNICOS.md](CAMBIOS_TECNICOS.md)
- Documentación SDD/Clean: [docs/README.md](docs/README.md)
- Spec en revisión: [integración Shinobi + CodeProject.AI](docs/01-specs/001-integracion-shinobi-codeproject-ai-rpi5.md)
- QA pendiente: [detección desde cámara real](docs/03-validation/QA-2026-07-14-deteccion-objetos-camara.md)

## Requisitos recomendados

- Raspberry Pi 5 con Ubuntu Server 24.04 LTS ARM64 para cerrar el PoC.
- Raspberry Pi OS 64-bit es candidato compatible, pero aún no está validado.
- 8 GB de RAM recomendado; 4 GB puede servir con una cámara y baja frecuencia de detección.
- Refrigeración activa para evitar pérdida de rendimiento.
- SSD USB 3 para grabaciones. Una tarjeta microSD se desgasta rápidamente con grabación continua.
- Docker Engine con el plugin Docker Compose.
- Conexión a Internet durante la primera instalación para descargar imágenes, código y modelos.

Confirma que el sistema sea ARM64:

```bash
uname -m
```

Debe responder `aarch64`. Si responde `armv7l`, instala un sistema operativo de 64 bits antes de continuar.

## 1. Instalar Docker en la Raspberry Pi

Si Docker ya está instalado, omite esta sección. El método rápido de Docker para
Ubuntu/Debian ARM64 es:

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker "$USER"
```

Cierra la sesión y vuelve a entrar para aplicar el grupo `docker`. Luego verifica:

```bash
docker version
docker compose version
```

## 2. Descargar el proyecto

La forma recomendada es clonarlo directamente desde GitHub:

```bash
cd /home/usuario
git clone https://github.com/memoo77/shinobi-electron-v1.git
cd shinobi-electron-v1
```

Como alternativa, descarga el ZIP desde GitHub o copia el paquete `.tar.gz` entregado por el responsable del proyecto.

No es necesario exportar imágenes Docker: la Raspberry Pi descargará desde Docker Hub las imágenes ARM64 correctas. La carpeta `shinobi/` se incluye como fuente auditable y permite reconstruir la imagen si alguna vez fuera necesario.

## 3. Configurar contraseñas y puertos

En la carpeta clonada:

```bash
cp .env.example .env
nano .env
```

Reemplaza obligatoriamente:

```dotenv
MARIADB_ROOT_PASSWORD=una-clave-root-larga-y-unica
MARIADB_PASSWORD=otra-clave-larga-y-unica
```

No compartas el archivo `.env`: contiene las credenciales de la base de datos y está excluido de Git.

La configuración predeterminada publica:

- Shinobi en el puerto `8080` de la red local.
- CodeProject.AI en el puerto `32168`, pero solamente en `localhost` de la Raspberry Pi.

No expongas el puerto 8080 directamente a Internet. Para acceso remoto usa una
VPN, por ejemplo WireGuard o Tailscale, y mantén Shinobi disponible sólo en la
red privada.

## 4. Arrancar el stack

Desde la carpeta del proyecto:

```bash
docker compose pull
docker compose up -d
docker compose ps
```

La primera descarga puede tardar varios minutos. CodeProject.AI también puede tardar en descargar e iniciar el modelo. Espera hasta que los tres servicios aparezcan como `healthy`.

Para seguir el arranque:

```bash
docker compose logs -f --tail=100
```

Sal de los logs con `Ctrl+C`; los contenedores continúan funcionando.

## 5. Entrar a Shinobi

Obtén la IP de la Raspberry Pi:

```bash
hostname -I
```

Desde un navegador de la misma red abre:

```text
http://IP_DE_LA_RASPBERRY:8080
```

Panel de superusuario:

```text
http://IP_DE_LA_RASPBERRY:8080/super
```

Credenciales iniciales:

```text
Usuario: admin@shinobi.video
Contraseña: admin
```

Cambia inmediatamente la contraseña del superusuario y crea el usuario normal que administrará las cámaras.

## 6. Crear una cámara y activar objetos

1. Agrega la cámara o monitor en Shinobi y confirma que el video sea visible.
2. Activa el detector del monitor.
3. Activa `Send Frames`.
4. Activa el detector de movimiento de Shinobi.
5. Activa la detección de objetos separada (`Use Object Detection` o equivalente).
6. Guarda el monitor.

En esta configuración el movimiento actúa como prefiltro: CodeProject.AI recibe imágenes solamente cuando Shinobi detecta movimiento. Esto reduce mucho el uso de CPU.

### Paso obligatorio después del primer monitor

En una instalación nueva, Shinobi puede haber arrancado antes de que existieran usuarios o monitores. Después de crear y guardar el primer monitor, reinicia solamente Shinobi para inicializar el Worker del plugin:

```bash
docker compose restart shinobi
docker compose logs --tail=150 shinobi
```

En los logs debe aparecer algo similar a:

```text
Connected to plugin : Detector - CodeProject-AI - detector
CodeProject-AI Plugin started as Worker
```

Este reinicio no borra configuraciones, cámaras ni grabaciones.

## 7. Verificar CodeProject.AI

Comprueba la API desde la Raspberry Pi:

```bash
curl -fsS http://127.0.0.1:32168/v1/status/analysis/list
```

Busca un módulo cuyo nombre comience por `ObjectDetection`, normalmente YOLO. Su estado debe ser `Started`.

También puedes revisar ambos servicios mientras generas movimiento frente a la cámara:

```bash
docker compose logs -f --tail=100 shinobi codeproject-ai
```

## Rendimiento recomendado para Raspberry Pi 5

Empieza con una sola cámara y estos valores conservadores:

- Detector: entre 1 y 2 fotogramas por segundo.
- Resolución de análisis: 640×360 o similar.
- Confianza mínima: 70% (valor predeterminado del plugin).
- Movimiento de Shinobi como prefiltro.

La grabación puede conservar una resolución mayor; la resolución baja se recomienda para el stream usado por el detector. Aumenta la carga gradualmente después de comprobar temperatura y latencia.

## Operación habitual

```bash
docker compose ps
docker compose stop
docker compose start
docker compose restart shinobi
docker compose logs -f --tail=100
docker compose down
```

`docker compose down` elimina los contenedores y redes, pero conserva los volúmenes. Para volver a iniciar:

```bash
docker compose up -d
```

No ejecutes `docker compose down -v` salvo que quieras borrar permanentemente la base de datos, la configuración de Shinobi y los modelos descargados.

## Volver a descargar la versión publicada

El Compose usa la etiqueta fija `v1` para que ambas Raspberry Pi ejecuten el mismo código. Para volver a descargarla y recrear el contenedor:

```bash
docker compose pull shinobi
docker compose up -d
```

No cambies la etiqueta `v1` ni `CPAI_IMAGE` sin volver a validar el parche y la detección de objetos.

## Almacenamiento y respaldo

Los datos persistentes se guardan en volúmenes Docker:

- `shinobi-electron-v1_mariadb_data`
- `shinobi-electron-v1_shinobi_data`
- `shinobi-electron-v1_codeproject_data`
- `shinobi-electron-v1_codeproject_modules`

Antes de cambiar de tarjeta, SSD o Raspberry Pi, respalda esos volúmenes. Las contraseñas del archivo `.env` también deben conservarse para restaurar la conexión con MariaDB.

Para uso continuo conviene montar las grabaciones en un SSD mediante un bind mount. Haz ese cambio antes de comenzar a grabar; mover grabaciones existentes requiere una migración aparte.

## Solución rápida de problemas

### Un contenedor no está saludable

```bash
docker compose ps
docker compose logs --tail=200 NOMBRE_DEL_SERVICIO
```

Los nombres válidos son `mariadb`, `codeproject-ai` y `shinobi`.

### El video funciona pero no detecta objetos

1. Confirma que el monitor tenga detección, envío de frames y detección de objetos activados.
2. Genera movimiento dentro de la región de detección.
3. Reinicia Shinobi después de crear el primer monitor.
4. Comprueba que aparezca `Connected to plugin` en los logs.
5. Comprueba que el módulo `ObjectDetection...` esté `Started` en CodeProject.AI.

### La Raspberry Pi está lenta o caliente

Reduce la frecuencia y resolución del detector, usa refrigeración activa y analiza una sola cámara a la vez. No envíes el stream principal 4K directamente al detector.
