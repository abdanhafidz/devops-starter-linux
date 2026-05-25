#!/usr/bin/env bash
set -e

docker compose run --rm certbot certonly \
  --webroot \
  --webroot-path=/var/www/certbot \
  -d vps.id \
  -d dev.vps.id \
  --email admin@vps.id \
  --agree-tos \
  --no-eff-email
