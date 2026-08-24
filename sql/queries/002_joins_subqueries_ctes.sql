-- INNER JOIN: detailed settled card transactions.
SELECT t.transaction_reference, c.customer_number, a.account_number, m.merchant_name, t.amount, t.initiated_at
FROM payments.transactions t
JOIN core.accounts a ON a.account_id = t.account_id
JOIN core.customers c ON c.customer_id = a.customer_id
JOIN payments.merchants m ON m.merchant_id = t.merchant_id
WHERE t.status = 'SETTLED'
ORDER BY t.initiated_at DESC
LIMIT 100;

-- LEFT JOIN anti-pattern converted to useful business question: customers with no transactions.
SELECT c.customer_id, c.customer_number
FROM core.customers c
LEFT JOIN core.accounts a ON a.customer_id = c.customer_id
LEFT JOIN payments.transactions t ON t.account_id = a.account_id
GROUP BY c.customer_id, c.customer_number
HAVING COUNT(t.transaction_id) = 0;

-- NOT EXISTS: customers without a current address.
SELECT c.customer_id, c.customer_number
FROM core.customers c
WHERE NOT EXISTS (
    SELECT 1 FROM core.customer_addresses ca
    WHERE ca.customer_id = c.customer_id AND ca.is_current
);

-- Correlated subquery: transactions above the account's own average amount.
SELECT t.transaction_id, t.account_id, t.amount
FROM payments.transactions t
WHERE t.amount > (
    SELECT AVG(t2.amount)
    FROM payments.transactions t2
    WHERE t2.account_id = t.account_id AND t2.status = 'SETTLED'
)
AND t.status = 'SETTLED';

-- CTE pipeline: current month versus previous 3-month average by customer.
WITH monthly AS (
    SELECT a.customer_id,
           date_trunc('month', t.initiated_at)::date AS month,
           SUM(t.amount) FILTER (WHERE t.status='SETTLED') AS spend
    FROM payments.transactions t
    JOIN core.accounts a ON a.account_id=t.account_id
    WHERE t.direction='DEBIT'
    GROUP BY a.customer_id, 2
), scored AS (
    SELECT *,
           AVG(spend) OVER (PARTITION BY customer_id ORDER BY month ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS prior_3m_avg
    FROM monthly
)
SELECT customer_id, month, spend, prior_3m_avg,
       ROUND(spend / NULLIF(prior_3m_avg,0), 2) AS vs_baseline_ratio
FROM scored
WHERE prior_3m_avg IS NOT NULL
ORDER BY vs_baseline_ratio DESC NULLS LAST;

-- CROSS JOIN: complete status/day grid including zero combinations for last 7 days.
WITH days AS (
    SELECT generate_series(CURRENT_DATE - 6, CURRENT_DATE, interval '1 day')::date AS d
), statuses(status) AS (
    VALUES ('PENDING'),('APPROVED'),('DECLINED'),('SETTLED'),('REVERSED'),('CANCELLED')
), actual AS (
    SELECT initiated_at::date d, status, count(*) cnt
    FROM payments.transactions
    WHERE initiated_at::date >= CURRENT_DATE - 6
    GROUP BY 1,2
)
SELECT days.d, statuses.status, COALESCE(actual.cnt,0) AS transaction_count
FROM days CROSS JOIN statuses
LEFT JOIN actual ON actual.d=days.d AND actual.status=statuses.status
ORDER BY days.d, statuses.status;
