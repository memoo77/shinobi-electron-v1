FROM node:22-bookworm-slim

ARG DEBIAN_FRONTEND=noninteractive
ARG SHINOBI_REF=1a9cdc5ba53e5ef358573a073d6f86cb681e07a9
ARG SHINOBI_PLUGIN_REF=4f8b0f35f42041781e428deade8906da6f954180

LABEL org.opencontainers.image.title="shinobi-electron-v1" \
      org.opencontainers.image.description="Shinobi DVR with CodeProject.AI integration for Raspberry Pi 5 ARM64" \
      org.opencontainers.image.source="https://github.com/memoo77/shinobi-electron-v1" \
      org.opencontainers.image.url="https://hub.docker.com/r/gcortesvargas/shinobi-electron-v1" \
      org.opencontainers.image.version="v1"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        default-mysql-client \
        ffmpeg \
        git \
        procps \
    && rm -rf /var/lib/apt/lists/*

RUN git init /opt/shinobi \
    && cd /opt/shinobi \
    && git remote add origin https://gitlab.com/Shinobi-Systems/Shinobi.git \
    && git fetch --depth 1 origin "${SHINOBI_REF}" \
    && git checkout --detach FETCH_HEAD \
    && npm install \
    && npm install --global pm2

RUN git init /tmp/shinobi-plugins \
    && cd /tmp/shinobi-plugins \
    && git remote add origin https://gitlab.com/Shinobi-Systems/shinobi-plugins.git \
    && git fetch --depth 1 origin "${SHINOBI_PLUGIN_REF}" \
    && git checkout --detach FETCH_HEAD \
    && cp -a plugins/codeproject-ai-1-0-0 /opt/shinobi/plugins/codeproject-ai-1-0-0 \
    && rm -rf /tmp/shinobi-plugins

COPY codeproject-ai-2.9.patch /tmp/codeproject-ai-2.9.patch
RUN cd /opt/shinobi \
    && git apply /tmp/codeproject-ai-2.9.patch \
    && cd plugins/codeproject-ai-1-0-0 \
    && npm install --omit=dev \
    && rm /tmp/codeproject-ai-2.9.patch

COPY codeproject-ai.conf.json /opt/shinobi/plugins/codeproject-ai-1-0-0/conf.json
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR /home/Shinobi
EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]
