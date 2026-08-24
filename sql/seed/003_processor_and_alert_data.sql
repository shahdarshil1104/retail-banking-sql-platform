-- Processor records intentionally include matches, mismatches, and missing/external-only cases.
INSERT INTO payments.processor_settlements
(processor_reference, transaction_reference, settlement_date, amount, currency_code, processor_status)
SELECT
    'PROC-' || t.transaction_id,
    t.transaction_reference,
    COALESCE(t.settled_at, t.initiated_at)::date,
    CASE WHEN t.transaction_id % 997 = 0 THEN t.amount + 1.00 ELSE t.amount END,
    t.currency_code,
    CASE WHEN t.status = 'DECLINED' THEN 'REJECTED' ELSE 'SETTLED' END
FROM payments.transactions t
WHERE t.transaction_type = 'CARD_PURCHASE'
  AND t.transaction_id % 101 <> 0;

-- External-only rows for reconciliation demonstration.
INSERT INTO payments.processor_settlements
(processor_reference, transaction_reference, settlement_date, amount, currency_code, processor_status)
SELECT 'PROC-EXTERNAL-' || gs, 'EXT-TX-' || gs, CURRENT_DATE, 25.00 + gs, 'CAD', 'SETTLED'
FROM generate_series(1, 20) gs;

-- Example disputes/refunds.
INSERT INTO payments.disputes(transaction_id, customer_id, dispute_reason, disputed_amount, opened_at)
SELECT t.transaction_id, a.customer_id, 'UNRECOGNIZED', t.amount, t.initiated_at + interval '5 days'
FROM payments.transactions t
JOIN core.accounts a ON a.account_id = t.account_id
WHERE t.status = 'SETTLED' AND t.transaction_id % 2500 = 0;

INSERT INTO payments.refunds(original_transaction_id, refund_amount, reason, refund_status, requested_at)
SELECT t.transaction_id, LEAST(t.amount, 25.00), 'Customer service adjustment', 'SETTLED', t.initiated_at + interval '3 days'
FROM payments.transactions t
WHERE t.status = 'SETTLED' AND t.transaction_id % 3000 = 0;

-- Rule-based review alerts. Thresholds are project examples, not regulatory determinations.
INSERT INTO risk.fraud_alerts(customer_id, transaction_id, rule_code, severity, evidence)
SELECT a.customer_id, t.transaction_id, 'REPEATED_DECLINES', 'MEDIUM',
       jsonb_build_object('transaction_amount', t.amount, 'status', t.status)
FROM payments.transactions t
JOIN core.accounts a ON a.account_id = t.account_id
WHERE t.status = 'DECLINED' AND t.transaction_id % 1000 = 0;

INSERT INTO risk.aml_alerts(customer_id, transaction_id, rule_code, severity, evidence)
SELECT a.customer_id, t.transaction_id, 'HIGH_VALUE_REVIEW', 'MEDIUM',
       jsonb_build_object('amount', t.amount, 'rule_note', 'Example review threshold only')
FROM payments.transactions t
JOIN core.accounts a ON a.account_id = t.account_id
WHERE t.amount >= 400.00 AND t.transaction_id % 5000 = 0;

REFRESH MATERIALIZED VIEW analytics.mv_daily_transaction_summary;
