#!/bin/bash
# ╔══════════════════════════════════════════════════╗
# ║         AZVEXOR RUNTIME ENTRYPOINT              ║
# ╚══════════════════════════════════════════════════╝

cd /home/container

# ─── PARSE APP ENV VARS ──────────────────────────────────────────────────────
if [ -n "${APP_ENV_VARS}" ]; then
    IFS=',' read -ra VARS <<< "${APP_ENV_VARS}"
    for var in "${VARS[@]}"; do
        export "${var?}"
    done
fi
if [ -n "${SECRET_ENV_VARS}" ]; then
    IFS=',' read -ra SVARS <<< "${SECRET_ENV_VARS}"
    for var in "${SVARS[@]}"; do
        export "${var?}"
    done
fi

# ─── BANNER ──────────────────────────────────────────────────────────────────
if [ -n "${OVERWRITE_BANNER}" ]; then
    echo -e "${OVERWRITE_BANNER}"
else
    echo " "
    echo " __   __   ___  _  _  __  __  ___  ___  "
    echo " / \\ /_  \\  \\ \\| || |/ / / _\\/ _ \\| _ \\ "
    echo "| O ||  \\ \\  \\ \\ || ' < \\ \\/ /_\\ \\  _/ "
    echo " \\_/ \\___/  \\_/|_||_|\\_\\___/\\___/|_|   "
    echo "   azvexor.dk — Web Hosting Runtime"
    echo " "
fi

# ─── AUTO PULL ───────────────────────────────────────────────────────────────
if [ "${AUTO_PULL:-0}" = "1" ]; then
    if [ -n "${GITHUB_REPO}" ] && [ -f ".git/config" ]; then
        echo "[Azvexor] Auto-pulling latest from ${GITHUB_REPO}..."
        git pull --quiet 2>&1 | tail -3 || true
    fi
fi

# ─── BACKUP ON RESTART ───────────────────────────────────────────────────────
if [ "${BACKUP_ON_RESTART:-0}" = "1" ] && [ -d "public" ]; then
    TS=$(date +%Y%m%d_%H%M%S)
    mkdir -p .azvexor/backups
    zip -rq ".azvexor/backups/backup_${TS}.zip" public/ 2>/dev/null || true
    echo "[Azvexor] Backup created: backup_${TS}.zip"
fi

# ─── DOMAIN LIST ─────────────────────────────────────────────────────────────
PRIMARY_DOMAIN="${DOMAIN:-localhost}"
ALL_DOMAINS="${PRIMARY_DOMAIN}"
MAX_DOM="${MAX_DOMAINS:-1}"
for i in 2 3 4 5 6 7 8 9 10 11 12 13 14; do
    eval DVAL="\${DOMAIN_${i}:-}"
    if [ -n "$DVAL" ] && [ "$i" -le "$MAX_DOM" ]; then
        ALL_DOMAINS="${ALL_DOMAINS} ${DVAL}"
    fi
done

# ─── MAINTENANCE MODE ────────────────────────────────────────────────────────
if [ "${MAINTENANCE_MODE:-0}" = "1" ]; then
    echo "[Azvexor] Maintenance mode ACTIVE — serving maintenance page."
    mkdir -p /home/container/public
    cat > /tmp/maintenance.html << 'MEOF'
<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Maintenance — Azvexor Hosting</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=Syne:wght@700;800&family=Space+Mono&display=swap');
*{box-sizing:border-box;margin:0;padding:0}
body{background:#04040a;color:#e8e8f0;font-family:'Space Mono',monospace;display:flex;align-items:center;justify-content:center;min-height:100vh;text-align:center}
body::before{content:'';position:fixed;inset:0;background:radial-gradient(ellipse 60% 50% at 50% 50%,rgba(108,99,255,.1) 0%,transparent 70%);pointer-events:none}
.wrap{max-width:480px;padding:40px 24px;position:relative;z-index:1}
.icon{font-size:3rem;margin-bottom:24px;display:block;animation:spin 4s linear infinite}
@keyframes spin{0%,100%{transform:rotate(0deg)}50%{transform:rotate(10deg)}from{}}
h1{font-family:'Syne',sans-serif;font-weight:800;font-size:2rem;margin-bottom:12px}
h1 span{background:linear-gradient(135deg,#6c63ff,#00d4aa);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text}
p{color:#6b6b8a;font-size:.85rem;line-height:1.7;margin-bottom:32px}
.badge{display:inline-flex;align-items:center;gap:8px;background:rgba(108,99,255,.1);border:1px solid rgba(108,99,255,.25);border-radius:20px;padding:8px 16px;font-size:.72rem;color:#a09aff}
.dot{width:8px;height:8px;border-radius:50%;background:#6c63ff;animation:pulse 1.5s infinite}
@keyframes pulse{0%,100%{opacity:1}50%{opacity:.3}}
.footer{margin-top:40px;font-size:.7rem;color:#3d3d5c}
.footer a{color:#6c63ff;text-decoration:none}
</style>
</head>
<body>
<div class="wrap">
  <span class="icon">🔧</span>
  <h1>Down for<br/><span>Maintenance</span></h1>
  <p>We're making some improvements. This won't take long — check back soon.</p>
  <div class="badge"><span class="dot"></span>Work in progress</div>
  <div class="footer"><p>Powered by <a href="https://azvexor.dk">Azvexor Hosting</a></p></div>
</div>
</body></html>
MEOF
    cp /tmp/maintenance.html /home/container/public/index.html
fi

# ─── PRINT SERVER INFO ───────────────────────────────────────────────────────
SERVER_PORT="${SERVER_PORT:-$(echo $SERVER_IP | cut -d: -f2 2>/dev/null || echo '80')}"
echo "╭─────────────────────────────────────────────────────────────────╮"
echo "│  Your server is running at:                                     │"
if [ -n "${DOMAIN}" ]; then
echo "│  ● https://${DOMAIN}"
fi
echo "│  ● http://${SERVER_IP:-0.0.0.0}:${SERVER_PORT:-80}"
echo "╰─────────────────────────────────────────────────────────────────╯"

# ─── RUN STARTUP COMMAND ─────────────────────────────────────────────────────
MODIFIED_STARTUP=$(eval echo "$(echo ${STARTUP} | sed -e 's/{{/${/g' -e 's/}}/}/g')")
echo "[Azvexor] Starting: ${MODIFIED_STARTUP}"
eval "${MODIFIED_STARTUP}"
