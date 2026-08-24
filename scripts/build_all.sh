#!/usr/bin/env bash
set -euo pipefail
DB_URL="${DB_URL:-postgresql://banking:banking@localhost:5432/retail_banking_sql}"
for f in \
  sql/migrations/001_create_schemas.sql \
  sql/migrations/002_core.sql \
  sql/migrations/003_payments.sql \
  sql/migrations/004_lending_risk_audit.sql \
  sql/migrations/005_indexes.sql \
  sql/migrations/006_analytics_model.sql \
  sql/triggers/001_audit_and_status_triggers.sql \
  sql/procedures/001_financial_operations.sql \
  sql/views/001_operational_views.sql; do
  echo "==> $f"
  psql "$DB_URL" -v ON_ERROR_STOP=1 -f "$f"
done
