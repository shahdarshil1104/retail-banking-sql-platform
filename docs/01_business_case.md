# 1. Business Case

## Scenario
**NorthStar Digital Bank** is a fictional Canadian retail bank. It offers chequing/savings accounts, payment cards, merchant payments, and consumer loans. The institution receives transaction activity from internal systems and external payment processors.

The business has four recurring problems:

1. **Operational correctness** — balances and transaction states must stay internally consistent.
2. **Analytical correctness** — reports must not double count money when tables at different grains are joined.
3. **Control & risk visibility** — unusual activity, disputes, reversals, delinquency, and reconciliation breaks must be visible for human review.
4. **Performance** — analysts need repeatable queries over high-volume transaction history.

## Stakeholders
- Payments Operations
- Fraud Operations
- AML/Financial Crime Operations
- Credit Risk / Lending Operations
- Customer Analytics
- Finance / Reconciliation
- Data Engineering / Database Engineering
- Internal Audit

## Functional requirements
### Customer & account
- maintain a unique customer record
- preserve customer address history
- support multiple accounts per customer
- prevent invalid account states

### Payments
- issue multiple cards per account
- record card/e-transfer/ATM/bill-payment activity
- maintain status transitions independently from the transaction fact
- support refunds and disputes
- ingest external processor settlement records

### Lending
- maintain loan contracts and scheduled/posted payments
- calculate outstanding principal and days past due

### Risk and controls
- generate review alerts from explainable SQL rules
- retain audit history for sensitive changes
- reconcile bank transactions against processor settlements

### Analytics
- customer 360
- daily/monthly transaction summaries
- merchant decline/refund/dispute analysis
- credit utilization/delinquency-style reporting
- transaction velocity and behavioural baselines

## Non-functional requirements
- money uses exact numeric types, never binary floating point
- referential integrity is database-enforced
- business rules use constraints where possible
- multi-table financial changes use transactions
- high-volume access paths are indexed based on query patterns
- every table and metric has a documented grain
- analytical joins must explicitly address cardinality/fan-out risk

## Out of scope
- real customer data
- a production AML decision engine
- machine learning
- dashboards/APIs
- PCI-certified card storage; card numbers are synthetic/masked

## Success criteria
The project is successful if a reviewer can:
1. build the database from scratch;
2. seed realistic synthetic data;
3. run business analytics and controls;
4. reproduce a fan-out error and its fix;
5. execute a safe account transfer and reversal;
6. inspect reconciliation exceptions;
7. run automated SQL assertions;
8. compare query plans before/after indexes.
