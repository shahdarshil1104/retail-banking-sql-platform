# 8. Testing Strategy

## Layers of validation
1. **DDL constraints** reject invalid data before it enters the model.
2. **Integrity assertions** query for conditions that should return zero rows/counts.
3. **Business-rule assertions** validate ledger/reversal/status assumptions.
4. **Reconciliation checks** compare independent datasets.
5. **Performance checks** inspect query plans rather than assuming an index helped.

## Why SQL assertions
A portfolio project should prove its invariants. A query that returns zero broken records is simple, transparent, and runnable in CI or manually.

## Examples
- no orphan transactions
- no duplicate transaction references
- no refund greater than original amount in aggregate
- no current address with a non-null `valid_to`
- no closed account with `closed_at` missing
- each reversal links to an existing non-reversal transaction
