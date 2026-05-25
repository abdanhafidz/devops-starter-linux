#!/bin/bash
set -e

echo "🚀 Starting Supabase/Postgres bootstrap..."

# =========================
# SECRETS
# =========================
POSTGRES_USER=$(cat /run/secrets/postgres_user 2>/dev/null || echo "postgres")
POSTGRES_DB_NAME=$(cat /run/secrets/postgres_db)

SUPABASE_DB_USER=$(cat /run/secrets/supabase_db_user)
SUPABASE_DB_PASS=$(cat /run/secrets/supabase_db_password)
SUPABASE_DB_NAME=$(cat /run/secrets/supabase_db_name)

# =========================
# SAFETY CHECK - ROLE POSTGRES
# =========================
psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname postgres <<-EOSQL

DO \$\$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'postgres') THEN
      CREATE ROLE postgres WITH LOGIN SUPERUSER PASSWORD 'postgres';
   END IF;
END
\$\$;

EOSQL

# =========================
# CORE ROLES (SUPABASE REQUIRED)
# =========================
psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname postgres <<-EOSQL

DO \$\$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'anon') THEN
      CREATE ROLE anon NOLOGIN;
   END IF;

   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'authenticated') THEN
      CREATE ROLE authenticated NOLOGIN;
   END IF;

   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'service_role') THEN
      CREATE ROLE service_role NOLOGIN BYPASSRLS;
   END IF;
END
\$\$;

EOSQL

# =========================
# APP ROLE
# =========================
psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname postgres <<-EOSQL

DO \$\$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '$SUPABASE_DB_USER') THEN
      CREATE ROLE $SUPABASE_DB_USER WITH LOGIN PASSWORD '$SUPABASE_DB_PASS';
   END IF;
END
\$\$;

EOSQL

# =========================
# DATABASE CREATE (SAFE OUTSIDE DO)
# =========================
echo "📦 Ensuring database exists..."

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname postgres \
  -tAc "SELECT 1 FROM pg_database WHERE datname = '$SUPABASE_DB_NAME'" \
  | grep -q 1 || \
psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname postgres \
  -c "CREATE DATABASE $SUPABASE_DB_NAME OWNER $SUPABASE_DB_USER"

# =========================
# GRANTS
# =========================
psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname postgres <<-EOSQL

GRANT ALL PRIVILEGES ON DATABASE $SUPABASE_DB_NAME TO $SUPABASE_DB_USER;

EOSQL

echo "✅ Bootstrap completed successfully"