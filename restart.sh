#!/bin/bash

echo "🔄 Restarting Docker service..."

sudo systemctl restart docker

sleep 3

echo "🚀 Starting containers via docker compose..."

docker compose up -d

echo "✅ Docker restarted successfully."
