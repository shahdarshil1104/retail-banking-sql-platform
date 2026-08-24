BEGIN;

-- Foreign-key and common join paths.
CREATE INDEX idx_addresses_customer ON core.customer_addresses(customer_id);
CREATE UNIQUE INDEX uq_customer_current_home_address
    ON core.customer_addresses(customer_id, address_type)
    WHERE is_current;
CREATE INDEX idx_accounts_customer ON core.accounts(customer_id);
CREATE INDEX idx_cards_account ON payments.cards(account_id);
CREATE INDEX idx_tx_account_time ON payments.transactions(account_id, initiated_at DESC);
CREATE INDEX idx_tx_card_time ON payments.transactions(card_id, initiated_at DESC) WHERE card_id IS NOT NULL;
CREATE INDEX idx_tx_merchant_time ON payments.transactions(merchant_id, initiated_at DESC) WHERE merchant_id IS NOT NULL;
CREATE INDEX idx_tx_status_time ON payments.transactions(status, initiated_at DESC);
CREATE INDEX idx_tx_reversal_of ON payments.transactions(reversal_of_transaction_id) WHERE reversal_of_transaction_id IS NOT NULL;
CREATE INDEX idx_status_hist_tx_time ON payments.transaction_status_history(transaction_id, changed_at);
CREATE INDEX idx_refund_original ON payments.refunds(original_transaction_id);
CREATE INDEX idx_dispute_tx ON payments.disputes(transaction_id);
CREATE INDEX idx_loans_customer ON lending.loans(customer_id);
CREATE INDEX idx_loan_payments_loan_due ON lending.loan_payments(loan_id, due_date);
CREATE INDEX idx_processor_txref ON payments.processor_settlements(transaction_reference);

-- Operational queues: partial indexes avoid indexing closed history unnecessarily.
CREATE INDEX idx_open_fraud_alerts ON risk.fraud_alerts(created_at DESC)
    WHERE alert_status IN ('OPEN','IN_REVIEW');
CREATE INDEX idx_open_aml_alerts ON risk.aml_alerts(created_at DESC)
    WHERE alert_status IN ('OPEN','IN_REVIEW');
CREATE INDEX idx_open_disputes ON payments.disputes(opened_at DESC)
    WHERE dispute_status IN ('OPEN','UNDER_REVIEW');

COMMIT;
