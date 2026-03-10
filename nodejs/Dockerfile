# ╔══════════════════════════════════════════════════╗
# ║       AZVEXOR NODE.JS RUNTIME IMAGE             ║
# ║  Supports: Next.js, React, Astro, Nuxt,         ║
# ║            SvelteKit, Remix, Vite, Bun           ║
# ║  Includes: Node.js 22 LTS, npm, git, curl       ║
# ╚══════════════════════════════════════════════════╝

FROM --platform=$BUILDPLATFORM node:22-alpine3.19

LABEL maintainer="admin@azvexor.dk"
LABEL org.opencontainers.image.title="Azvexor Node.js Runtime"
LABEL org.opencontainers.image.source="https://github.com/azvexor/runtime"

RUN apk update && apk upgrade && \
    apk add --no-cache \
        bash \
        git \
        curl \
        wget \
        zip \
        unzip \
        openssl \
        ca-certificates \
        nginx \
        dcron \
        tzdata \
    && \
    # Create Pterodactyl-required container user
    adduser -D -h /home/container container 2>/dev/null || true && \
    # Dirs
    mkdir -p /home/container/public \
             /home/container/logs \
             /home/container/.azvexor \
             /run/nginx \
    && \
    chown -R container:container /home/container && \
    # Clean
    rm -rf /var/cache/apk/* /tmp/*

COPY entrypoint.sh /entrypoint.sh
COPY nginx-node.conf /etc/nginx/http.d/default.conf
RUN chmod +x /entrypoint.sh

USER container
ENV USER=container HOME=/home/container NODE_ENV=production
WORKDIR /home/container

CMD ["/bin/bash", "/entrypoint.sh"]
