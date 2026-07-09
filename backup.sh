#!/usr/bin/env bash
set -euo pipefail

# Create timestamped backups of PostgreSQL, MinIO, Qdrant, and n8n data.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [[ -f .env ]]; then
  set -a
  source .env
  set +a
fi

TS="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$ROOT_DIR/backups/$TS"
mkdir -p "$BACKUP_DIR"

# PostgreSQL backup.
docker compose exec -T postgres pg_dump -U "${POSTGRES_USER:-postgres}" "${POSTGRES_DB:-n8n}" > "$BACKUP_DIR/postgres.sql"

# MinIO data is backed up by copying the persistent volume content from the host path.
# The Docker volume path is resolved via docker volume inspect.
VOLUME_ROOT="$(docker volume inspect ai-support-platform_minio_data --format '{{ .Mountpoint }}' 2>/dev/null || true)"
if [[ -n "$VOLUME_ROOT" ]]; then
  mkdir -p "$BACKUP_DIR/minio"
  tar -czf "$BACKUP_DIR/minio.tar.gz" -C "$VOLUME_ROOT" .
fi

# Qdrant backup is a snapshot directory export.
QDRANT_ROOT="$(docker volume inspect ai-support-platform_qdrant_data --format '{{ .Mountpoint }}' 2>/dev/null || true)"
if [[ -n "$QDRANT_ROOT" ]]; then
  mkdir -p "$BACKUP_DIR/qdrant"
  tar -czf "$BACKUP_DIR/qdrant.tar.gz" -C "$QDRANT_ROOT" .
fi

# n8n backup.
N8N_ROOT="$(docker volume inspect ai-support-platform_n8n_data --format '{{ .Mountpoint }}' 2>/dev/null || true)"
if [[ -n "$N8N_ROOT" ]]; then
  mkdir -p "$BACKUP_DIR/n8n"
  tar -czf "$BACKUP_DIR/n8n.tar.gz" -C "$N8N_ROOT" .
fi

echo "Backup completed at $BACKUP_DIR"
