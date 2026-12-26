-- BUSINESS CASE STUDY 3: EMPLOYEE & HR ANALYTICS
-- Question: Which departments show the highest attrition and compensation variance?

-- 1. Department Headcount, Average Salary, Rating, and Attrition Rate
SELECT
    d.dept_name,
    d.location,
    COUNT(e.emp_id) AS headcount,
    SUM(e.attrition) AS attrition_count,
    ROUND(AVG(e.attrition) * 100.0, 2) AS attrition_rate_pct,
    ROUND(AVG(e.salary), 2) AS avg_salary,
    ROUND(AVG(e.performance_rating), 2) AS avg_performance_rating
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name, d.location
ORDER BY attrition_rate_pct DESC, avg_salary DESC;

-- 2. Attrition Rate by Performance Rating Band
SELECT
    CASE
        WHEN performance_rating < 3.5 THEN 'Low (<3.5)'
        WHEN performance_rating < 4.2 THEN 'Solid (3.5-4.2)'
        ELSE 'High (4.2+)'
    END AS performance_band,
    COUNT(*) AS employees,
    SUM(attrition) AS left_company,
    ROUND(AVG(attrition) * 100.0, 2) AS attrition_rate_pct
FROM employees
GROUP BY performance_band
ORDER BY attrition_rate_pct DESC;
