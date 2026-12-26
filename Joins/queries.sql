-- JOINS: INNER, LEFT, Self-Join, Multi-Table Revenue Grain

-- Q1: Customers who have NEVER placed an order (LEFT JOIN + IS NULL)
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    c.city,
    c.signup_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.signup_date;

-- Q2: Self-join — Employees paired with their direct manager & salary ratio
SELECT
    e.full_name AS employee,
    e.role_title,
    m.full_name AS manager,
    d.dept_name,
    e.salary AS employee_salary,
    m.salary AS manager_salary,
    ROUND(e.salary / m.salary, 2) AS emp_to_mgr_ratio
FROM employees e
JOIN employees m ON e.manager_id = m.emp_id
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY emp_to_mgr_ratio DESC
LIMIT 12;

-- Q3: Payment reconciliation — Orders vs Recorded Payments
SELECT
    o.order_id,
    o.status,
    ROUND(SUM(oi.quantity * oi.unit_price * (1.0 - oi.discount_pct)), 2) AS order_net_total,
    ROUND(COALESCE(p.amount, 0.0), 2) AS payment_amount
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY o.order_id, o.status, p.amount
HAVING ABS(order_net_total - payment_amount) > 0.05
LIMIT 15;
