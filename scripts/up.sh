#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=libpq_env.sh
source "$ROOT/scripts/libpq_env.sh"

docker compose up -d
echo "waiting for postgres..."
for i in $(seq 1 60); do
  if docker compose exec -T postgres pg_isready -U aether -d aether_demo >/dev/null 2>&1; then
    break
  fi
  sleep 1
done
docker compose exec -T postgres pg_isready -U aether -d aether_demo

./scripts/migrate.sh

export AETHER_PORT="${AETHER_PORT:-3080}"
export AETHER_WORKERS="${AETHER_WORKERS:-1}"
export AETHER_OPENAPI="${AETHER_OPENAPI:-1}"
export AETHER_REQUEST_ID="${AETHER_REQUEST_ID:-1}"
export AETHER_LOG_REQUESTS="${AETHER_LOG_REQUESTS:-0}"
# Off by default: enable only behind a trusted network / ACL.
export AETHER_SHUTDOWN_ROUTE="${AETHER_SHUTDOWN_ROUTE:-0}"
export AETHER_ENV="${AETHER_ENV:-development}"
export DEMO_JWT_SECRET="${DEMO_JWT_SECRET:-aether-demo-dev-secret-change-me-32b}"
export PGHOST="${PGHOST:-127.0.0.1}"
export PGPORT="${PGPORT:-54329}"
export PGUSER="${PGUSER:-aether}"
export PGPASSWORD="${PGPASSWORD:-aether}"
export PGDATABASE="${PGDATABASE:-aether_demo}"
export NOX_POOL_WORKERS="${NOX_POOL_WORKERS:-$AETHER_WORKERS}"

echo "listening on :${AETHER_PORT} (health GET /health, docs GET /docs)"
exec noxc run main.nox
