BEGIN;

CREATE TABLE core.customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_number VARCHAR(24) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(30),
    kyc_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (kyc_status IN ('PENDING','VERIFIED','REVIEW','REJECTED')),
    customer_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CHECK (customer_status IN ('ACTIVE','SUSPENDED','CLOSED')),
    risk_segment VARCHAR(20) NOT NULL DEFAULT 'STANDARD'
        CHECK (risk_segment IN ('LOW','STANDARD','ELEVATED','HIGH')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (date_of_birth <= CURRENT_DATE)
);

CREATE TABLE core.customer_addresses (
    customer_address_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES core.customers(customer_id),
    address_type VARCHAR(20) NOT NULL DEFAULT 'HOME'
        CHECK (address_type IN ('HOME','MAILING')),
    address_line1 VARCHAR(200) NOT NULL,
    address_line2 VARCHAR(200),
    city VARCHAR(100) NOT NULL,
    province_state VARCHAR(100),
    postal_code VARCHAR(20),
    country_code CHAR(2) NOT NULL DEFAULT 'CA',
    valid_from DATE NOT NULL,
    valid_to DATE,
    is_current BOOLEAN NOT NULL DEFAULT TRUE,
    CHECK (valid_to IS NULL OR valid_to >= valid_from),
    CHECK ((is_current AND valid_to IS NULL) OR (NOT is_current))
);

CREATE TABLE core.accounts (
    account_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_number VARCHAR(30) NOT NULL UNIQUE,
    customer_id BIGINT NOT NULL REFERENCES core.customers(customer_id),
    account_type VARCHAR(20) NOT NULL CHECK (account_type IN ('CHEQUING','SAVINGS')),
    currency_code CHAR(3) NOT NULL DEFAULT 'CAD',
    current_balance NUMERIC(18,2) NOT NULL DEFAULT 0.00 CHECK (current_balance >= 0),
    account_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CHECK (account_status IN ('ACTIVE','FROZEN','CLOSED')),
    opened_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (closed_at IS NULL OR closed_at >= opened_at),
    CHECK ((account_status = 'CLOSED' AND closed_at IS NOT NULL) OR account_status <> 'CLOSED')
);

COMMIT;
