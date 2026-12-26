-- WINDOW FUNCTIONS: RANK, DENSE_RANK, LAG, Running Totals, Moving Average, NTILE

-- Q1: Monthly revenue with MoM growth (LAG) and running cumulative total
WITH monthly AS (
    SELECT
        strftime('%Y-%m', o.order_date) AS ym,
        ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status IN ('Completed', 'Shipped')
    GROUP BY ym
)
SELECT
    ym,
    revenue,
    LAG(revenue) OVER (ORDER BY ym) AS prev_month_revenue,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY ym)) / LAG(revenue) OVER (ORDER BY ym) * 100.0, 2) AS mom_growth_pct,
    ROUND(AVG(revenue) OVER (ORDER BY ym ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS rolling_3m_avg,
    ROUND(SUM(revenue) OVER (ORDER BY ym), 2) AS cumulative_revenue
FROM monthly
ORDER BY ym;

-- Q2: Department salary rank using DENSE_RANK
SELECT
    d.dept_name,
    e.full_name,
    e.role_title,
    e.salary,
    DENSE_RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS dept_salary_rank
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name, dept_salary_rank;

-- Q3: Customer spend quartiles using NTILE(4)
WITH cust_spend AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.segment,
        ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS total_spend
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status IN ('Completed', 'Shipped')
    GROUP BY c.customer_id, c.customer_name, c.segment
),
quartiled AS (
    SELECT
        total_spend,
        NTILE(4) OVER (ORDER BY total_spend DESC) AS spend_quartile
    FROM cust_spend
)
SELECT
    spend_quartile,
    COUNT(*) AS customer_count,
    ROUND(MIN(total_spend), 2) AS min_spend,
    ROUND(MAX(total_spend), 2) AS max_spend,
    ROUND(AVG(total_spend), 2) AS avg_spend
FROM quartiled
GROUP BY spend_quartile
ORDER BY spend_quartile;
