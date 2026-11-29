#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=libpq_env.sh
source "$ROOT/scripts/libpq_env.sh"
export DEMO_ROOT="$ROOT"
export PGHOST="${PGHOST:-127.0.0.1}"
export PGPORT="${PGPORT:-54329}"
export PGUSER="${PGUSER:-aether}"
export PGPASSWORD="${PGPASSWORD:-aether}"
export PGDATABASE="${PGDATABASE:-aether_demo}"
cd "$ROOT"
noxc fetch
noxc run migrate.nox
