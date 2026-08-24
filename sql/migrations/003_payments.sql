BEGIN;

CREATE TABLE payments.merchants (
    merchant_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    merchant_external_id VARCHAR(40) NOT NULL UNIQUE,
    merchant_name VARCHAR(200) NOT NULL,
    merchant_category_code VARCHAR(4) NOT NULL,
    city VARCHAR(100),
    country_code CHAR(2) NOT NULL DEFAULT 'CA',
    merchant_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CHECK (merchant_status IN ('ACTIVE','SUSPENDED','CLOSED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE payments.cards (
    card_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    card_reference VARCHAR(40) NOT NULL UNIQUE,
    account_id BIGINT NOT NULL REFERENCES core.accounts(account_id),
    card_type VARCHAR(20) NOT NULL CHECK (card_type IN ('DEBIT','CREDIT')),
    masked_pan VARCHAR(25) NOT NULL,
    issued_at DATE NOT NULL,
    expires_at DATE NOT NULL,
    card_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CHECK (card_status IN ('ACTIVE','BLOCKED','EXPIRED','CLOSED')),
    CHECK (expires_at > issued_at)
);

CREATE TABLE payments.transactions (
    transaction_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    transaction_reference VARCHAR(50) NOT NULL UNIQUE,
    account_id BIGINT NOT NULL REFERENCES core.accounts(account_id),
    card_id BIGINT REFERENCES payments.cards(card_id),
    merchant_id BIGINT REFERENCES payments.merchants(merchant_id),
    transaction_type VARCHAR(30) NOT NULL
        CHECK (transaction_type IN ('CARD_PURCHASE','ATM_WITHDRAWAL','E_TRANSFER_IN','E_TRANSFER_OUT','BILL_PAYMENT','DEPOSIT','FEE','REFUND','REVERSAL')),
    direction VARCHAR(10) NOT NULL CHECK (direction IN ('CREDIT','DEBIT')),
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency_code CHAR(3) NOT NULL DEFAULT 'CAD',
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('PENDING','APPROVED','DECLINED','SETTLED','REVERSED','CANCELLED')),
    initiated_at TIMESTAMPTZ NOT NULL,
    settled_at TIMESTAMPTZ,
    channel VARCHAR(20) NOT NULL CHECK (channel IN ('POS','ECOM','ATM','MOBILE','ONLINE','BRANCH','SYSTEM')),
    city VARCHAR(100),
    country_code CHAR(2) DEFAULT 'CA',
    reversal_of_transaction_id BIGINT REFERENCES payments.transactions(transaction_id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (settled_at IS NULL OR settled_at >= initiated_at),
    CHECK ((transaction_type = 'REVERSAL' AND reversal_of_transaction_id IS NOT NULL)
        OR transaction_type <> 'REVERSAL'),
    CHECK (reversal_of_transaction_id IS NULL OR reversal_of_transaction_id <> transaction_id)
);

CREATE TABLE payments.transaction_status_history (
    transaction_status_history_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    transaction_id BIGINT NOT NULL REFERENCES payments.transactions(transaction_id),
    old_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by TEXT NOT NULL DEFAULT CURRENT_USER
);

CREATE TABLE payments.refunds (
    refund_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    original_transaction_id BIGINT NOT NULL REFERENCES payments.transactions(transaction_id),
    refund_transaction_id BIGINT UNIQUE REFERENCES payments.transactions(transaction_id),
    refund_amount NUMERIC(18,2) NOT NULL CHECK (refund_amount > 0),
    reason VARCHAR(200),
    refund_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (refund_status IN ('PENDING','APPROVED','DECLINED','SETTLED')),
    requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE payments.disputes (
    dispute_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    transaction_id BIGINT NOT NULL REFERENCES payments.transactions(transaction_id),
    customer_id BIGINT NOT NULL REFERENCES core.customers(customer_id),
    dispute_reason VARCHAR(40) NOT NULL
        CHECK (dispute_reason IN ('CARD_NOT_PRESENT','DUPLICATE','AMOUNT_ERROR','SERVICE_NOT_RECEIVED','UNRECOGNIZED','OTHER')),
    dispute_status VARCHAR(20) NOT NULL DEFAULT 'OPEN'
        CHECK (dispute_status IN ('OPEN','UNDER_REVIEW','WON','LOST','CLOSED')),
    disputed_amount NUMERIC(18,2) NOT NULL CHECK (disputed_amount > 0),
    opened_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMPTZ,
    CHECK (closed_at IS NULL OR closed_at >= opened_at)
);

-- Independent external-system record. Do not FK to internal transaction: missing matches are exactly what reconciliation must detect.
CREATE TABLE payments.processor_settlements (
    processor_settlement_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    processor_reference VARCHAR(60) NOT NULL UNIQUE,
    transaction_reference VARCHAR(50) NOT NULL,
    settlement_date DATE NOT NULL,
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency_code CHAR(3) NOT NULL,
    processor_status VARCHAR(20) NOT NULL CHECK (processor_status IN ('SETTLED','REJECTED','REVERSED')),
    received_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMIT;
