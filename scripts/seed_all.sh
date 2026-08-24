#!/usr/bin/env bash
set -euo pipefail
DB_URL="${DB_URL:-postgresql://banking:banking@localhost:5432/retail_banking_sql}"
for f in sql/seed/*.sql; do
  echo "==> $f"
  psql "$DB_URL" -v ON_ERROR_STOP=1 -f "$f"
done
