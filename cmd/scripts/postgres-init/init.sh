#!/bin/bash
set -e

DEV_PASSWORD="$(cat /run/secrets/backend_development_db_password)"
PROD_PASSWORD="$(cat /run/secrets/backend_production_db_password)"

psql -v ON_ERROR_STOP=1 \
  -v DEV_PASSWORD="'$DEV_PASSWORD'" \
  -v PROD_PASSWORD="'$PROD_PASSWORD'" \
  -f /docker-entrypoint-initdb.d/init.sql
