#!/bin/bash

echo "⚠️ WARNING: This will REMOVE all Docker containers, images, volumes, and networks."
read -p "Are you sure? (y/N): " confirm

if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
  echo "❌ Aborted."
  exit 1
fi

echo "🧹 Stopping all containers..."
docker stop $(docker ps -aq) 2>/dev/null

echo "🗑 Removing all containers..."
docker rm $(docker ps -aq) 2>/dev/null

echo "🗑 Removing all images..."
docker rmi -f $(docker images -q) 2>/dev/null

echo "🗑 Removing all volumes..."
docker volume rm $(docker volume ls -q) 2>/dev/null

echo "🗑 Removing all networks..."
docker network rm $(docker network ls -q) 2>/dev/null

echo "✅ Docker reset complete."
