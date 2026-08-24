BEGIN;

CREATE TABLE analytics.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    year_num SMALLINT NOT NULL,
    quarter_num SMALLINT NOT NULL,
    month_num SMALLINT NOT NULL,
    month_name VARCHAR(12) NOT NULL,
    day_of_month SMALLINT NOT NULL,
    day_of_week SMALLINT NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

CREATE TABLE analytics.dim_customer (
    customer_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    customer_number VARCHAR(24) NOT NULL,
    risk_segment VARCHAR(20) NOT NULL,
    kyc_status VARCHAR(20) NOT NULL,
    effective_from DATE NOT NULL,
    effective_to DATE,
    is_current BOOLEAN NOT NULL,
    UNIQUE (customer_id, effective_from)
);

CREATE TABLE analytics.dim_merchant (
    merchant_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    merchant_id BIGINT NOT NULL UNIQUE,
    merchant_name VARCHAR(200) NOT NULL,
    merchant_category_code VARCHAR(4) NOT NULL,
    country_code CHAR(2) NOT NULL
);

CREATE TABLE analytics.fact_transactions (
    transaction_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    transaction_id BIGINT NOT NULL UNIQUE,
    date_key INTEGER NOT NULL REFERENCES analytics.dim_date(date_key),
    customer_key BIGINT NOT NULL REFERENCES analytics.dim_customer(customer_key),
    merchant_key BIGINT REFERENCES analytics.dim_merchant(merchant_key),
    account_id BIGINT NOT NULL,
    transaction_type VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL,
    direction VARCHAR(10) NOT NULL,
    amount NUMERIC(18,2) NOT NULL,
    channel VARCHAR(20) NOT NULL
);

COMMIT;
