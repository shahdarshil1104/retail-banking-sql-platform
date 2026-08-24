-- Deterministic-enough synthetic data for learning; no real customer information.

INSERT INTO core.customers
(customer_number, first_name, last_name, date_of_birth, email, phone, kyc_status, customer_status, risk_segment, created_at)
SELECT
    'CUST-' || lpad(gs::text, 7, '0'),
    (ARRAY['Avery','Jordan','Taylor','Morgan','Riley','Casey','Jamie','Cameron'])[1 + (gs % 8)],
    (ARRAY['Shah','Patel','Smith','Brown','Chen','Martin','Singh','Wilson'])[1 + ((gs * 3) % 8)],
    DATE '1960-01-01' + ((gs * 37) % 16000),
    'customer' || gs || '@example.test',
    '+1-555-' || lpad((1000000 + gs)::text, 7, '0'),
    CASE WHEN gs % 29 = 0 THEN 'REVIEW' ELSE 'VERIFIED' END,
    CASE WHEN gs % 101 = 0 THEN 'SUSPENDED' ELSE 'ACTIVE' END,
    CASE WHEN gs % 31 = 0 THEN 'HIGH' WHEN gs % 13 = 0 THEN 'ELEVATED' WHEN gs % 5 = 0 THEN 'LOW' ELSE 'STANDARD' END,
    CURRENT_TIMESTAMP - make_interval(days => (gs % 1200))
FROM generate_series(1, 5000) gs;

INSERT INTO core.customer_addresses
(customer_id, address_type, address_line1, city, province_state, postal_code, country_code, valid_from, is_current)
SELECT
    customer_id, 'HOME', (100 + customer_id)::text || ' Example Street',
    (ARRAY['Toronto','Brantford','Waterloo','Hamilton','Ottawa','London'])[1 + (customer_id % 6)],
    'ON', 'A1A 1A1', 'CA', CURRENT_DATE - ((customer_id % 1000)::int), TRUE
FROM core.customers;

-- 1 or 2 accounts per customer.
INSERT INTO core.accounts
(account_number, customer_id, account_type, currency_code, current_balance, account_status, opened_at)
SELECT
    'ACCT-' || lpad(((c.customer_id * 10) + x.n)::text, 10, '0'),
    c.customer_id,
    CASE WHEN x.n = 1 THEN 'CHEQUING' ELSE 'SAVINGS' END,
    'CAD',
    round((500 + ((c.customer_id * x.n * 97) % 20000))::numeric, 2),
    'ACTIVE',
    CURRENT_TIMESTAMP - make_interval(days => ((c.customer_id * 3 + x.n) % 1000)::int)
FROM core.customers c
CROSS JOIN LATERAL (SELECT n FROM generate_series(1, CASE WHEN c.customer_id % 3 = 0 THEN 2 ELSE 1 END) n) x;

INSERT INTO payments.merchants(merchant_external_id, merchant_name, merchant_category_code, city, country_code)
SELECT
    'M-' || lpad(gs::text, 6, '0'),
    'Merchant ' || gs,
    (ARRAY['5411','5812','5541','5732','5912','5311'])[1 + (gs % 6)],
    (ARRAY['Toronto','Vancouver','Calgary','Montreal','Ottawa','New York'])[1 + (gs % 6)],
    CASE WHEN gs % 6 = 5 THEN 'US' ELSE 'CA' END
FROM generate_series(1, 500) gs;

INSERT INTO payments.cards(card_reference, account_id, card_type, masked_pan, issued_at, expires_at, card_status)
SELECT
    'CARD-' || lpad(account_id::text, 10, '0'),
    account_id,
    'DEBIT',
    '**** **** **** ' || lpad((account_id % 10000)::text, 4, '0'),
    CURRENT_DATE - ((account_id % 1000)::int),
    CURRENT_DATE + 1000 + ((account_id % 1000)::int),
    'ACTIVE'
FROM core.accounts;
