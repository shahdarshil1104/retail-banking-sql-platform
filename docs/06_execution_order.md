# 6. Execution Order

## Build
Run in this order:

1. `sql/migrations/001_create_schemas.sql`
2. `sql/migrations/002_core.sql`
3. `sql/migrations/003_payments.sql`
4. `sql/migrations/004_lending_risk_audit.sql`
5. `sql/migrations/005_indexes.sql`
6. `sql/migrations/006_analytics_model.sql`
7. `sql/triggers/001_audit_and_status_triggers.sql`
8. `sql/procedures/001_financial_operations.sql`
9. `sql/views/001_operational_views.sql`

## Seed
1. `sql/seed/001_reference_and_core_data.sql`
2. `sql/seed/002_transaction_and_lending_data.sql`
3. `sql/seed/003_processor_and_alert_data.sql`

## Validate
- `sql/tests/001_integrity_tests.sql`
- `sql/tests/002_business_rule_tests.sql`

## Explore
- `sql/queries/001_core_queries.sql`
- `sql/queries/002_joins_subqueries_ctes.sql`
- `sql/queries/003_window_functions.sql`
- `sql/analytics/001_customer_360.sql`
- `sql/analytics/002_risk_and_reconciliation.sql`
- `sql/case_studies/001_fanout_join.sql`
- `sql/case_studies/002_transactions_concurrency.sql`
- `sql/performance/001_explain_and_indexes.sql`

## Large data
The default seed creates thousands of records for quick local use. To create a larger transaction table, edit `transaction_target` in `sql/seed/002_transaction_and_lending_data.sql` or copy the `generate_series` pattern.