#!/bin/bash
# AZVEXOR PHP RUNTIME ENTRYPOINT

cd /home/container

# ─── PARSE ENV VARS ──────────────────────────────────────────────────────────
if [ -n "${APP_ENV_VARS}" ]; then
    IFS=',' read -ra VARS <<< "${APP_ENV_VARS}"
    for var in "${VARS[@]}"; do export "${var?}" 2>/dev/null || true; done
fi
if [ -n "${SECRET_ENV_VARS}" ]; then
    IFS=',' read -ra SVARS <<< "${SECRET_ENV_VARS}"
    for var in "${SVARS[@]}"; do export "${var?}" 2>/dev/null || true; done
fi

# ─── BANNER ──────────────────────────────────────────────────────────────────
if [ -n "${OVERWRITE_BANNER}" ]; then
    echo -e "${OVERWRITE_BANNER}"
else
cat << 'BANNER'
 __   ___ _  _ __  __ _  _ __  __ __
 \ \ / __| \/ ||__|| || |/ / / / | _ \
  \ \/ _  |  ' |\ \/ / ' < /  \_|   /
   \_/\___/_|\_| \_/|_|\_\____|_|_\_ 
   azvexor.dk — PHP Web Hosting Runtime
BANNER
fi

echo " ● Checking the current installation."

# ─── WEBROOT CHECK ───────────────────────────────────────────────────────────
WEBROOT="${WEBROOT:-/home/container/public}"
mkdir -p "${WEBROOT}"

# ─── AUTO PULL ───────────────────────────────────────────────────────────────
if [ "${AUTO_PULL:-0}" = "1" ] && [ -d ".git" ]; then
    echo " ● Auto-pulling latest changes..."
    git pull --quiet 2>&1 | tail -2 || true
fi

# ─── BACKUP ON RESTART ───────────────────────────────────────────────────────
if [ "${BACKUP_ON_RESTART:-0}" = "1" ] && [ -d "public" ]; then
    TS=$(date +%Y%m%d_%H%M%S)
    mkdir -p .azvexor/backups
    zip -rq ".azvexor/backups/backup_${TS}.zip" public/ 2>/dev/null || true
    echo " ● Backup created: backup_${TS}.zip"
fi

# ─── MAINTENANCE PAGE ────────────────────────────────────────────────────────
if [ "${MAINTENANCE_MODE:-0}" = "1" ]; then
    echo " ● Maintenance mode active."
    cat > "${WEBROOT}/index.php" << 'MEOF'
<!DOCTYPE html><html><head><title>Maintenance</title>
<style>body{background:#04040a;color:#e8e8f0;display:flex;align-items:center;justify-content:center;height:100vh;font-family:monospace;text-align:center}h1{color:#6c63ff}p{color:#6b6b8a}</style>
</head><body><div><h1>🔧 Under Maintenance</h1><p>We'll be back shortly. — <a href="https://azvexor.dk" style="color:#00d4aa">Azvexor Hosting</a></p></div></body></html>
MEOF
fi

# ─── CONFIGURE NGINX PORT ────────────────────────────────────────────────────
SERVER_PORT="${SERVER_PORT:-80}"
sed -i "s/{{SERVER_PORT}}/${SERVER_PORT}/g" /etc/nginx/http.d/default.conf

# ─── PHP MEMORY/UPLOAD FROM ENV ──────────────────────────────────────────────
PHP_MEMORY="${PHP_MEMORY_LIMIT:-256M}"
PHP_UPLOAD="${PHP_UPLOAD_MAX:-64M}"
PHP_EXEC="${PHP_MAX_EXEC:-60}"
sed -i "s/{{PHP_MEMORY_LIMIT}}/${PHP_MEMORY}/g" /etc/nginx/http.d/default.conf
sed -i "s/{{PHP_UPLOAD_MAX}}/${PHP_UPLOAD}/g" /etc/nginx/http.d/default.conf
sed -i "s/{{PHP_MAX_EXEC}}/${PHP_EXEC}/g" /etc/nginx/http.d/default.conf

# ─── UPDATE WEBROOT IN NGINX ─────────────────────────────────────────────────
sed -i "s|root /home/container/public;|root ${WEBROOT};|g" /etc/nginx/http.d/default.conf

# ─── NGINX EXTRA DIRECTIVES ──────────────────────────────────────────────────
if [ -n "${NGINX_EXTRA}" ]; then
    sed -i "s|# NGINX_EXTRA_PLACEHOLDER|${NGINX_EXTRA}|g" /etc/nginx/http.d/default.conf
fi

# ─── CUSTOM NGINX CONFIG ─────────────────────────────────────────────────────
if [ -n "${NGINX_CUSTOM_CONFIG}" ] && [ -f "${NGINX_CUSTOM_CONFIG}" ]; then
    cp "${NGINX_CUSTOM_CONFIG}" /etc/nginx/http.d/default.conf
    echo " ● Custom NGINX config loaded: ${NGINX_CUSTOM_CONFIG}"
fi

# ─── CRON JOBS ───────────────────────────────────────────────────────────────
if [ -n "${CRON_JOBS}" ]; then
    echo "" > /tmp/azvexor_cron
    IFS=',' read -ra JOBS <<< "${CRON_JOBS}"
    for job in "${JOBS[@]}"; do
        SCHED=$(echo "$job" | cut -d'|' -f1)
        CMD=$(echo "$job" | cut -d'|' -f2)
        echo "${SCHED} ${CMD}" >> /tmp/azvexor_cron
    done
    crontab /tmp/azvexor_cron
    echo " ● Cron jobs registered: ${#JOBS[@]}"
fi

# ─── SHOW SERVER INFO ────────────────────────────────────────────────────────
echo "╭─────────────────────────────────────────────────────────────────╮"
echo "│  Your server is running at:                                     │"
if [ -n "${DOMAIN}" ]; then
echo "│  ● https://${DOMAIN}"
fi
echo "│  ● http://${SERVER_IP:-0.0.0.0}:${SERVER_PORT}"
echo "╰─────────────────────────────────────────────────────────────────╯"

# ─── START NGINX + PHP-FPM via SUPERVISORD ───────────────────────────────────
echo " ● Starting NGINX with PHP ${PHP_VERSION:-8.3}."
exec /usr/bin/supervisord -c /etc/supervisord.conf
