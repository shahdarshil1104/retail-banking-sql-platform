# 5. Business Questions Implemented

## Customer / deposits
1. Which customers have multiple active accounts?
2. Which customers had no completed transaction in the last 90 days?
3. What is each customer's current relationship balance?
4. What is each customer's latest transaction?
5. Which customers increased monthly spend materially versus their prior baseline?

## Payments / merchants
6. What are transaction count, value, decline rate, refund rate, and dispute rate by merchant?
7. Which merchants have a high decline rate with meaningful volume?
8. Which cards have rapid consecutive transactions?
9. Which transactions were reversed and what were the linked reversal records?
10. What is the running debit/credit ledger by account?

## Risk monitoring
11. Which customers exceeded a configurable daily transaction-velocity threshold?
12. Which customers have repeated declined attempts within a short window?
13. Which high-value transactions occurred soon after a new merchant/card pattern?
14. Which customers show multiple near-threshold credits over a rolling period? (review flag only)

## Lending
15. Which loans have overdue scheduled payments?
16. What is the outstanding principal by customer?
17. Rank customers by days past due within risk segment.

## Reconciliation
18. Which internal processor-eligible transactions are absent externally?
19. Which external settlement records have no internal transaction?
20. Which matched records disagree on amount/currency/status?

## Data quality
21. Are any supposedly unique business references duplicated?
22. Do any child rows have invalid parents?
23. Are there impossible date ranges or negative amounts?
24. Do posted reversals correctly link to originals?

## Advanced SQL correctness
25. Demonstrate how joining transactions and loan payments at customer level creates a fan-out.
26. Correct it using pre-aggregation to customer grain.
27. Build a complete date × transaction-status grid including zero-count combinations.
28. Find gaps/islands of consecutive active transaction days.
29. Calculate rolling 7-day and 30-day customer metrics.
30. Produce a reusable Customer 360 output.
