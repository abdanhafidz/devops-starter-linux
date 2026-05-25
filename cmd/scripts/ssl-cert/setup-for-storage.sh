docker compose run --rm certbot certonly \
  --webroot \
  --webroot-path=/var/www/certbot \
  -d storage.vps.id \
  --email info@vps.id \
  --agree-tos \
  --no-eff-email