-- BUSINESS CASE STUDY 5: E-COMMERCE FUNNEL, AOV & PAYMENT ANALYSIS

-- 1. Channel Performance: Order Share, AOV, Completion Rate
SELECT
    o.channel,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(COUNT(DISTINCT o.order_id) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS order_share_pct,
    ROUND(SUM(CASE WHEN o.status IN ('Completed', 'Shipped') THEN 1.0 ELSE 0.0 END) / COUNT(*) * 100.0, 2) AS fulfillment_rate_pct,
    ROUND(COALESCE(AVG(p.amount), 0.0), 2) AS avg_payment_value
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY o.channel
ORDER BY total_orders DESC;

-- 2. Payment Method Mix & Total Collected
SELECT
    payment_method,
    COUNT(*) AS payment_count,
    ROUND(SUM(amount), 2) AS total_collected,
    ROUND(AVG(amount), 2) AS avg_ticket_size,
    ROUND(SUM(amount) * 100.0 / (SELECT SUM(amount) FROM payments), 2) AS revenue_share_pct
FROM payments
GROUP BY payment_method
ORDER BY total_collected DESC;
