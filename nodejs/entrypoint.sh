#!/bin/bash
# AZVEXOR NODE.JS RUNTIME ENTRYPOINT

cd /home/container

# Parse env vars
if [ -n "${APP_ENV_VARS}" ]; then
    IFS=',' read -ra VARS <<< "${APP_ENV_VARS}"
    for var in "${VARS[@]}"; do export "${var?}" 2>/dev/null || true; done
fi
if [ -n "${SECRET_ENV_VARS}" ]; then
    IFS=',' read -ra SVARS <<< "${SECRET_ENV_VARS}"
    for var in "${SVARS[@]}"; do export "${var?}" 2>/dev/null || true; done
fi

# Banner
if [ -n "${OVERWRITE_BANNER}" ]; then
    echo -e "${OVERWRITE_BANNER}"
else
cat << 'BANNER'
 __   ___ _  _ __  __ _  _ __  __ __
 \ \ / __| \/ ||__|| || |/ / / / | _ \
  \ \/ _  |  ' |\ \/ / ' < /  \_|   /
   \_/\___/_|\_| \_/|_|\_\____|_|_\_/ 
   azvexor.dk — Node.js Hosting Runtime
BANNER
fi

echo " ● Checking the current installation."

# Auto pull
if [ "${AUTO_PULL:-0}" = "1" ] && [ -d ".git" ]; then
    echo " ● Auto-pulling latest changes..."
    git pull --quiet 2>&1 | tail -2 || true
fi

# Backup
if [ "${BACKUP_ON_RESTART:-0}" = "1" ] && [ -d "public" ]; then
    TS=$(date +%Y%m%d_%H%M%S)
    mkdir -p .azvexor/backups
    zip -rq ".azvexor/backups/backup_${TS}.zip" public/ 2>/dev/null || true
fi

# Configure NGINX ports
SERVER_PORT="${SERVER_PORT:-3000}"
APP_PORT="${APP_PORT:-3000}"
sed -i "s/{{SERVER_PORT}}/${SERVER_PORT}/g" /etc/nginx/http.d/default.conf
sed -i "s/{{APP_PORT}}/${APP_PORT}/g" /etc/nginx/http.d/default.conf

# Start NGINX in background
nginx &

# Cron
if [ -n "${CRON_JOBS}" ]; then
    IFS=',' read -ra JOBS <<< "${CRON_JOBS}"
    for job in "${JOBS[@]}"; do
        SCHED=$(echo "$job" | cut -d'|' -f1)
        CMD=$(echo "$job" | cut -d'|' -f2)
        echo "${SCHED} ${CMD}" >> /tmp/azvexor_cron
    done
    crontab /tmp/azvexor_cron
    crond &
fi

# Show info
echo "╭─────────────────────────────────────────────────────────────────╮"
echo "│  Your server is running at:                                     │"
if [ -n "${DOMAIN}" ]; then
echo "│  ● https://${DOMAIN}"
fi
echo "│  ● http://${SERVER_IP:-0.0.0.0}:${SERVER_PORT}"
echo "╰─────────────────────────────────────────────────────────────────╯"

# Run app
if [ -n "${CUSTOM_COMMAND}" ]; then
    echo " ● Running: ${CUSTOM_COMMAND}"
    eval "${CUSTOM_COMMAND}"
else
    START_CMD="${NODE_START_CMD:-npm start}"
    echo " ● Running: ${START_CMD}"
    eval "${START_CMD}"
fi
