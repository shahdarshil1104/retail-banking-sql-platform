# 2. Architecture and Design Decisions

This document explains **why** the project is designed this way and what alternatives were considered.

## ADR-001 — PostgreSQL instead of SQLite or MySQL
**Decision:** PostgreSQL 16+.

**Why:** The project needs strong transactional behaviour, row-level locking, rich window functions, recursive CTEs, schemas, materialized views, partial indexes, `EXPLAIN ANALYZE`, procedural functions/triggers, and robust constraint support in one database.

**Why not SQLite:** excellent for embedded/local applications, but it would weaken concurrency/isolation/locking demonstrations and enterprise-style schema separation.

**Why not MySQL:** MySQL can implement most core concepts, but PostgreSQL provides a particularly cohesive feature set for this learning objective, including partial indexes and rich execution-plan analysis.

## ADR-002 — One database, multiple PostgreSQL schemas
**Decision:** `core`, `payments`, `lending`, `risk`, `analytics`, `audit`.

**Why:** Schemas create explicit domain boundaries without requiring distributed services. They reduce naming collisions, improve permissions/readability, and make fully-qualified ownership obvious.

**Alternative rejected:** putting everything in `public`. It is simpler initially but becomes hard to navigate and does not teach domain-oriented database organization.

## ADR-003 — Grain-first modelling
**Decision:** define “what one row represents” before table creation.

**Why:** SQL errors often come from combining tables with different grains. Grain drives uniqueness, keys, aggregation semantics, and join cardinality. It is also the foundation for diagnosing fan-out joins.

## ADR-004 — Normalized OLTP core + analytical model
**Decision:** normalize operational data roughly to 3NF, then create analytical outputs/dimensional tables separately.

**Why:** Operational writes need integrity and low duplication; analytical reads often benefit from precomputed or dimensional structures. One model should not be forced to optimize both purposes.

**Alternative rejected:** one giant denormalized transaction table. Easy to query initially, but customer/merchant/account attributes repeat, updates become error-prone, and history semantics are unclear.

## ADR-005 — `NUMERIC(18,2)` for money
**Decision:** exact numeric values for CAD-style monetary fields.

**Why:** binary floating point can introduce representation errors. Financial arithmetic should be deterministic at the stored precision.

**Alternative rejected:** `FLOAT`/`DOUBLE PRECISION` for monetary balances.

## ADR-006 — Surrogate technical keys plus business keys
**Decision:** `BIGINT GENERATED ... AS IDENTITY` primary keys plus unique business identifiers such as `customer_number`, `account_number`, and `transaction_reference`.

**Why:** surrogate keys are compact/stable join targets; business identifiers can change format or originate externally. Unique constraints still protect business identity.

**Alternative rejected:** using email/account number as the primary key. Those are meaningful externally and may have lifecycle/format concerns.

## ADR-007 — Transaction status history in a separate table
**Decision:** keep current status on `payments.transactions` and each state transition in `payments.transaction_status_history`.

**Why:** operational reads need the current state quickly, while audit/latency analysis needs historical transitions. A separate history table preserves event chronology without repeatedly overwriting evidence.

## ADR-008 — Ledger-style transaction records remain immutable after posting
**Decision:** financial corrections use a reversal transaction linked to the original rather than deleting posted activity.

**Why:** financial systems need traceability. Deleting history breaks reconciliation and auditability.

## ADR-009 — Triggers used narrowly
**Decision:** use triggers for audit history and status history, not as the primary home for all business logic.

**Why:** triggers are powerful but implicit. Critical multi-step workflows are clearer in explicit procedures/transactions. Triggers are reserved for cross-cutting invariants where automatic enforcement is valuable.

**Alternative rejected:** hiding the entire transfer workflow inside triggers.

## ADR-010 — Procedures for multi-row financial operations
**Decision:** account transfer and transaction reversal are implemented as stored procedures/functions using transactions/locks.

**Why:** debit + credit + transaction records must succeed or fail together. Explicit procedural boundaries communicate the unit of work.

## ADR-011 — `SELECT ... FOR UPDATE` for balance-sensitive operations
**Decision:** lock account rows during transfers.

**Why:** it prevents concurrent transactions from reading and updating the same balance based on stale values and demonstrates lost-update prevention.

## ADR-012 — Address history rather than overwriting one address
**Decision:** `core.customer_addresses` uses `valid_from`, `valid_to`, `is_current`.

**Why:** banks often need historical customer information for operational/audit context. Overwriting would lose the address that was valid when an older event occurred.

## ADR-013 — Rules generate alerts, not guilt labels
**Decision:** risk SQL creates human-review alerts with reason codes and evidence.

**Why:** a threshold/velocity rule indicates unusual behaviour, not proof of fraud or money laundering. Explainable review queues are the correct scope for a SQL portfolio project.

## ADR-014 — Reconciliation is modelled explicitly
**Decision:** internal transactions and external processor settlements remain separate and are reconciled with a full outer join.

**Why:** reconciliation is precisely about comparing two independent systems of record. Combining them too early would hide missing or mismatched records.

## ADR-015 — Synthetic data generated in SQL
**Decision:** use `generate_series`, deterministic/randomized SQL expressions, and seeded relationships.

**Why:** keeps the portfolio SQL-first and allows millions of rows without shipping sensitive or huge CSV files.

## ADR-016 — Indexes follow query patterns, not “index every column”
**Decision:** indexes target joins, customer/date lookups, settlement references, open alerts, and status/date predicates.

**Why:** indexes accelerate reads but increase storage and write cost. The project demonstrates deliberate trade-offs and validates them with query plans.

## ADR-017 — Partial indexes for selective operational queues
**Decision:** index open alerts/disputes rather than every status equally.

**Why:** operations teams often query a small active subset repeatedly. Partial indexes can be smaller and more targeted.

## ADR-018 — Materialized view only for expensive reusable aggregates
**Decision:** materialize daily transaction summaries, while keeping low-cost/current views normal.

**Why:** materialization trades freshness and refresh work for faster repeated reads. It should be used where that trade makes sense, not everywhere.

## ADR-019 — No hard-coded regulatory conclusions
**Decision:** thresholds are examples/configurable business rules.

**Why:** regulations, reporting obligations, geography, product risk, and institutional policy vary. The project teaches SQL patterns, not legal/compliance advice.
