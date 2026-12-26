# SQL Data Analytics Portfolio

**Practical, reproducible SQL queries and business case studies spanning Basic SQL through Window Functions, Recursive CTEs, RFM Customer Segmentation, Financial P&L Variance, and Market Basket Analysis.**

All **30 SQL queries across 12 `.sql` files** are executed and verified locally against SQLite (`3.50.4`) via `tests/run_all_queries.py` and validated automatically via GitHub Actions CI.

---

## Dataset Transparency Notice

The included `datasets/build_database.py` script generates a **deterministic, fictional educational SQLite database** (`random.seed(42)`) so every query in this repository runs offline in seconds with zero credentials or third-party data redistribution. These records do **not** represent real company, customer, employee, or financial data. See [`datasets/README.md`](./datasets/README.md).

| Table | Rows | Purpose |
| :--- | :-: | :--- |
| `departments` | 6 | Organizational units & budgets |
| `employees` | 36 | Hierarchy (`manager_id`), salary, rating, attrition |
| `customers` | 120 | Segment, city, region, signup date |
| `products` | 12 | Category, unit cost, unit price |
| `orders` | 420 | Order status, sales channel, order date |
| `order_items` | 665 | Quantity, discount %, unit price |
| `payments` | 403 | Payment method & reconciled amounts |
| `financial_ledger` | 432 | Monthly 2024–2025 Actual vs. Budget (Revenue, COGS, OpEx) |

---

## Repository Structure

```text
SQL-Data-Analytics-Portfolio/
├── README.md
├── LICENSE
├── .gitignore
├── .github/workflows/ci.yml
├── datasets/
│   ├── README.md
│   ├── schema.sql
│   └── build_database.py
├── Basic-SQL/queries.sql                 # GROUP BY, CASE WHEN, margins, shares
├── Intermediate-SQL/queries.sql          # HAVING, monthly bucketing, conditional agg
├── Joins/queries.sql                     # LEFT anti-join, self-join, payment reconciliation
├── Subqueries/queries.sql                # Correlated, scalar, EXISTS
├── CTEs/queries.sql                      # Multi-step pipelines, cohort repeat rates
├── Window-Functions/queries.sql          # LAG, MoM growth, rolling avg, DENSE_RANK, NTILE
├── Advanced-SQL/queries.sql              # Pareto 80/20, co-purchase pairs, recursive date spine
├── Business-Case-Studies/
│   ├── Sales-Analysis/sales_analysis.sql
│   ├── Customer-Segmentation/customer_segmentation.sql
│   ├── Employee-Analytics/employee_analytics.sql
│   ├── Financial-Analysis/financial_analysis.sql
│   └── E-commerce-Analysis/ecommerce_analysis.sql
└── tests/run_all_queries.py
```

---

## Verified Sample Findings (from Actual SQLite Execution)

*Numbers below are reproduced directly from running `python tests/run_all_queries.py` on the seeded educational database:*

- **Pareto Revenue Concentration (`Advanced-SQL/queries.sql`):** Just 3 of 12 products drive **71.81%** of completed/shipped net revenue — `Data Audit Sprint` (`$70,462.50`, 36.26%), `Onboarding Workshop` (`$44,900.00`, 23.10%), and `Ultrawide Monitor` (`$24,185.70`, 12.45%).
- **Discount Erosion (`Sales-Analysis`):** Full-price line items achieve **65.01%** gross margin vs. **60.27%** for light discounts (5–10%) and **57.54%** for heavy discounts (15–25%).
- **RFM Customer Segmentation (`Customer-Segmentation`):** `Loyal Customers` (40 customers, `$105,764.80`) and `Champions` (18 customers, `$44,680.55`) generate the majority of revenue; `Needs Attention` accounts for 31 customers averaging `$688.12`.
- **Attrition vs. Performance (`Employee-Analytics`):** Low-rating band (`<3.5`) shows **37.50%** attrition (`3/8`), compared with **16.67%** (`2/12`) for Solid (`3.5–4.2`) and **6.25%** (`1/16`) for High (`4.2+`). *(Note: small synthetic sample, illustrative pattern.)*
- **E-commerce Payments (`E-commerce-Analysis`):** `UPI` (`36.43%` share, `$77,319.80`) and `Credit Card` (`34.10%` share, `$72,387.70`) together account for **70.53%** of total collected revenue; `Web` leads channel volume (`45.48%` of orders, `93.19%` fulfillment).
- **Financial Variance (`Financial-Analysis`):** 2024 actual revenue beat budget by **+1.79%** (`+$62,796.83`), while COGS exceeded budget by **+5.94%** (`+$74,666.92`).

---

## How to Run Locally

```bash
git clone https://github.com/Rajvardhan-21/SQL-Data-Analytics-Portfolio.git
cd SQL-Data-Analytics-Portfolio
python tests/run_all_queries.py
```

Requires **Python 3.9+** only (uses built-in `sqlite3`, zero external packages).

---

## Author & License

**Rajvardhan Yadav** · B.Sc. Data Science Student, VSIT Mumbai  
[GitHub](https://github.com/Rajvardhan-21) · [LinkedIn](https://www.linkedin.com/in/rajvardhan-yadav-496926370/) · [Portfolio](https://rajvardhan-phi.vercel.app/)  
Licensed under the [MIT License](./LICENSE).
