# Azvexor Runtime Docker Images

Custom Docker images for the Azvexor Pterodactyl egg.
Published to: `ghcr.io/azvexor/runtime`

## Images

| Image Tag | Use For |
|-----------|---------|
| `ghcr.io/azvexor/runtime:php83` | PHP 8.3 + NGINX + Composer |
| `ghcr.io/azvexor/runtime:php82` | PHP 8.2 + NGINX + Composer |
| `ghcr.io/azvexor/runtime:php81` | PHP 8.1 + NGINX + Composer |
| `ghcr.io/azvexor/runtime:php80` | PHP 8.0 + NGINX + Composer |
| `ghcr.io/azvexor/runtime:php74` | PHP 7.4 + NGINX + Composer |
| `ghcr.io/azvexor/runtime:nodejs` | Node.js 22 (Next.js, React, Astro, etc.) |
| `ghcr.io/azvexor/runtime:nextjs` | Same as nodejs (alias for reseller use) |
| `ghcr.io/azvexor/runtime:static` | Static HTML / NGINX only |
| `ghcr.io/azvexor/runtime:latest` | Same as nodejs |

## Setup (One-Time)

### 1. Create a GitHub repo
Create `github.com/azvexor/runtime` (can be private).

### 2. Make packages public (for Pterodactyl to pull)
GitHub → Settings → Packages → Change visibility to **Public**

### 3. Push this repo and GitHub Actions auto-builds everything
```bash
git init
git add .
git commit -m "Initial Azvexor runtime images"
git remote add origin https://github.com/azvexor/runtime.git
git push -u origin main
```

### 4. Update egg to use your images
Change docker_images in the egg from `ghcr.io/pterodactyl/yolks:*`
to `ghcr.io/azvexor/runtime:*`

## Local Build (Testing)
```bash
# PHP 8.3
docker build --build-arg PHP_VERSION=83 -t azvexor/runtime:php83 ./php

# Node.js
docker build -t azvexor/runtime:nodejs ./nodejs

# Static
docker build -t azvexor/runtime:static ./static
```
