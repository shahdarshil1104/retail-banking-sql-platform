-- Recursive CTE example using an inline merchant-category hierarchy.
WITH RECURSIVE category_tree(code, parent_code, name, depth, path) AS (
    SELECT code, parent_code, name, 1, name::text
    FROM (VALUES
      ('ROOT',NULL,'All Merchants'),
      ('RETAIL','ROOT','Retail'),
      ('FOOD','ROOT','Food'),
      ('GROCERY','RETAIL','Grocery'),
      ('ELECTRONICS','RETAIL','Electronics'),
      ('RESTAURANT','FOOD','Restaurants')
    ) v(code,parent_code,name)
    WHERE parent_code IS NULL
    UNION ALL
    SELECT v.code, v.parent_code, v.name, ct.depth+1, ct.path || ' > ' || v.name
    FROM (VALUES
      ('ROOT',NULL,'All Merchants'),
      ('RETAIL','ROOT','Retail'),
      ('FOOD','ROOT','Food'),
      ('GROCERY','RETAIL','Grocery'),
      ('ELECTRONICS','RETAIL','Electronics'),
      ('RESTAURANT','FOOD','Restaurants')
    ) v(code,parent_code,name)
    JOIN category_tree ct ON v.parent_code=ct.code
)
SELECT * FROM category_tree ORDER BY path;

-- Gaps and islands: consecutive dates on which a customer transacted.
WITH active_days AS (
  SELECT DISTINCT a.customer_id, t.initiated_at::date AS d
  FROM payments.transactions t JOIN core.accounts a ON a.account_id=t.account_id
  WHERE t.status='SETTLED'
), numbered AS (
  SELECT *, d - (ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY d))::int AS grp
  FROM active_days
)
SELECT customer_id, MIN(d) AS island_start, MAX(d) AS island_end, COUNT(*) AS consecutive_days
FROM numbered
GROUP BY customer_id, grp
HAVING COUNT(*) >= 2
ORDER BY consecutive_days DESC;
