# 10. Assumptions and Limitations

## Important assumptions
- All monetary examples are synthetic.
- Most operational examples use CAD and deliberately avoid FX complexity.
- Account ownership is simplified to one primary customer per account; real banks may support joint ownership through an account-party bridge table.
- Card data is masked/synthetic and is not intended to model PCI production requirements.
- `current_balance` is maintained as an operational field to demonstrate transactions/locking; a production ledger would often use stronger double-entry accounting patterns.
- Risk thresholds are educational examples, not regulatory thresholds or legal conclusions.

## Deliberate simplifications
### Single-owner accounts
A many-to-many `account_parties` model is more realistic for joint accounts, but one owner keeps the first version teachable. This can be a future extension.

### Simplified ledger
The project records debit/credit transaction events and account balances. A production bank would often implement a dedicated immutable double-entry ledger with balanced journal entries. That is intentionally listed as an advanced extension rather than obscuring the core SQL curriculum.

### No FX conversion
Cross-currency transfers raise an exception in the procedure. FX requires rates, effective timestamps, spread/fee logic, rounding policy, and reconciliation rules and deserves a separate module.

### No hard delete policy on posted transactions
Posted activity should be reversed, not deleted. This supports audit and reconciliation reasoning.
