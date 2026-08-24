-- Fail-fast SQL assertions using PL/pgSQL DO blocks.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM core.customers GROUP BY customer_number HAVING COUNT(*)>1) THEN
    RAISE EXCEPTION 'Duplicate customer_number detected';
  END IF;
  IF EXISTS (SELECT 1 FROM payments.transactions GROUP BY transaction_reference HAVING COUNT(*)>1) THEN
    RAISE EXCEPTION 'Duplicate transaction_reference detected';
  END IF;
  IF EXISTS (
      SELECT 1 FROM payments.transactions t
      LEFT JOIN core.accounts a ON a.account_id=t.account_id
      WHERE a.account_id IS NULL
  ) THEN RAISE EXCEPTION 'Orphan transaction detected'; END IF;
  IF EXISTS (
      SELECT 1 FROM core.customer_addresses
      WHERE is_current AND valid_to IS NOT NULL
  ) THEN RAISE EXCEPTION 'Current address has valid_to'; END IF;
END $$;

SELECT 'integrity_tests_passed' AS result;
