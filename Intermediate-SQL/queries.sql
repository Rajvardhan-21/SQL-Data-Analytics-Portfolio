-- INTERMEDIATE SQL: GROUP BY, HAVING, Date Bucketing, Conditional Aggregation

-- Q1: Monthly revenue and order count for completed/shipped orders
SELECT
    strftime('%Y-%m', o.order_date) AS year_month,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS net_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status IN ('Completed', 'Shipped')
GROUP BY year_month
ORDER BY year_month;

-- Q2: Categories generating more than $25,000 net revenue (HAVING)
SELECT
    p.category,
    COUNT(DISTINCT o.order_id) AS orders_with_category,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS net_revenue,
    ROUND(AVG(oi.discount_pct) * 100.0, 2) AS avg_discount_pct
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status IN ('Completed', 'Shipped')
GROUP BY p.category
HAVING SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)) > 25000
ORDER BY net_revenue DESC;

-- Q3: Conditional aggregation — Return & Cancellation rate by sales channel
SELECT
    channel,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN status = 'Returned' THEN 1 ELSE 0 END) AS returned_orders,
    SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(SUM(CASE WHEN status IN ('Returned', 'Cancelled') THEN 1.0 ELSE 0.0 END) / COUNT(*) * 100.0, 2) AS issue_rate_pct
FROM orders
GROUP BY channel
ORDER BY issue_rate_pct DESC;
