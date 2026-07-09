# Production-Ready AI Support Platform

This workspace contains a Docker Compose deployment for an AI-powered customer support platform built around n8n, PostgreSQL, Redis, Qdrant, MinIO, Nginx, and optional Watchtower.

## What is included

- n8n workflow automation with queue mode and PostgreSQL persistence
- Redis-backed job execution for higher throughput
- Qdrant for semantic knowledge retrieval
- MinIO for document storage and uploads
- Nginx reverse proxy for production-style ingress
- Cloud AI provider API keys for Anthropic, OpenAI, or Google
- Watchtower for unattended container updates
- Backup and restore scripts for the main stateful services

## Directory layout

- docker-compose.yml: full stack definition
- .env.example: environment variable template
- nginx.conf: reverse proxy configuration
- start.sh: start the platform
- stop.sh: stop the platform
- update.sh: pull and recreate containers
- backup.sh: back up PostgreSQL, MinIO, Qdrant, and n8n
- restore.sh: restore the backed-up data

## Prerequisites

- Docker Engine and Docker Compose v2
- A Linux host such as Ubuntu Server
- Ports 80, 443, 5678, 9000, 9001, 6333, and 6334 available

## First deployment

1. Copy the environment template:
   ```bash
   cp .env.example .env
   ```
2. Update the placeholder secrets in .env.
3. Start the stack:
   ```bash
   ./start.sh
   ```
4. Access n8n at http://localhost/ (through nginx) or http://localhost:5678 directly.

## Operational notes

- The workflow should use your cloud AI provider API key and retrieve context from Qdrant using RAG.
- The CRM placeholders are configured as environment variables for easy replacement.
- Conversation memory should be stored in PostgreSQL and can be extended with additional tables in n8n workflows.
- For HTTPS, mount certificates into nginx/certs and enable the TLS server block in nginx.conf.

## Backup and restore

- Run backup.sh to create a timestamped backup archive.
- Run restore.sh <backup-directory> to restore state.

## Security recommendations

- Never commit .env to source control.
- Replace all default credentials before production rollout.
- Restrict ports to trusted networks or use a firewall.
- Add TLS certificates and a real domain name for public deployment.
