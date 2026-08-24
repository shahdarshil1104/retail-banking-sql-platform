CREATE OR REPLACE VIEW analytics.vw_customer_relationship_balance AS
SELECT
    c.customer_id,
    c.customer_number,
    c.first_name,
    c.last_name,
    COUNT(a.account_id) FILTER (WHERE a.account_status = 'ACTIVE') AS active_account_count,
    COALESCE(SUM(a.current_balance) FILTER (WHERE a.account_status = 'ACTIVE'), 0)::NUMERIC(18,2) AS deposit_balance
FROM core.customers c
LEFT JOIN core.accounts a ON a.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_number, c.first_name, c.last_name;

CREATE OR REPLACE VIEW analytics.vw_open_risk_alerts AS
SELECT 'FRAUD' AS alert_domain, fraud_alert_id AS alert_id, customer_id, transaction_id, rule_code, severity, evidence, alert_status, created_at
FROM risk.fraud_alerts
WHERE alert_status IN ('OPEN','IN_REVIEW')
UNION ALL
SELECT 'AML', aml_alert_id, customer_id, transaction_id, rule_code, severity, evidence, alert_status, created_at
FROM risk.aml_alerts
WHERE alert_status IN ('OPEN','IN_REVIEW');

CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_daily_transaction_summary AS
SELECT
    initiated_at::date AS transaction_date,
    status,
    channel,
    COUNT(*) AS transaction_count,
    SUM(amount)::NUMERIC(20,2) AS transaction_value,
    AVG(amount)::NUMERIC(18,2) AS average_amount
FROM payments.transactions
GROUP BY initiated_at::date, status, channel;

CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_daily_tx_summary
ON analytics.mv_daily_transaction_summary(transaction_date, status, channel);
