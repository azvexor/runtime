# ╔══════════════════════════════════════════════════╗
# ║        AZVEXOR PHP RUNTIME IMAGE                ║
# ║  Supports: PHP 7.4 / 8.0 / 8.1 / 8.2 / 8.3    ║
# ║  Includes: NGINX, PHP-FPM, Composer,            ║
# ║            Node.js, npm, git, curl, cron        ║
# ╚══════════════════════════════════════════════════╝

FROM --platform=$BUILDPLATFORM alpine:3.19

LABEL maintainer="admin@azvexor.dk"
LABEL org.opencontainers.image.title="Azvexor PHP Runtime"
LABEL org.opencontainers.image.description="PHP + NGINX web hosting image for Azvexor"
LABEL org.opencontainers.image.source="https://github.com/azvexor/runtime"

# ─── BUILD ARGS ───────────────────────────────────────────────────────────────
# PHP_VERSION: 83 | 82 | 81 | 80 | 74
ARG PHP_VERSION=83

# ─── INSTALL PACKAGES ─────────────────────────────────────────────────────────
RUN apk update && apk upgrade && \
    apk add --no-cache \
        nginx \
        supervisor \
        curl \
        wget \
        git \
        zip \
        unzip \
        openssl \
        ca-certificates \
        nodejs \
        npm \
        bash \
        dcron \
        tzdata \
        # PHP and common extensions — installed via PHP version arg
        php${PHP_VERSION} \
        php${PHP_VERSION}-fpm \
        php${PHP_VERSION}-cli \
        php${PHP_VERSION}-opcache \
        php${PHP_VERSION}-mbstring \
        php${PHP_VERSION}-curl \
        php${PHP_VERSION}-json \
        php${PHP_VERSION}-pdo \
        php${PHP_VERSION}-pdo_mysql \
        php${PHP_VERSION}-pdo_sqlite \
        php${PHP_VERSION}-mysqli \
        php${PHP_VERSION}-gd \
        php${PHP_VERSION}-zip \
        php${PHP_VERSION}-xml \
        php${PHP_VERSION}-xmlwriter \
        php${PHP_VERSION}-simplexml \
        php${PHP_VERSION}-tokenizer \
        php${PHP_VERSION}-fileinfo \
        php${PHP_VERSION}-intl \
        php${PHP_VERSION}-bcmath \
        php${PHP_VERSION}-ctype \
        php${PHP_VERSION}-session \
        php${PHP_VERSION}-dom \
        php${PHP_VERSION}-openssl \
    && \
    # ─── COMPOSER ──────────────────────────────────────────────────────────
    curl -sS https://getcomposer.org/installer | php -- \
        --install-dir=/usr/local/bin --filename=composer && \
    # ─── CREATE USER (Pterodactyl requires 'container' user) ───────────────
    adduser -D -h /home/container container && \
    # ─── DIRS ──────────────────────────────────────────────────────────────
    mkdir -p /home/container/public \
             /home/container/logs \
             /home/container/.azvexor \
             /run/nginx \
             /var/log/nginx \
             /var/log/php-fpm \
             /var/run && \
    chown -R container:container /home/container && \
    # ─── SYMLINK PHP ───────────────────────────────────────────────────────
    ln -sf /usr/bin/php${PHP_VERSION} /usr/bin/php && \
    ln -sf /usr/sbin/php-fpm${PHP_VERSION} /usr/sbin/php-fpm && \
    # ─── CLEAN UP ──────────────────────────────────────────────────────────
    rm -rf /var/cache/apk/* /tmp/*

# ─── NGINX CONFIG ─────────────────────────────────────────────────────────────
COPY nginx.conf /etc/nginx/nginx.conf
COPY vhost.conf /etc/nginx/http.d/default.conf

# ─── PHP-FPM CONFIG ───────────────────────────────────────────────────────────
COPY php-fpm.conf /etc/php${PHP_VERSION}/php-fpm.d/www.conf

# ─── SUPERVISORD CONFIG ───────────────────────────────────────────────────────
COPY supervisord.conf /etc/supervisord.conf

# ─── ENTRYPOINT ───────────────────────────────────────────────────────────────
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

CMD ["/bin/bash", "/entrypoint.sh"]
