#!/usr/bin/env bash
set -e

echo "🚀 Starting Docker stack..."
echo "=============================="

# Pull & build
docker compose pull
docker compose build

# Start containers
docker compose up -d

echo ""
echo "✅ Docker stack is running!"
echo "=============================="

# ==========================
# SHOW RUNNING CONTAINERS
# ==========================
echo ""
echo "📦 Running containers:"
docker ps

# ==========================
# SHOW COMPOSE STATUS
# ==========================
echo ""
echo "📊 Docker Compose status:"
docker compose ps

# ==========================
# SHOW LOGS (TAIL)
# ==========================
echo ""
echo "📜 Recent logs (last 50 lines per container):"
docker compose logs --tail=50

echo ""
echo "🎉 Done! All services should be up and running."
