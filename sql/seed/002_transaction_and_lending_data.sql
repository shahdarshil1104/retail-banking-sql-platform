-- Change this number to scale the primary fact table.
-- Default: 100,000 transactions, enough for query-plan experiments on a laptop.

WITH params AS (SELECT 100000::int AS transaction_target),
acct AS (SELECT array_agg(account_id ORDER BY account_id) ids, count(*) cnt FROM core.accounts),
card AS (SELECT array_agg(card_id ORDER BY card_id) ids, count(*) cnt FROM payments.cards),
merch AS (SELECT array_agg(merchant_id ORDER BY merchant_id) ids, count(*) cnt FROM payments.merchants)
INSERT INTO payments.transactions
(transaction_reference, account_id, card_id, merchant_id, transaction_type, direction, amount,
 currency_code, status, initiated_at, settled_at, channel, city, country_code)
SELECT
    'TX-' || lpad(gs::text, 12, '0'),
    a.ids[1 + ((gs * 17) % a.cnt)],
    c.ids[1 + ((gs * 17) % c.cnt)],
    m.ids[1 + ((gs * 7) % m.cnt)],
    'CARD_PURCHASE',
    'DEBIT',
    round((5 + ((gs * 37) % 45000) / 100.0)::numeric, 2),
    'CAD',
    CASE WHEN gs % 23 = 0 THEN 'DECLINED' WHEN gs % 7 = 0 THEN 'APPROVED' ELSE 'SETTLED' END,
    CURRENT_TIMESTAMP - make_interval(mins => (gs % 525600)),
    CASE WHEN gs % 23 = 0 THEN NULL ELSE CURRENT_TIMESTAMP - make_interval(mins => (gs % 525600)) + interval '2 minutes' END,
    CASE WHEN gs % 4 = 0 THEN 'ECOM' ELSE 'POS' END,
    (ARRAY['Toronto','Brantford','Waterloo','Hamilton','Ottawa','Vancouver'])[1 + (gs % 6)],
    'CA'
FROM generate_series(1, (SELECT transaction_target FROM params)) gs
CROSS JOIN acct a CROSS JOIN card c CROSS JOIN merch m;

-- Loans for roughly one quarter of customers.
INSERT INTO lending.loans
(loan_number, customer_id, loan_type, original_principal, outstanding_principal, annual_interest_rate, start_date, maturity_date, loan_status)
SELECT
    'LOAN-' || lpad(customer_id::text, 8, '0'),
    customer_id,
    CASE WHEN customer_id % 2 = 0 THEN 'AUTO' ELSE 'PERSONAL' END,
    (10000 + (customer_id % 40000))::numeric(18,2),
    (5000 + (customer_id % 20000))::numeric(18,2),
    (0.045 + ((customer_id % 600)::numeric / 10000))::numeric(7,4),
    CURRENT_DATE - 365,
    CURRENT_DATE + 365 * 3,
    CASE WHEN customer_id % 37 = 0 THEN 'DELINQUENT' ELSE 'ACTIVE' END
FROM core.customers
WHERE customer_id % 4 = 0;

INSERT INTO lending.loan_payments
    (loan_id, due_date, scheduled_amount, paid_amount, paid_at, payment_status)
SELECT
    l.loan_id,
    (CURRENT_DATE - 180 + (n * 30)),
    450.00,

    CASE
        WHEN (l.loan_id + n) % 11 = 0
        THEN 0
        ELSE 450.00
    END,

    CASE
        WHEN (l.loan_id + n) % 11 = 0
        THEN NULL
        ELSE (CURRENT_DATE - 180 + (n * 30))::timestamp + interval '2 days'
    END,

    CASE
        WHEN (l.loan_id + n) % 11 = 0
             AND (CURRENT_DATE - 180 + (n * 30)) < CURRENT_DATE
            THEN 'OVERDUE'

        WHEN (l.loan_id + n) % 11 = 0
             AND (CURRENT_DATE - 180 + (n * 30)) >= CURRENT_DATE
            THEN 'SCHEDULED'

        ELSE 'PAID'
    END

FROM lending.loans l
CROSS JOIN generate_series(0, 6) n;
