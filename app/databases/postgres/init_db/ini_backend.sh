#!/bin/bash
set -e

POSTGRES_USER=$(cat /run/secrets/postgres_user)
POSTGRES_DB_NAME=$(cat /run/secrets/postgres_db)

BACKEND_DB_USER=$(cat /run/secrets/backend_production_db_user)
BACKEND_DB_PASS=$(cat /run/secrets/backend_production_db_password)
BACKEND_DB_NAME=$(cat /run/secrets/backend_production_db_name)

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB_NAME" <<-EOSQL

DO \$\$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$BACKEND_DB_USER') THEN
      CREATE ROLE $BACKEND_DB_USER WITH LOGIN PASSWORD '$BACKEND_DB_PASS';
   END IF;
END
\$\$;

CREATE DATABASE $BACKEND_DB_NAME OWNER $BACKEND_DB_USER;

GRANT ALL PRIVILEGES ON DATABASE $BACKEND_DB_NAME TO $BACKEND_DB_USER;

EOSQL