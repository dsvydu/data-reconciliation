-- Synthetic reconciliation checks. Adapt table/column names; no real data.
-- 1) Control totals by day/status
SELECT 'source' AS side, CAST(order_date AS DATE) AS d, status,
       COUNT(*) AS rows_cnt, COUNT(DISTINCT order_id) AS keys_cnt,
       SUM(amount) AS amount_sum, MIN(order_date) AS min_dt, MAX(order_date) AS max_dt
FROM source_orders GROUP BY CAST(order_date AS DATE), status
UNION ALL
SELECT 'target', CAST(order_date AS DATE), status,
       COUNT(*), COUNT(DISTINCT order_id), SUM(amount), MIN(order_date), MAX(order_date)
FROM target_orders GROUP BY CAST(order_date AS DATE), status;

-- 2) Missing in target / extra in target
SELECT s.order_id AS missing_in_target
FROM source_orders s LEFT JOIN target_orders t ON t.order_id = s.order_id
WHERE t.order_id IS NULL;

SELECT t.order_id AS extra_in_target
FROM target_orders t LEFT JOIN source_orders s ON s.order_id = t.order_id
WHERE s.order_id IS NULL;

-- 3) Duplicates
SELECT order_id, COUNT(*) AS n FROM target_orders GROUP BY order_id HAVING COUNT(*) > 1;

-- 4) Attribute differences (null-safe, money tolerance 0.01)
SELECT s.order_id, s.status AS src_status, t.status AS tgt_status,
       s.amount AS src_amount, t.amount AS tgt_amount
FROM source_orders s JOIN target_orders t ON t.order_id = s.order_id
WHERE COALESCE(s.status,'') <> COALESCE(t.status,'')
   OR ABS(COALESCE(s.amount,0) - COALESCE(t.amount,0)) > 0.01;

-- 5) Orphans / referential integrity
SELECT o.order_id, o.customer_id FROM target_orders o
LEFT JOIN dim_customer c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;
