# ╔══════════════════════════════════════════════════╗
# ║     AZVEXOR STATIC HTML RUNTIME IMAGE           ║
# ║  Pure HTML/CSS/JS via NGINX                     ║
# ╚══════════════════════════════════════════════════╝

FROM --platform=$BUILDPLATFORM alpine:3.19

LABEL maintainer="admin@azvexor.dk"
LABEL org.opencontainers.image.title="Azvexor Static Runtime"

RUN apk update && apk upgrade && \
    apk add --no-cache \
        nginx \
        bash \
        git \
        curl \
        dcron \
        tzdata \
        ca-certificates \
    && \
    adduser -D -h /home/container container 2>/dev/null || true && \
    mkdir -p /home/container/public \
             /home/container/logs \
             /home/container/.azvexor \
             /run/nginx \
    && \
    chown -R container:container /home/container && \
    rm -rf /var/cache/apk/* /tmp/*

COPY entrypoint.sh /entrypoint.sh
COPY nginx-static.conf /etc/nginx/http.d/default.conf
RUN chmod +x /entrypoint.sh

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

CMD ["/bin/bash", "/entrypoint.sh"]
