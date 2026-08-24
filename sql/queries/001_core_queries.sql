-- Basic filtering, CASE, aggregation and HAVING.

-- 1. Active customers under enhanced KYC review.
SELECT customer_number, first_name, last_name, risk_segment
FROM core.customers
WHERE customer_status = 'ACTIVE' AND kyc_status = 'REVIEW'
ORDER BY risk_segment, customer_number;

-- 2. Account balance bands using CASE.
SELECT account_id, current_balance,
       CASE WHEN current_balance < 1000 THEN 'LOW'
            WHEN current_balance < 10000 THEN 'MEDIUM'
            ELSE 'HIGH' END AS balance_band
FROM core.accounts;

Select * from core.customers;

-- 3. Customers with multiple active accounts.
SELECT customer_id, COUNT(*) AS active_accounts, SUM(current_balance) AS total_balance
FROM core.accounts
WHERE account_status = 'ACTIVE'
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY total_balance DESC;

-- 4. Monthly transaction KPIs with conditional aggregation.
SELECT date_trunc('month', initiated_at)::date AS month,
       COUNT(*) AS tx_count,
       SUM(amount) FILTER (WHERE status = 'SETTLED') AS settled_value,
       COUNT(*) FILTER (WHERE status = 'DECLINED') AS declines,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'DECLINED') / NULLIF(COUNT(*),0), 2) AS decline_rate_pct
FROM payments.transactions
GROUP BY 1
ORDER BY 1;