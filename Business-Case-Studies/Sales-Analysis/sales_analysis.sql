-- BUSINESS CASE STUDY 1: SALES ANALYSIS
-- Question: Which regions, segments, and discount tiers drive net revenue and gross profit?

-- 1. Revenue, COGS, Gross Profit, and Margin by Region
SELECT
    c.region,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS net_revenue,
    ROUND(SUM(oi.quantity * p.unit_cost), 2) AS total_cogs,
    ROUND(SUM(oi.quantity * (oi.unit_price * (1.0 - oi.discount_pct) - p.unit_cost)), 2) AS gross_profit,
    ROUND(
        SUM(oi.quantity * (oi.unit_price * (1.0 - oi.discount_pct) - p.unit_cost))
        / SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)) * 100.0,
        2
    ) AS gross_margin_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status IN ('Completed', 'Shipped')
GROUP BY c.region
ORDER BY net_revenue DESC;

-- 2. Discount Impact on Profitability
SELECT
    CASE
        WHEN oi.discount_pct = 0 THEN '0% (Full Price)'
        WHEN oi.discount_pct <= 0.10 THEN '5%-10% (Light)'
        ELSE '15%-25% (Heavy)'
    END AS discount_tier,
    COUNT(*) AS line_items,
    ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS net_revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price * (1.0 - oi.discount_pct) - p.unit_cost)), 2) AS gross_profit,
    ROUND(
        SUM(oi.quantity * (oi.unit_price * (1.0 - oi.discount_pct) - p.unit_cost))
        / SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)) * 100.0,
        2
    ) AS gross_margin_pct
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status IN ('Completed', 'Shipped')
GROUP BY discount_tier
ORDER BY gross_margin_pct DESC;
