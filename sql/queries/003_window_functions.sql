-- Latest transaction per account: ROW_NUMBER.
WITH ranked AS (
    SELECT t.*,
           ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY initiated_at DESC, transaction_id DESC) AS rn
    FROM payments.transactions t
)
SELECT * FROM ranked WHERE rn=1;

-- Rank merchants by settled transaction value per month.
WITH merchant_month AS (
    SELECT date_trunc('month', t.initiated_at)::date AS month,
           t.merchant_id,
           SUM(t.amount) AS settled_value
    FROM payments.transactions t
    WHERE t.status='SETTLED' AND t.merchant_id IS NOT NULL
    GROUP BY 1,2
)
SELECT *, DENSE_RANK() OVER (PARTITION BY month ORDER BY settled_value DESC) AS merchant_rank
FROM merchant_month;

-- LAG: minutes between consecutive card transactions.
SELECT card_id, transaction_id, initiated_at,
       LAG(initiated_at) OVER (PARTITION BY card_id ORDER BY initiated_at) AS previous_tx_at,
       EXTRACT(EPOCH FROM (initiated_at - LAG(initiated_at) OVER (PARTITION BY card_id ORDER BY initiated_at))) / 60.0 AS minutes_since_previous
FROM payments.transactions
WHERE card_id IS NOT NULL;

-- Running ledger. This derives net movement; it is not substituted for the operational current_balance.
SELECT account_id, transaction_id, initiated_at, direction, amount,
       SUM(CASE WHEN direction='CREDIT' THEN amount ELSE -amount END)
       OVER (PARTITION BY account_id ORDER BY initiated_at, transaction_id ROWS UNBOUNDED PRECEDING) AS cumulative_net_movement
FROM payments.transactions
WHERE status IN ('APPROVED','SETTLED','REVERSED')
ORDER BY account_id, initiated_at, transaction_id;

-- Rolling 7-transaction average and 30-day customer spend.
WITH customer_tx AS (
    SELECT a.customer_id, t.*
    FROM payments.transactions t
    JOIN core.accounts a ON a.account_id=t.account_id
    WHERE t.status='SETTLED' AND t.direction='DEBIT'
)
SELECT customer_id, transaction_id, initiated_at, amount,
       AVG(amount) OVER (PARTITION BY customer_id ORDER BY initiated_at ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS rolling_7tx_avg,
       SUM(amount) OVER (PARTITION BY customer_id ORDER BY initiated_at RANGE BETWEEN INTERVAL '30 days' PRECEDING AND CURRENT ROW) AS rolling_30d_spend
FROM customer_tx;

-- NTILE: segment customers into spend deciles.
WITH spend AS (
    SELECT a.customer_id, SUM(t.amount) AS total_spend
    FROM core.accounts a
    JOIN payments.transactions t ON t.account_id=a.account_id
    WHERE t.status='SETTLED' AND t.direction='DEBIT'
    GROUP BY a.customer_id
)
SELECT *, NTILE(10) OVER (ORDER BY total_spend DESC) AS spend_decile
FROM spend;
