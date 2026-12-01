# aether-demo

Reference Nest-style HTTP API built on **Aether ≥ 0.17.2** (Nox ≥ 2.2.113).

Repo: https://github.com/mburakmmm/aether-demo

This repo stays **outside** the Aether core. Postgres access, JWT login, migrate, and dogfood live here so the framework package stays thin.

## What it proves

| Capability | Where |
|------------|--------|
| Postgres | `nox.postgres` via `store.nox` |
| JWT auth | `POST /api/auth/login` → `jwt_bearer` on `/api/notes*` |
| DTO validation | register / login / create-note schemas |
| OpenAPI + Swagger | `GET /openapi.json`, `GET /docs` |
| Structured request log | module interceptor → `aether.logx.info("http_request", …)` |
| Health + drain | built-in `GET /health`; `AETHER_SHUTDOWN_ROUTE` default off |
| Migrate | `scripts/migrate.sh` (process-once, never inside `build()`) |

## Quick start

Requires: Docker, `noxc` ≥ 2.2.113, Homebrew `libpq` (Nox `dlopen`s `libpq.dylib`; scripts export the keg-only path).

```sh
brew install libpq
chmod +x scripts/*.sh
./scripts/up.sh
# other terminal:
./scripts/smoke.sh
```

Defaults: Postgres on `localhost:54329`, API on `:3080`.

Env knobs:

- `DATABASE_URL` or `PGHOST` / `PGPORT` / `PGUSER` / `PGPASSWORD` / `PGDATABASE`
- `DEMO_JWT_SECRET` — required when `AETHER_ENV=production` (dev has a local default)
- `AETHER_SHUTDOWN_ROUTE` — default **off** in `scripts/up.sh`; enable only behind a trusted network
- `AETHER_*` — see [Aether OPERATIONS](https://github.com/mburakmmm/aether/blob/master/docs/OPERATIONS.md)

## Layout

```
migrations/001_init.sql   schema
migrate.nox               apply migrations (process-once)
db.nox                    conninfo helpers
store.nox                 users + notes
main.nox                  Aether modules + serve
scripts/up.sh             compose + migrate + serve
scripts/smoke.sh          register → login → protected notes
```

## Dogfood

Long-running local use is intentional. Framework regressions should surface here first, then land as Aether tests/fixes — not by growing the core with ORM or adapters.
