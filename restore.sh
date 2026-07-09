#!/usr/bin/env bash
set -euo pipefail

# Restore backups from the backups directory.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [[ -f .env ]]; then
  set -a
  source .env
  set +a
fi

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <backup-directory>" >&2
  exit 1
fi

BACKUP_ROOT="$1"
if [[ ! -d "$BACKUP_ROOT" ]]; then
  echo "Backup directory not found: $BACKUP_ROOT" >&2
  exit 1
fi

if [[ -f "$BACKUP_ROOT/postgres.sql" ]]; then
  docker compose exec -T postgres psql -U "${POSTGRES_USER:-postgres}" -d postgres -c "DROP DATABASE IF EXISTS \"${POSTGRES_DB:-n8n}\";"
  docker compose exec -T postgres psql -U "${POSTGRES_USER:-postgres}" -d postgres -c "CREATE DATABASE \"${POSTGRES_DB:-n8n}\";"
  docker compose exec -T postgres psql -U "${POSTGRES_USER:-postgres}" -d "${POSTGRES_DB:-n8n}" < "$BACKUP_ROOT/postgres.sql"
fi

if [[ -f "$BACKUP_ROOT/minio.tar.gz" ]]; then
  docker compose stop minio || true
  docker compose rm -sf minio || true
  docker volume rm ai-support-platform_minio_data >/dev/null 2>&1 || true
  docker volume create ai-support-platform_minio_data >/dev/null
  MINIO_MOUNTPOINT="$(docker volume inspect ai-support-platform_minio_data --format '{{ .Mountpoint }}')"
  mkdir -p "$MINIO_MOUNTPOINT"
  tar -xzf "$BACKUP_ROOT/minio.tar.gz" -C "$MINIO_MOUNTPOINT"
fi

if [[ -f "$BACKUP_ROOT/qdrant.tar.gz" ]]; then
  docker compose stop qdrant || true
  docker compose rm -sf qdrant || true
  docker volume rm ai-support-platform_qdrant_data >/dev/null 2>&1 || true
  docker volume create ai-support-platform_qdrant_data >/dev/null
  QDRANT_MOUNTPOINT="$(docker volume inspect ai-support-platform_qdrant_data --format '{{ .Mountpoint }}')"
  mkdir -p "$QDRANT_MOUNTPOINT"
  tar -xzf "$BACKUP_ROOT/qdrant.tar.gz" -C "$QDRANT_MOUNTPOINT"
fi

if [[ -f "$BACKUP_ROOT/n8n.tar.gz" ]]; then
  docker compose stop n8n || true
  docker compose rm -sf n8n || true
  docker volume rm ai-support-platform_n8n_data >/dev/null 2>&1 || true
  docker volume create ai-support-platform_n8n_data >/dev/null
  N8N_MOUNTPOINT="$(docker volume inspect ai-support-platform_n8n_data --format '{{ .Mountpoint }}')"
  mkdir -p "$N8N_MOUNTPOINT"
  tar -xzf "$BACKUP_ROOT/n8n.tar.gz" -C "$N8N_MOUNTPOINT"
fi

docker compose up -d

echo "Restore completed from $BACKUP_ROOT"
