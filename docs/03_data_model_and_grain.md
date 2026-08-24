# 3. Data Model and Grain Register

## Core entities
| Table | Grain | Primary relationship |
|---|---|---|
| `core.customers` | one row per customer | parent of accounts/addresses |
| `core.customer_addresses` | one row per address version per customer | many-to-one customer |
| `core.accounts` | one row per deposit account | many-to-one customer |
| `payments.cards` | one row per issued card | many-to-one account |
| `payments.merchants` | one row per merchant | parent of merchant transactions |
| `payments.transactions` | one row per initiated financial transaction | many-to-one account; optional card/merchant |
| `payments.transaction_status_history` | one row per transaction status transition | many-to-one transaction |
| `payments.refunds` | one row per refund event | many-to-one original transaction |
| `payments.disputes` | one row per dispute case | many-to-one transaction |
| `payments.processor_settlements` | one row per processor settlement record | independent external feed |
| `lending.loans` | one row per loan contract | many-to-one customer |
| `lending.loan_payments` | one row per scheduled/posted loan payment | many-to-one loan |
| `risk.fraud_alerts` | one row per fraud-review rule hit | optional transaction/customer |
| `risk.aml_alerts` | one row per AML-style review rule hit | customer-level or transaction-level |
| `audit.change_log` | one row per audited database change | generic audit trail |

## Why grain matters
Suppose one customer has 5 transactions and 3 loan payments. A direct customer → transactions → loan payments join produces up to 15 combinations. If transaction amounts are summed after that join, transaction value is tripled. The query is syntactically valid but analytically wrong.

Correct strategy: aggregate each one-to-many branch to the desired customer grain **before** joining branches.

## Cardinalities
```text
Customer 1 ───< Account 1 ───< Transaction >─── 0..1 Merchant
   │              │                 │
   │              └───< Card        ├───< Status History
   │                                ├───< Refund
   │                                └───< Dispute
   │
   ├───< Address Version
   └───< Loan 1 ───< Loan Payment
```

## Normalization reasoning
- customer demographic fields belong in `customers`, not repeated on each transaction;
- account attributes belong in `accounts`;
- merchant attributes belong in `merchants`;
- transaction status events are separated from transaction identity;
- external settlements remain separate because reconciliation requires independent records.
