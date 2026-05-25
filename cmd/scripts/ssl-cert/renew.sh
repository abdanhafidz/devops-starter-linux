docker run --rm \
  -v $(pwd)/app/networking/certbot/www:/var/www/certbot \
  -v $(pwd)/app/networking/certbot/conf:/etc/letsencrypt \
  certbot/certbot renew