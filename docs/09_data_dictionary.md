# 9. Data Dictionary

This is a concise business dictionary for the principal fields. The DDL remains the authoritative technical definition.

## `core.customers`
- `customer_id`: surrogate database key.
- `customer_number`: stable business-facing customer reference.
- `kyc_status`: operational KYC workflow state.
- `risk_segment`: synthetic business segmentation used for analytics examples.
- `customer_status`: lifecycle state independent of KYC.

## `core.accounts`
- `account_id`: surrogate key.
- `account_number`: unique external/business account reference.
- `current_balance`: operational balance snapshot; exact numeric.
- `account_status`: ACTIVE/FROZEN/CLOSED.

## `payments.transactions`
- `transaction_id`: surrogate transaction key.
- `transaction_reference`: unique business reference used for reconciliation.
- `account_id`: account against which activity is posted.
- `card_id`: nullable because not every transaction is card-based.
- `merchant_id`: nullable because transfers/deposits may have no merchant.
- `transaction_type`: business event classification.
- `direction`: CREDIT or DEBIT relative to the account.
- `amount`: positive magnitude; direction carries sign semantics.
- `status`: current operational state.
- `reversal_of_transaction_id`: self-reference used only for reversal events.

## `payments.processor_settlements`
- Separate external feed representing what the payment processor reports.
- `transaction_reference` is intentionally not a foreign key so missing internal matches remain representable.

## `risk.*_alerts`
- One row is one explainable rule hit requiring review.
- `evidence` is JSONB because rule-specific evidence shapes vary while the core alert structure remains stable.

## `audit.change_log`
- append-only representation of selected row changes.
- stores old/new row images as JSONB for inspection and traceability.
