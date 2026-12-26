-- ADVANCED SQL: Recursive CTE Date Spine, Pareto 80/20, Co-Purchase Pairs

-- Q1: Pareto (80/20) revenue concentration by product
WITH prod_rev AS (
    SELECT
        p.product_name,
        p.category,
        ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS revenue
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status IN ('Completed', 'Shipped')
    GROUP BY p.product_id, p.product_name, p.category
),
pareto AS (
    SELECT
        *,
        SUM(revenue) OVER () AS total_rev,
        SUM(revenue) OVER (ORDER BY revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_rev
    FROM prod_rev
)
SELECT
    product_name,
    category,
    revenue,
    ROUND(revenue / total_rev * 100.0, 2) AS share_pct,
    ROUND(running_rev / total_rev * 100.0, 2) AS cumulative_share_pct
FROM pareto
ORDER BY revenue DESC;

-- Q2: Market basket co-purchase pairs inside the same order (SQL self-join)
SELECT
    p1.product_name AS item_a,
    p2.product_name AS item_b,
    COUNT(DISTINCT oi1.order_id) AS co_occurrence_orders
FROM order_items oi1
JOIN order_items oi2
    ON oi1.order_id = oi2.order_id
    AND oi1.product_id < oi2.product_id
JOIN products p1 ON oi1.product_id = p1.product_id
JOIN products p2 ON oi2.product_id = p2.product_id
GROUP BY p1.product_name, p2.product_name
HAVING COUNT(DISTINCT oi1.order_id) >= 5
ORDER BY co_occurrence_orders DESC
LIMIT 12;

-- Q3: Recursive CTE generating 2025 monthly spine to detect zero-order gaps safely
WITH RECURSIVE months(m) AS (
    SELECT date('2025-01-01')
    UNION ALL
    SELECT date(m, '+1 month')
    FROM months
    WHERE m < date('2025-12-01')
),
order_counts AS (
    SELECT strftime('%Y-%m', order_date) AS ym, COUNT(*) AS cnt
    FROM orders
    WHERE order_date >= '2025-01-01'
    GROUP BY ym
)
SELECT
    strftime('%Y-%m', months.m) AS month,
    COALESCE(order_counts.cnt, 0) AS orders_placed
FROM months
LEFT JOIN order_counts ON strftime('%Y-%m', months.m) = order_counts.ym
ORDER BY month;
