#!/usr/bin/env bash
set -euo pipefail

# Start the AI support platform using Docker Compose.
# This script creates a local .env file from the example if needed.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

mkdir -p nginx/certs backups

if [[ ! -f .env ]]; then
  cp .env.example .env
fi

set -a
source .env
set +a

if ! grep -q '^N8N_ENCRYPTION_KEY=' .env || [[ "$(grep '^N8N_ENCRYPTION_KEY=' .env | cut -d= -f2-)" == "change-me-32-byte-key" ]]; then
  sed -i "s|^N8N_ENCRYPTION_KEY=.*|N8N_ENCRYPTION_KEY=$(openssl rand -hex 24)|" .env
fi

docker compose up -d --build

echo "AI support platform started."
echo "Open http://localhost/ to access n8n through nginx."
echo "Default credentials: ${N8N_USER:-admin}/${N8N_PASSWORD:-change-me}"
