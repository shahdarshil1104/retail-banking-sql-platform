-- Multi-step financial logic lives in explicit procedures/functions rather than hidden trigger chains.

CREATE OR REPLACE PROCEDURE payments.sp_transfer_money(
    p_source_account_id BIGINT,
    p_destination_account_id BIGINT,
    p_amount NUMERIC(18,2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_source_balance NUMERIC(18,2);
    v_currency CHAR(3);
    v_dest_currency CHAR(3);
    v_ref TEXT := 'XFER-' || to_char(clock_timestamp(), 'YYYYMMDDHH24MISSUS');
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'Transfer amount must be positive';
    END IF;
    IF p_source_account_id = p_destination_account_id THEN
        RAISE EXCEPTION 'Source and destination accounts must differ';
    END IF;

    -- Consistent lock ordering reduces deadlock risk.
    PERFORM 1
    FROM core.accounts
    WHERE account_id IN (p_source_account_id, p_destination_account_id)
    ORDER BY account_id
    FOR UPDATE;

    SELECT current_balance, currency_code
      INTO v_source_balance, v_currency
      FROM core.accounts
     WHERE account_id = p_source_account_id
       AND account_status = 'ACTIVE';

    SELECT currency_code
      INTO v_dest_currency
      FROM core.accounts
     WHERE account_id = p_destination_account_id
       AND account_status = 'ACTIVE';

    IF v_source_balance IS NULL OR v_dest_currency IS NULL THEN
        RAISE EXCEPTION 'Both accounts must exist and be ACTIVE';
    END IF;
    IF v_currency <> v_dest_currency THEN
        RAISE EXCEPTION 'Cross-currency transfers are outside project scope';
    END IF;
    IF v_source_balance < p_amount THEN
        RAISE EXCEPTION 'Insufficient funds';
    END IF;

    UPDATE core.accounts
       SET current_balance = current_balance - p_amount,
           updated_at = CURRENT_TIMESTAMP
     WHERE account_id = p_source_account_id;

    UPDATE core.accounts
       SET current_balance = current_balance + p_amount,
           updated_at = CURRENT_TIMESTAMP
     WHERE account_id = p_destination_account_id;

    INSERT INTO payments.transactions
      (transaction_reference, account_id, transaction_type, direction, amount, currency_code, status, initiated_at, settled_at, channel)
    VALUES
      (v_ref || '-OUT', p_source_account_id, 'E_TRANSFER_OUT', 'DEBIT', p_amount, v_currency, 'SETTLED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'ONLINE'),
      (v_ref || '-IN',  p_destination_account_id, 'E_TRANSFER_IN', 'CREDIT', p_amount, v_currency, 'SETTLED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'ONLINE');
END;
$$;

CREATE OR REPLACE PROCEDURE payments.sp_reverse_transaction(p_original_transaction_id BIGINT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_tx payments.transactions%ROWTYPE;
    v_new_direction VARCHAR(10);
    v_ref TEXT := 'REV-' || to_char(clock_timestamp(), 'YYYYMMDDHH24MISSUS');
BEGIN
    SELECT * INTO v_tx
    FROM payments.transactions
    WHERE transaction_id = p_original_transaction_id
    FOR UPDATE;

    IF NOT FOUND THEN RAISE EXCEPTION 'Original transaction not found'; END IF;
    IF v_tx.status NOT IN ('APPROVED','SETTLED') THEN RAISE EXCEPTION 'Only approved/settled transactions can be reversed'; END IF;
    IF EXISTS (SELECT 1 FROM payments.transactions WHERE reversal_of_transaction_id = p_original_transaction_id) THEN
        RAISE EXCEPTION 'Transaction already has a reversal';
    END IF;

    SELECT * FROM core.accounts WHERE account_id = v_tx.account_id FOR UPDATE;
    v_new_direction := CASE v_tx.direction WHEN 'DEBIT' THEN 'CREDIT' ELSE 'DEBIT' END;

    IF v_new_direction = 'CREDIT' THEN
        UPDATE core.accounts SET current_balance = current_balance + v_tx.amount, updated_at = CURRENT_TIMESTAMP
        WHERE account_id = v_tx.account_id;
    ELSE
        UPDATE core.accounts SET current_balance = current_balance - v_tx.amount, updated_at = CURRENT_TIMESTAMP
        WHERE account_id = v_tx.account_id AND current_balance >= v_tx.amount;
        IF NOT FOUND THEN RAISE EXCEPTION 'Insufficient balance to reverse credit transaction'; END IF;
    END IF;

    INSERT INTO payments.transactions
      (transaction_reference, account_id, card_id, merchant_id, transaction_type, direction,
       amount, currency_code, status, initiated_at, settled_at, channel, city, country_code, reversal_of_transaction_id)
    VALUES
      (v_ref, v_tx.account_id, v_tx.card_id, v_tx.merchant_id, 'REVERSAL', v_new_direction,
       v_tx.amount, v_tx.currency_code, 'SETTLED', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP,
       'SYSTEM', v_tx.city, v_tx.country_code, v_tx.transaction_id);

    UPDATE payments.transactions SET status = 'REVERSED' WHERE transaction_id = v_tx.transaction_id;
END;
$$;
