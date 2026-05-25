#!/bin/bash

echo "🛑 Stopping all running Docker containers..."

CONTAINERS=$(docker ps -q)

if [ -z "$CONTAINERS" ]; then
  echo "✅ No running containers found."
else
  docker stop $CONTAINERS
  echo "✅ All containers stopped."
fi
