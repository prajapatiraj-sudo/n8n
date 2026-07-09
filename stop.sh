#!/usr/bin/env bash
set -euo pipefail

# Stop the entire Docker Compose stack.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

docker compose down

echo "AI support platform stopped."
