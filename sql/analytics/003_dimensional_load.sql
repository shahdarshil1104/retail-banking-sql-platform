-- Demonstrates loading the analytical star schema from normalized OLTP tables.

INSERT INTO analytics.dim_date(date_key, full_date, year_num, quarter_num, month_num, month_name, day_of_month, day_of_week, is_weekend)
SELECT to_char(d,'YYYYMMDD')::int, d,
       EXTRACT(YEAR FROM d)::smallint,
       EXTRACT(QUARTER FROM d)::smallint,
       EXTRACT(MONTH FROM d)::smallint,
       to_char(d,'Mon'),
       EXTRACT(DAY FROM d)::smallint,
       EXTRACT(ISODOW FROM d)::smallint,
       EXTRACT(ISODOW FROM d) IN (6,7)
FROM generate_series(CURRENT_DATE - 730, CURRENT_DATE + 30, interval '1 day') g(d)
ON CONFLICT (date_key) DO NOTHING;


INSERT INTO analytics.dim_customer(customer_id, customer_number, risk_segment, kyc_status, effective_from, effective_to, is_current)
SELECT customer_id, customer_number, risk_segment, kyc_status, created_at::date, NULL, TRUE
FROM core.customers
ON CONFLICT (customer_id, effective_from) DO NOTHING;

INSERT INTO analytics.dim_merchant(merchant_id, merchant_name, merchant_category_code, country_code)
SELECT merchant_id, merchant_name, merchant_category_code, country_code
FROM payments.merchants
ON CONFLICT (merchant_id) DO NOTHING;

INSERT INTO analytics.fact_transactions
(transaction_id, date_key, customer_key, merchant_key, account_id, transaction_type, status, direction, amount, channel)
SELECT t.transaction_id,
       to_char(t.initiated_at::date,'YYYYMMDD')::int,
       dc.customer_key,
       dm.merchant_key,
       t.account_id,
       t.transaction_type, t.status, t.direction, t.amount, t.channel
FROM payments.transactions t
JOIN core.accounts a ON a.account_id=t.account_id
JOIN analytics.dim_customer dc ON dc.customer_id=a.customer_id AND dc.is_current
LEFT JOIN analytics.dim_merchant dm ON dm.merchant_id=t.merchant_id
ON CONFLICT (transaction_id) DO NOTHING;
