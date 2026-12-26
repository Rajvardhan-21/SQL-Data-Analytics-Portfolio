-- BASIC SQL: Filtering, Sorting, Aggregation, CASE WHEN

-- Q1: Count customers by segment and region
SELECT segment, region, COUNT(*) AS customer_count
FROM customers
GROUP BY segment, region
ORDER BY segment, customer_count DESC;

-- Q2: List Software and Cloud products ranked by gross margin percentage
SELECT
    product_name,
    category,
    unit_cost,
    unit_price,
    ROUND((unit_price - unit_cost) / unit_price * 100.0, 2) AS gross_margin_pct
FROM products
WHERE category IN ('Software', 'Cloud')
ORDER BY gross_margin_pct DESC;

-- Q3: Classify employees into salary bands using CASE WHEN
SELECT
    CASE
        WHEN salary < 70000 THEN 'Entry (<70k)'
        WHEN salary < 105000 THEN 'Mid (70k-105k)'
        ELSE 'Senior (105k+)'
    END AS salary_band,
    COUNT(*) AS employee_count,
    ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY salary_band
ORDER BY avg_salary;

-- Q4: Order status breakdown and share of total orders
SELECT
    status,
    COUNT(*) AS order_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS pct_of_orders
FROM orders
GROUP BY status
ORDER BY order_count DESC;
