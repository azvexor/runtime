#!/bin/bash
cd /home/container

if [ -n "${OVERWRITE_BANNER}" ]; then
    echo -e "${OVERWRITE_BANNER}"
else
cat << 'BANNER'
 __   ___ _  _ __  __ _  _ __  __ __
   azvexor.dk — Static Hosting Runtime
BANNER
fi

echo " ● Checking the current installation."

WEBROOT="${WEBROOT:-/home/container/public}"
SERVER_PORT="${SERVER_PORT:-80}"
mkdir -p "${WEBROOT}"

if [ "${AUTO_PULL:-0}" = "1" ] && [ -d ".git" ]; then
    git pull --quiet 2>&1 | tail -2 || true
fi

# Set real values in NGINX config
sed -i "s/{{SERVER_PORT}}/${SERVER_PORT}/g" /etc/nginx/http.d/default.conf
sed -i "s|{{WEBROOT}}|${WEBROOT}|g" /etc/nginx/http.d/default.conf

if [ -n "${NGINX_EXTRA}" ]; then
    sed -i "s|# NGINX_EXTRA_PLACEHOLDER|${NGINX_EXTRA}|g" /etc/nginx/http.d/default.conf
fi

echo "╭─────────────────────────────────────────────────────────────────╮"
echo "│  Your server is running at:                                     │"
if [ -n "${DOMAIN}" ]; then
echo "│  ● https://${DOMAIN}"
fi
echo "│  ● http://${SERVER_IP:-0.0.0.0}:${SERVER_PORT}"
echo "╰─────────────────────────────────────────────────────────────────╯"

echo " ● Started NGINX (static HTML)."
exec nginx -g "daemon off;"
