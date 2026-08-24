BEGIN;

CREATE TABLE lending.loans (
    loan_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    loan_number VARCHAR(30) NOT NULL UNIQUE,
    customer_id BIGINT NOT NULL REFERENCES core.customers(customer_id),
    loan_type VARCHAR(20) NOT NULL CHECK (loan_type IN ('PERSONAL','AUTO','LOC')),
    original_principal NUMERIC(18,2) NOT NULL CHECK (original_principal > 0),
    outstanding_principal NUMERIC(18,2) NOT NULL CHECK (outstanding_principal >= 0),
    annual_interest_rate NUMERIC(7,4) NOT NULL CHECK (annual_interest_rate >= 0),
    start_date DATE NOT NULL,
    maturity_date DATE NOT NULL,
    loan_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        CHECK (loan_status IN ('ACTIVE','PAID_OFF','DELINQUENT','DEFAULTED','CLOSED')),
    CHECK (maturity_date > start_date),
    CHECK (outstanding_principal <= original_principal)
);

CREATE TABLE lending.loan_payments (
    loan_payment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    loan_id BIGINT NOT NULL REFERENCES lending.loans(loan_id),
    due_date DATE NOT NULL,
    scheduled_amount NUMERIC(18,2) NOT NULL CHECK (scheduled_amount > 0),
    paid_amount NUMERIC(18,2) NOT NULL DEFAULT 0 CHECK (paid_amount >= 0),
    paid_at TIMESTAMPTZ,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'SCHEDULED'
        CHECK (payment_status IN ('SCHEDULED','PAID','PARTIAL','OVERDUE','WAIVED')),
    CHECK ((payment_status = 'PAID' AND paid_at IS NOT NULL) OR payment_status <> 'PAID')
);

CREATE TABLE risk.fraud_alerts (
    fraud_alert_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES core.customers(customer_id),
    transaction_id BIGINT REFERENCES payments.transactions(transaction_id),
    rule_code VARCHAR(50) NOT NULL,
    severity VARCHAR(10) NOT NULL CHECK (severity IN ('LOW','MEDIUM','HIGH')),
    evidence JSONB NOT NULL DEFAULT '{}'::jsonb,
    alert_status VARCHAR(20) NOT NULL DEFAULT 'OPEN'
        CHECK (alert_status IN ('OPEN','IN_REVIEW','CLOSED_FALSE_POSITIVE','CLOSED_ESCALATED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMPTZ
);

CREATE TABLE risk.aml_alerts (
    aml_alert_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES core.customers(customer_id),
    transaction_id BIGINT REFERENCES payments.transactions(transaction_id),
    rule_code VARCHAR(50) NOT NULL,
    severity VARCHAR(10) NOT NULL CHECK (severity IN ('LOW','MEDIUM','HIGH')),
    evidence JSONB NOT NULL DEFAULT '{}'::jsonb,
    alert_status VARCHAR(20) NOT NULL DEFAULT 'OPEN'
        CHECK (alert_status IN ('OPEN','IN_REVIEW','CLOSED_NO_ACTION','CLOSED_ESCALATED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMPTZ
);

CREATE TABLE audit.change_log (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    schema_name TEXT NOT NULL,
    table_name TEXT NOT NULL,
    operation TEXT NOT NULL CHECK (operation IN ('INSERT','UPDATE','DELETE')),
    record_pk TEXT,
    old_row JSONB,
    new_row JSONB,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by TEXT NOT NULL DEFAULT CURRENT_USER
);

COMMIT;
