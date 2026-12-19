#!/usr/bin/env bash
# Spins up a throw-away PostGIS container, applies stub + migrations + seed and runs the rule checks.
# Usage: bash supabase/tests/run.sh      (needs Docker)
set -euo pipefail
cd "$(dirname "$0")/../.."
NAME=waseelah-db-test
docker rm -f $NAME >/dev/null 2>&1 || true
docker run -d --name $NAME -e POSTGRES_PASSWORD=pw postgis/postgis:16-3.4-alpine >/dev/null
until docker exec $NAME pg_isready -U postgres >/dev/null 2>&1; do sleep 1; done; sleep 3
psql() { docker exec -i $NAME psql -U postgres -v ON_ERROR_STOP=1 -q "$@"; }
for f in supabase/tests/00_supabase_stub.sql supabase/migrations/*.sql supabase/seed.sql supabase/tests/10_rules.sql; do
  echo "== $f"; psql < "$f"
done
docker rm -f $NAME >/dev/null
