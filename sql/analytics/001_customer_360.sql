-- All branches are pre-aggregated to customer grain BEFORE they are joined.
WITH account_metrics AS (
    SELECT customer_id,
           COUNT(*) FILTER (WHERE account_status='ACTIVE') AS active_accounts,
           SUM(current_balance) FILTER (WHERE account_status='ACTIVE') AS deposit_balance
    FROM core.accounts
    GROUP BY customer_id
), tx_metrics AS (
    SELECT a.customer_id,
           COUNT(*) FILTER (WHERE t.initiated_at >= CURRENT_DATE - INTERVAL '30 days') AS tx_30d,
           SUM(t.amount) FILTER (WHERE t.status='SETTLED' AND t.direction='DEBIT' AND t.initiated_at >= CURRENT_DATE - INTERVAL '30 days') AS spend_30d,
           AVG(t.amount) FILTER (WHERE t.status='SETTLED') AS avg_settled_tx,
           MAX(t.initiated_at) AS last_tx_at
    FROM core.accounts a
    JOIN payments.transactions t ON t.account_id=a.account_id
    GROUP BY a.customer_id
), loan_metrics AS (
    SELECT customer_id,
           COUNT(*) FILTER (WHERE loan_status IN ('ACTIVE','DELINQUENT')) AS active_loans,
           SUM(outstanding_principal) FILTER (WHERE loan_status IN ('ACTIVE','DELINQUENT')) AS loan_outstanding
    FROM lending.loans
    GROUP BY customer_id
), dispute_metrics AS (
    SELECT d.customer_id,
           COUNT(*) AS dispute_count,
           SUM(d.disputed_amount) AS disputed_value
    FROM payments.disputes d
    GROUP BY d.customer_id
), alert_metrics AS (
    SELECT customer_id,
           COUNT(*) FILTER (WHERE alert_domain='FRAUD') AS open_fraud_alerts,
           COUNT(*) FILTER (WHERE alert_domain='AML') AS open_aml_alerts
    FROM analytics.vw_open_risk_alerts
    GROUP BY customer_id
)
SELECT
    c.customer_id, c.customer_number, c.first_name, c.last_name,
    c.kyc_status, c.risk_segment,
    COALESCE(am.active_accounts,0) AS active_accounts,
    COALESCE(am.deposit_balance,0)::NUMERIC(18,2) AS deposit_balance,
    COALESCE(tm.tx_30d,0) AS tx_30d,
    COALESCE(tm.spend_30d,0)::NUMERIC(18,2) AS spend_30d,
    COALESCE(tm.avg_settled_tx,0)::NUMERIC(18,2) AS avg_settled_tx,
    tm.last_tx_at,
    COALESCE(lm.active_loans,0) AS active_loans,
    COALESCE(lm.loan_outstanding,0)::NUMERIC(18,2) AS loan_outstanding,
    COALESCE(dm.dispute_count,0) AS dispute_count,
    COALESCE(dm.disputed_value,0)::NUMERIC(18,2) AS disputed_value,
    COALESCE(rm.open_fraud_alerts,0) AS open_fraud_alerts,
    COALESCE(rm.open_aml_alerts,0) AS open_aml_alerts
FROM core.customers c
LEFT JOIN account_metrics am ON am.customer_id=c.customer_id
LEFT JOIN tx_metrics tm ON tm.customer_id=c.customer_id
LEFT JOIN loan_metrics lm ON lm.customer_id=c.customer_id
LEFT JOIN dispute_metrics dm ON dm.customer_id=c.customer_id
LEFT JOIN alert_metrics rm ON rm.customer_id=c.customer_id
ORDER BY c.customer_id;
