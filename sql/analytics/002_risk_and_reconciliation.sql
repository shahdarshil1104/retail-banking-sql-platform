-- A. Repeated declines within 30 minutes (review flag, not a fraud conclusion).
WITH d AS (
    SELECT a.customer_id, t.transaction_id, t.initiated_at,
           COUNT(*) OVER (
             PARTITION BY a.customer_id
             ORDER BY t.initiated_at
             RANGE BETWEEN INTERVAL '30 minutes' PRECEDING AND CURRENT ROW
           ) AS declines_30m
    FROM payments.transactions t
    JOIN core.accounts a ON a.account_id=t.account_id
    WHERE t.status='DECLINED'
)
SELECT * FROM d WHERE declines_30m >= 3 ORDER BY declines_30m DESC;

-- B. Reconciliation using FULL OUTER JOIN.
WITH bank AS (
    SELECT transaction_reference, settled_at::date AS settlement_date, amount, currency_code, status
    FROM payments.transactions
    WHERE transaction_type='CARD_PURCHASE' AND status IN ('SETTLED','DECLINED','REVERSED')
), rec AS (
SELECT
    COALESCE(b.transaction_reference, p.transaction_reference) AS transaction_reference,
    b.amount AS bank_amount,
    p.amount AS processor_amount,
    b.currency_code AS bank_currency,
    p.currency_code AS processor_currency,
    b.status AS bank_status,
    p.processor_status,
    CASE
      WHEN b.transaction_reference IS NULL THEN 'MISSING_INTERNAL'
      WHEN p.transaction_reference IS NULL THEN 'MISSING_PROCESSOR'
      WHEN b.amount <> p.amount THEN 'AMOUNT_MISMATCH'
      WHEN b.currency_code <> p.currency_code THEN 'CURRENCY_MISMATCH'
      WHEN (b.status='SETTLED' AND p.processor_status<>'SETTLED') THEN 'STATUS_MISMATCH'
      ELSE 'MATCHED'
    END AS reconciliation_status
FROM bank b
FULL OUTER JOIN payments.processor_settlements p
  ON p.transaction_reference=b.transaction_reference
)
SELECT * FROM rec WHERE reconciliation_status <> 'MATCHED'
ORDER BY reconciliation_status, transaction_reference;

-- C. Lending: overdue scheduled payments and days past due.
SELECT l.loan_number, l.customer_id, lp.loan_payment_id, lp.due_date,
       CURRENT_DATE - lp.due_date AS days_past_due,
       lp.scheduled_amount, lp.paid_amount
FROM lending.loan_payments lp
JOIN lending.loans l ON l.loan_id=lp.loan_id
WHERE lp.payment_status='OVERDUE'
ORDER BY days_past_due DESC;
