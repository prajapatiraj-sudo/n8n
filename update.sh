#!/usr/bin/env bash
set -euo pipefail

# Pull latest images and recreate the stack.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

docker compose pull
docker compose up -d --remove-orphans

echo "Containers updated successfully."
