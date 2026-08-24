DB_URL ?= postgresql://banking:banking@localhost:5432/retail_banking_sql

MIGRATIONS = \
 sql/migrations/001_create_schemas.sql \
 sql/migrations/002_core.sql \
 sql/migrations/003_payments.sql \
 sql/migrations/004_lending_risk_audit.sql \
 sql/migrations/005_indexes.sql \
 sql/migrations/006_analytics_model.sql \
 sql/triggers/001_audit_and_status_triggers.sql \
 sql/procedures/001_financial_operations.sql \
 sql/views/001_operational_views.sql

SEEDS = \
 sql/seed/001_reference_and_core_data.sql \
 sql/seed/002_transaction_and_lending_data.sql \
 sql/seed/003_processor_and_alert_data.sql

build:
	@for f in $(MIGRATIONS); do echo "==> $$f"; psql "$(DB_URL)" -v ON_ERROR_STOP=1 -f $$f || exit 1; done

seed:
	@for f in $(SEEDS); do echo "==> $$f"; psql "$(DB_URL)" -v ON_ERROR_STOP=1 -f $$f || exit 1; done

test:
	psql "$(DB_URL)" -v ON_ERROR_STOP=1 -f sql/tests/001_integrity_tests.sql
	psql "$(DB_URL)" -v ON_ERROR_STOP=1 -f sql/tests/002_business_rule_tests.sql

reset:
	docker compose down -v
	docker compose up -d
