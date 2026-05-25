#!/usr/bin/env bash
set -e


NGINX_DIR="app/networking/nginx"
CONF_DIR="app/networking/nginx/conf.d"

DOMAIN_PROD="api.vps.id"
DOMAIN_DEV="dev-api.vps.id"

UPSTREAM_PROD="backend_production:8080"
UPSTREAM_DEV="backend_development:8080"

docker compose run --rm certbot certonly \
  --webroot \
  --webroot-path=/var/www/certbot \
  -d api.vps.id \
  -d dev-api.vps.id \
  --email admin@vps.id \
  --agree-tos \
  --no-eff-email
echo "🧩 Writing HTTPS config..."

cat > "$NGINX_DIR/conf.d/https.conf" <<EOF
server {
    listen 443 ssl http2;
    server_name ${DOMAIN_PROD};

    ssl_certificate /etc/letsencrypt/live/${DOMAIN_PROD}/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/${DOMAIN_PROD}/privkey.pem;

    location / {
        proxy_pass http://backend_production:8080;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}

server {
    listen 443 ssl http2;
    server_name ${DOMAIN_DEV};

    ssl_certificate /etc/letsencrypt/live/${DOMAIN_DEV}/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/${DOMAIN_DEV}/privkey.pem;

    location / {
        proxy_pass http://backend_development:8080;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

echo "🔄 Reloading nginx..."
docker exec "$NGINX_CONTAINER" nginx -t
docker exec "$NGINX_CONTAINER" nginx -s reload

echo "✅ HTTPS enabled!"
