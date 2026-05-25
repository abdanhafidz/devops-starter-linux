#!/usr/bin/env bash
set -e

NGINX_DIR="app/networking/nginx"
CONF_DIR="app/networking/nginx/conf.d"

DOMAIN_PROD="api.vps.id"
DOMAIN_DEV="dev-api.vps.id"

UPSTREAM_PROD="backend_production:8080"
UPSTREAM_DEV="backend_development:8080"

echo "🧩 Generating NGINX config..."

mkdir -p "$CONF_DIR"

cat > "$CONF_DIR/api.conf" <<EOF
# =====================
# HTTP ONLY (pre-SSL)
# =====================

server {
    listen 80;
    server_name ${DOMAIN_PROD};

    location / {
        proxy_pass http://${UPSTREAM_PROD};
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}

server {
    listen 80;
    server_name ${DOMAIN_DEV};

    location / {
        proxy_pass http://${UPSTREAM_DEV};
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

echo "✅ NGINX HTTP config generated."
