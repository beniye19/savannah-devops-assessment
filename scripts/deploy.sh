#!/bin/bash
# Runs on the VM through SSM. Usage: deploy.sh <image-tag>
set -euo pipefail
cd /opt/app/release
docker load -i image.tar
cp /opt/app/.env .env
echo "IMAGE_TAG=$1" >> .env
docker compose up -d --remove-orphans
for i in $(seq 1 20); do
  curl -fs http://127.0.0.1:3000/healthz && exit 0
  sleep 3
done
echo "health check failed" >&2
exit 1
