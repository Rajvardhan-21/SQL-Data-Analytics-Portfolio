-- SUBQUERIES: Scalar, Correlated, EXISTS, IN

-- Q1: Employees earning above their own department average (correlated subquery)
SELECT
    e.full_name,
    d.dept_name,
    e.role_title,
    e.salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.dept_id = e.dept_id
)
ORDER BY d.dept_name, e.salary DESC;

-- Q2: Products whose completed revenue exceeds the overall product mean revenue
SELECT
    p.product_name,
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS product_revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status IN ('Completed', 'Shipped')
GROUP BY p.product_id, p.product_name, p.category
HAVING SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)) > (
    SELECT AVG(sub.rev)
    FROM (
        SELECT SUM(oi2.quantity * oi2.unit_price * (1.0 - oi2.discount_pct)) AS rev
        FROM order_items oi2
        JOIN orders o2 ON oi2.order_id = o2.order_id
        WHERE o2.status IN ('Completed', 'Shipped')
        GROUP BY oi2.product_id
    ) sub
)
ORDER BY product_revenue DESC;

-- Q3: Customers who purchased both Software AND Hardware (EXISTS)
SELECT c.customer_id, c.customer_name, c.segment
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.customer_id = c.customer_id AND p.category = 'Software'
)
AND EXISTS (
    SELECT 1 FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.customer_id = c.customer_id AND p.category = 'Hardware'
)
ORDER BY c.customer_id
LIMIT 15;
