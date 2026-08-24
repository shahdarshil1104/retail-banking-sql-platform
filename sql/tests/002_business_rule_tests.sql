DO $$
BEGIN
  IF EXISTS (
      SELECT 1
      FROM payments.transactions r
      LEFT JOIN payments.transactions o ON o.transaction_id=r.reversal_of_transaction_id
      WHERE r.transaction_type='REVERSAL'
        AND (o.transaction_id IS NULL OR o.transaction_type='REVERSAL')
  ) THEN RAISE EXCEPTION 'Invalid reversal linkage'; END IF;

  IF EXISTS (
      SELECT 1
      FROM payments.refunds rf
      JOIN payments.transactions t ON t.transaction_id=rf.original_transaction_id
      GROUP BY rf.original_transaction_id, t.amount
      HAVING SUM(rf.refund_amount) > t.amount
  ) THEN RAISE EXCEPTION 'Refund total exceeds original transaction'; END IF;

  IF EXISTS (
      SELECT 1 FROM core.accounts
      WHERE account_status='CLOSED' AND closed_at IS NULL
  ) THEN RAISE EXCEPTION 'Closed account missing closed_at'; END IF;
END $$;

SELECT 'business_rule_tests_passed' AS result;
