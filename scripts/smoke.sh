#!/usr/bin/env bash
set -euo pipefail
BASE="${1:-http://127.0.0.1:3080}"
EMAIL="dogfood-$(date +%s)@example.com"
PASS="correct-horse-battery"

echo "== health =="
curl -fsS "$BASE/health" | tee /tmp/aether-demo-health.json
echo

echo "== register =="
curl -fsS -X POST "$BASE/api/auth/register" \
  -H 'content-type: application/json' \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASS\"}" | tee /tmp/aether-demo-user.json
echo

echo "== login =="
TOKEN="$(curl -fsS -X POST "$BASE/api/auth/login" \
  -H 'content-type: application/json' \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASS\"}" | python3 -c 'import sys,json; print(json.load(sys.stdin)["access_token"])')"
test -n "$TOKEN"

echo "== protected notes (unauthorized) =="
code="$(curl -s -o /tmp/aether-demo-unauth.json -w '%{http_code}' "$BASE/api/notes")"
test "$code" = "401"

echo "== create note =="
curl -fsS -X POST "$BASE/api/notes" \
  -H "authorization: Bearer $TOKEN" \
  -H 'content-type: application/json' \
  -d '{"title":"dogfood","body":"hello aether"}' | tee /tmp/aether-demo-note.json
echo

echo "== list notes =="
curl -fsS -H "authorization: Bearer $TOKEN" "$BASE/api/notes" | tee /tmp/aether-demo-notes.json
echo

echo "== openapi =="
curl -fsS "$BASE/openapi.json" | python3 -c 'import sys,json; d=json.load(sys.stdin); assert "/api/notes" in d["paths"]'
echo "smoke ok"
