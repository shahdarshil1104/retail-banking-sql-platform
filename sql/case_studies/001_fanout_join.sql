-- FAN-OUT CASE STUDY
-- Desired grain: one row per customer.
-- Problem: transactions and loan_payments are separate one-to-many branches.

-- WRONG: each transaction can be repeated once per loan payment.
SELECT
    c.customer_id,
    SUM(t.amount) AS wrong_transaction_value,
    SUM(lp.paid_amount) AS wrong_loan_payments
FROM core.customers c
LEFT JOIN core.accounts a ON a.customer_id=c.customer_id
LEFT JOIN payments.transactions t ON t.account_id=a.account_id AND t.status='SETTLED'
LEFT JOIN lending.loans l ON l.customer_id=c.customer_id
LEFT JOIN lending.loan_payments lp ON lp.loan_id=l.loan_id
GROUP BY c.customer_id
ORDER BY c.customer_id;

-- Diagnostic: inspect branch counts before combining them.
WITH tx AS (
  SELECT a.customer_id, COUNT(*) tx_count
  FROM core.accounts a JOIN payments.transactions t ON t.account_id=a.account_id
  WHERE t.status='SETTLED' GROUP BY a.customer_id
), lp AS (
  SELECT l.customer_id, COUNT(*) payment_count
  FROM lending.loans l JOIN lending.loan_payments p ON p.loan_id=l.loan_id
  GROUP BY l.customer_id
)
SELECT c.customer_id, tx.tx_count, lp.payment_count,
       COALESCE(tx.tx_count,0) * COALESCE(lp.payment_count,0) AS possible_combined_rows
FROM core.customers c
LEFT JOIN tx ON tx.customer_id=c.customer_id
LEFT JOIN lp ON lp.customer_id=c.customer_id
WHERE COALESCE(tx.tx_count,0)>0 AND COALESCE(lp.payment_count,0)>0
ORDER BY possible_combined_rows DESC;

-- CORRECT: pre-aggregate each branch to customer grain, then join.
WITH tx AS (
  SELECT a.customer_id, SUM(t.amount) AS transaction_value
  FROM core.accounts a JOIN payments.transactions t ON t.account_id=a.account_id
  WHERE t.status='SETTLED'
  GROUP BY a.customer_id
), lp AS (
  SELECT l.customer_id, SUM(p.paid_amount) AS loan_payments
  FROM lending.loans l JOIN lending.loan_payments p ON p.loan_id=l.loan_id
  GROUP BY l.customer_id
)
SELECT c.customer_id,
       COALESCE(tx.transaction_value,0) AS transaction_value,
       COALESCE(lp.loan_payments,0) AS loan_payments
FROM core.customers c
LEFT JOIN tx ON tx.customer_id=c.customer_id
LEFT JOIN lp ON lp.customer_id=c.customer_id
ORDER BY c.customer_id;
