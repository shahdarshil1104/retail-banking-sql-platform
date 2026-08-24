# 7. Interview Story and Resume Framing

## 30-second project explanation
I built a PostgreSQL retail-banking transaction and risk platform to solve a realistic data problem: operational tables need transactional correctness, while analysts need accurate customer/merchant metrics without double counting. I used grain-first normalized modelling, constraints, stored procedures and row locks for financial operations, then built CTE/window-function analytics, reconciliation, risk-monitoring rules, audit trails, data-quality tests, and a dimensional analytics layer. I also reproduced a fan-out join bug and fixed it with pre-aggregation, then validated indexing decisions with `EXPLAIN ANALYZE`.

## Strong technical decisions to discuss
- Why exact `NUMERIC` for money instead of floating point
- Why status history is separate from current status
- Why a reversal record is preferable to deleting a posted transaction
- Why grain is documented before query design
- Why normalized OLTP and dimensional analytics coexist
- Why risk rules produce explainable alerts, not definitive fraud labels
- Why account rows are locked during transfers
- Why partial indexes target active operational queues
- Why reconciliation compares independent internal/external records

## Resume bullets
- Designed a PostgreSQL retail-banking platform across customer, payments, lending, risk, audit and analytics domains, enforcing grain, PK/FK, uniqueness, check constraints and historical state tracking across a normalized OLTP model.
- Implemented atomic account transfers/reversals with row-level locks, audit/status triggers and transaction controls; built reconciliation and data-quality SQL to detect missing, duplicate and mismatched financial records.
- Developed advanced CTE/window-function analytics for Customer 360, running balances, rolling spend, merchant performance and rule-based risk review, while preventing fan-out double counting through grain-aware pre-aggregation.
- Tuned high-volume transaction queries using composite/partial indexes and `EXPLAIN ANALYZE`, and created a dimensional fact/dimension layer for reusable analytical workloads.

## STAR-style interview framing
**Situation:** payments, lending and customer tables exist at different grains and the bank needs trustworthy operational and analytical outputs.

**Task:** design a SQL-first system that preserves financial correctness while supporting risk, reconciliation and customer analytics.

**Action:** modelled domains, enforced constraints, implemented atomic procedures/locks, built advanced analytics and reconciliation, tested fan-out/data-quality failure cases, and tuned access paths.

**Result:** a reproducible portfolio database demonstrating both transactional database engineering and analytical SQL rather than isolated query exercises.
