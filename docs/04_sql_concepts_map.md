# 4. SQL Concepts Map

| SQL concept | Where demonstrated | Business reason |
|---|---|---|
| PK/FK/UNIQUE/CHECK/DEFAULT | migrations | integrity at write time |
| `INNER JOIN` | customer transaction detail | enrich payment facts |
| `LEFT JOIN` | inactive/no-activity customers | preserve parent population |
| `FULL OUTER JOIN` | reconciliation | surface missing records on either side |
| `SELF JOIN` | linked/reversal transactions | compare related rows in same table |
| `CROSS JOIN` | date/status reporting grid | generate complete reporting combinations |
| aggregation/HAVING | merchant/customer metrics | KPI calculation |
| scalar/correlated subquery | behavioural comparisons | compare row to customer baseline |
| `EXISTS` / `NOT EXISTS` | KYC/activity controls | semi/anti joins |
| CTE | multi-stage analysis | readable transformation pipeline |
| recursive CTE | category hierarchy example | hierarchical traversal |
| `ROW_NUMBER` | latest transaction/address | top-1-per-group |
| `RANK` / `DENSE_RANK` | merchant/customer ranking | ranked performance |
| `LAG` / `LEAD` | velocity/status analysis | compare adjacent events |
| running `SUM OVER` | account ledger | cumulative balance |
| moving average | customer spend baseline | behavioural trend |
| window frames | rolling 7-day metrics | precise analytical windows |
| fan-out | case study | prevent double counting |
| views | customer 360 / risk queue | reusable semantic layer |
| materialized view | daily aggregates | repeated heavy analytics |
| functions | utility/risk helpers | reusable database logic |
| procedures | transfer/reversal | atomic financial workflows |
| triggers | audit/status history | automatic cross-cutting controls |
| transactions | transfer/reversal demos | atomicity and consistency |
| savepoints | transaction demo | partial recovery inside unit of work |
| row locks | transfer procedure | lost-update prevention |
| isolation | concurrency case study | read/write consistency reasoning |
| indexes | performance folder | access-path optimization |
| partial indexes | open operational queues | selective index efficiency |
| `EXPLAIN ANALYZE` | performance folder | evidence-based tuning |
| dimensional model | analytics migration | reporting-oriented schema |
| SCD Type 2 pattern | address history | preserve attribute history |
