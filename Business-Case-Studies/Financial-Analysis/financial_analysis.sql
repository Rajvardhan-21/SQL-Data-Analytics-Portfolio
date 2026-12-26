-- BUSINESS CASE STUDY 4: FINANCIAL ANALYSIS (Actual vs Budget P&L)

-- 1. Annual P&L Summary (2024 vs 2025)
SELECT
    strftime('%Y', entry_date) AS fiscal_year,
    account_type,
    ROUND(SUM(actual_amount), 2) AS total_actual,
    ROUND(SUM(budget_amount), 2) AS total_budget,
    ROUND(SUM(actual_amount - budget_amount), 2) AS variance_amt,
    ROUND(SUM(actual_amount - budget_amount) / SUM(budget_amount) * 100.0, 2) AS variance_pct
FROM financial_ledger
GROUP BY fiscal_year, account_type
ORDER BY fiscal_year, CASE account_type WHEN 'Revenue' THEN 1 WHEN 'COGS' THEN 2 ELSE 3 END;

-- 2. Department Net Contribution vs Budget (2025)
WITH dept_pl AS (
    SELECT
        d.dept_name,
        SUM(CASE WHEN f.account_type = 'Revenue' THEN f.actual_amount ELSE -f.actual_amount END) AS actual_ebitda,
        SUM(CASE WHEN f.account_type = 'Revenue' THEN f.budget_amount ELSE -f.budget_amount END) AS budget_ebitda
    FROM financial_ledger f
    JOIN departments d ON f.dept_id = d.dept_id
    WHERE strftime('%Y', f.entry_date) = '2025'
    GROUP BY d.dept_name
)
SELECT
    dept_name,
    ROUND(actual_ebitda, 2) AS actual_net_contribution,
    ROUND(budget_ebitda, 2) AS budget_net_contribution,
    ROUND(actual_ebitda - budget_ebitda, 2) AS variance_amt
FROM dept_pl
ORDER BY actual_net_contribution DESC;
