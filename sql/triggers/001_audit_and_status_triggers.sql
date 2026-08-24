-- Audit is intentionally generic but attached only to selected sensitive tables.
CREATE OR REPLACE FUNCTION audit.fn_capture_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    pk TEXT;
BEGIN
    IF TG_OP = 'DELETE' THEN
        pk := COALESCE(to_jsonb(OLD)->>TG_ARGV[0], '');
        INSERT INTO audit.change_log(schema_name, table_name, operation, record_pk, old_row, new_row)
        VALUES (TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_OP, pk, to_jsonb(OLD), NULL);
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' THEN
        pk := COALESCE(to_jsonb(NEW)->>TG_ARGV[0], '');
        INSERT INTO audit.change_log(schema_name, table_name, operation, record_pk, old_row, new_row)
        VALUES (TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_OP, pk, to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;
    ELSE
        pk := COALESCE(to_jsonb(NEW)->>TG_ARGV[0], '');
        INSERT INTO audit.change_log(schema_name, table_name, operation, record_pk, old_row, new_row)
        VALUES (TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_OP, pk, NULL, to_jsonb(NEW));
        RETURN NEW;
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION payments.fn_capture_transaction_status_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO payments.transaction_status_history(transaction_id, old_status, new_status)
        VALUES (NEW.transaction_id, NULL, NEW.status);
    ELSIF NEW.status IS DISTINCT FROM OLD.status THEN
        INSERT INTO payments.transaction_status_history(transaction_id, old_status, new_status)
        VALUES (NEW.transaction_id, OLD.status, NEW.status);
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_account_audit ON core.accounts;
CREATE TRIGGER trg_account_audit
AFTER INSERT OR UPDATE OR DELETE ON core.accounts
FOR EACH ROW EXECUTE FUNCTION audit.fn_capture_change('account_id');

DROP TRIGGER IF EXISTS trg_loan_audit ON lending.loans;
CREATE TRIGGER trg_loan_audit
AFTER INSERT OR UPDATE OR DELETE ON lending.loans
FOR EACH ROW EXECUTE FUNCTION audit.fn_capture_change('loan_id');

DROP TRIGGER IF EXISTS trg_transaction_status ON payments.transactions;
CREATE TRIGGER trg_transaction_status
AFTER INSERT OR UPDATE OF status ON payments.transactions
FOR EACH ROW EXECUTE FUNCTION payments.fn_capture_transaction_status_change();
