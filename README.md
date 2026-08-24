# Retail Banking Transaction, Risk & Reconciliation SQL Platform

A portfolio-grade, **SQL-first PostgreSQL project** that models a digital retail bank and demonstrates relational data modelling, transactional correctness, advanced analytics, risk monitoring, reconciliation, testing, and query performance engineering.

> **Core rule:** every table and analytical output has an explicitly documented grain. This prevents ambiguous metrics, double counting, and fan-out errors.

## Business problem
A retail bank needs one relational platform to support customer/account operations, card and payment activity, loans, disputes/refunds, auditability, transaction reconciliation, risk-monitoring flags, and reusable analytical reporting. The database must remain correct under transactional updates and must also support complex analytical queries without silently duplicating monetary values.

## Why this project is strong
This is intentionally **not** a CRUD-only “bank management system.” It demonstrates how SQL is used for problems that matter in banks, insurance-adjacent financial operations, payment fintechs, and lending organizations:

- customer/account system of record
- transaction ledger and balance correctness
- transaction reversals and state history
- merchant and payment analytics
- customer 360 reporting
- loan delinquency and payment behaviour
- rule-based fraud/AML review queues
- bank-vs-processor reconciliation
- audit trails and data-quality controls
- fan-out join diagnosis and prevention
- ACID transactions, locking, isolation and deadlock reasoning
- indexes, partial indexes and `EXPLAIN ANALYZE`
- normalized OLTP design plus dimensional analytical modelling

## Technology
- PostgreSQL 16+
- SQL / PL/pgSQL only for core database logic
- Graphviz/Mermaid only for documentation diagrams
- Optional Docker Compose for local PostgreSQL

## Architecture

```text
Business Requirements
        ↓
Grain-First Data Model
        ↓
Normalized OLTP Schemas
(core / payments / lending)
        ↓
Integrity + Transaction Controls
        ↓
Risk / Audit / Reconciliation
        ↓
Reusable Views + Analytical SQL
        ↓
Dimensional Analytics Model
        ↓
Performance + Tests
```

## PostgreSQL schemas
| Schema | Responsibility |
|---|---|
| `core` | customers, addresses, accounts |
| `payments` | cards, merchants, transactions, status history, disputes, refunds, processor settlements |
| `lending` | loans and loan payments |
| `risk` | fraud and AML-style review alerts |
| `analytics` | reporting views/materialized views and dimensional tables |
| `audit` | append-only change history |

## Repository structure

```text
.
├── README.md
├── docker-compose.yml
├── Makefile
├── docs/
├── diagrams/
├── scripts/
└── sql/
    ├── migrations/
    ├── seed/
    ├── queries/
    ├── analytics/
    ├── procedures/
    ├── triggers/
    ├── views/
    ├── case_studies/
    ├── performance/
    └── tests/
```

## Quick start

### Option A — Docker
```bash
docker compose up -d
make build
make seed
make test
```

### Option B — existing PostgreSQL
Create a database named `retail_banking_sql`, then execute files in the order documented in [`docs/06_execution_order.md`](docs/06_execution_order.md).

## Suggested interview description
> Designed an end-to-end PostgreSQL retail-banking platform using grain-first relational modelling, normalized OLTP schemas, ACID transfer/reversal procedures, triggers and audit controls, reconciliation logic, advanced CTE/window-function analytics, fan-out prevention, risk-monitoring rules, dimensional modelling, and query-performance optimization across large synthetic transaction datasets.

## Start here
1. [`docs/01_business_case.md`](docs/01_business_case.md)
2. [`docs/02_architecture_and_decisions.md`](docs/02_architecture_and_decisions.md)
3. [`docs/03_data_model_and_grain.md`](docs/03_data_model_and_grain.md)
4. [`docs/04_sql_concepts_map.md`](docs/04_sql_concepts_map.md)
5. [`docs/05_business_questions.md`](docs/05_business_questions.md)
6. [`docs/06_execution_order.md`](docs/06_execution_order.md)
7. [`docs/07_interview_story.md`](docs/07_interview_story.md)