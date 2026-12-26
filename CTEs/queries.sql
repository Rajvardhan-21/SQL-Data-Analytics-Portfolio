-- CTEs: Multi-Step Analytical Pipelines & Cohort Retention

-- Q1: Top 3 products per category by net revenue
WITH product_rev AS (
    SELECT
        p.category,
        p.product_name,
        ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS net_revenue
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status IN ('Completed', 'Shipped')
    GROUP BY p.category, p.product_name
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY category ORDER BY net_revenue DESC) AS rn
    FROM product_rev
)
SELECT category, rn AS rank_in_category, product_name, net_revenue
FROM ranked
WHERE rn <= 3
ORDER BY category, rn;

-- Q2: Repeat customer rate by acquisition quarter
WITH customer_orders AS (
    SELECT
        c.customer_id,
        strftime('%Y', c.signup_date) || '-Q' || ((CAST(strftime('%m', c.signup_date) AS INTEGER) - 1) / 3 + 1) AS signup_quarter,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
        AND o.status IN ('Completed', 'Shipped')
    GROUP BY c.customer_id, signup_quarter
)
SELECT
    signup_quarter,
    COUNT(*) AS cohort_size,
    SUM(CASE WHEN total_orders >= 1 THEN 1 ELSE 0 END) AS activated_customers,
    SUM(CASE WHEN total_orders >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(SUM(CASE WHEN total_orders >= 2 THEN 1.0 ELSE 0.0 END) / COUNT(*) * 100.0, 2) AS repeat_rate_pct
FROM customer_orders
GROUP BY signup_quarter
ORDER BY signup_quarter;
