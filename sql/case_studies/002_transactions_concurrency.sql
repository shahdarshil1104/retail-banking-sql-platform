-- TRANSACTIONS / SAVEPOINT / CONCURRENCY STUDY

-- Atomic transfer: CALL executes the database-side procedure.
-- Wrap in an explicit transaction if you want to inspect and rollback during learning.
BEGIN;
CALL payments.sp_transfer_money(1, 2, 25.00);
SELECT account_id, current_balance FROM core.accounts WHERE account_id IN (1,2);
ROLLBACK; -- learning demo: leaves database unchanged.

-- Savepoint demonstration.
BEGIN;
UPDATE core.accounts SET current_balance=current_balance+10 WHERE account_id=1;
SAVEPOINT after_first_change;
UPDATE core.accounts SET current_balance=current_balance+20 WHERE account_id=2;
ROLLBACK TO SAVEPOINT after_first_change;
COMMIT;

-- LOST UPDATE reasoning (run in two sessions manually):
-- Session A: BEGIN; SELECT current_balance FROM core.accounts WHERE account_id=1;
-- Session B: BEGIN; UPDATE core.accounts SET current_balance=current_balance-50 WHERE account_id=1; COMMIT;
-- Session A should not write back a stale calculated absolute balance.
-- Safer patterns: atomic UPDATE expressions and/or SELECT ... FOR UPDATE.

-- DEADLOCK reasoning:
-- A deadlock can arise if Session A locks account 1 then 2 while Session B locks 2 then 1.
-- The transfer procedure locks both requested accounts in ascending account_id order to reduce this risk.
