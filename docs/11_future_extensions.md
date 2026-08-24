# 11. Future Extensions

After the core project is understood, strong extensions include:

1. joint account ownership via `core.account_parties` many-to-many bridge;
2. true double-entry ledger with journals and balanced entries;
3. effective-dated product/pricing tables;
4. foreign-exchange rates and cross-currency transfers;
5. transaction partitioning by date for very large fact tables;
6. row-level security and role-based permissions;
7. incremental materialized aggregate strategy;
8. SCD Type 2 update procedure for `analytics.dim_customer`;
9. data-retention/archive strategy;
10. CI execution of SQL tests in GitHub Actions.

These are intentionally extensions rather than prerequisites. The base project already demonstrates the majority of SQL concepts expected in analyst/data-engineering/database interviews.
