-- Performance work should be evidence-based.
-- Run these after seed data exists.

-- 1. Customer/account/date access path.
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id, amount, status, initiated_at
FROM payments.transactions
WHERE account_id = 100
  AND initiated_at >= CURRENT_TIMESTAMP - INTERVAL '90 days'
ORDER BY initiated_at DESC;

-- Expected supporting index: idx_tx_account_time(account_id, initiated_at DESC)

-- 2. Open alert queue should benefit from partial index.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM risk.fraud_alerts
WHERE alert_status IN ('OPEN','IN_REVIEW')
ORDER BY created_at DESC
LIMIT 100;

-- 3. Reconciliation lookup.
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM payments.processor_settlements
WHERE transaction_reference = 'TX-000000001000';

-- Discussion prompts:
-- - Was the index actually used?
-- - How many estimated vs actual rows?
-- - Was there a sequential scan, index scan, bitmap scan, sort, hash join, or nested loop?
-- - Does the query return a large enough fraction of the table that a sequential scan is rational?
