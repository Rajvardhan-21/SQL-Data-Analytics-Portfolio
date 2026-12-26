# Datasets Attribution & Transparency

The SQLite database built by `build_database.py` (`analytics_practice.db`) contains **deterministic synthetic educational data** (`random.seed(42)`). It was designed purely to make every SQL query in this repository **100% reproducible, self-contained, and runnable offline** with Python's built-in `sqlite3` module — zero external credentials or downloads required.

- These records do **not** represent any real company, customer, employee, or financial performance.
- All outputs cited in case studies are produced by actually executing the `.sql` files via `python tests/run_all_queries.py`.
- For production/resume extensions, the same query patterns transfer directly to public datasets such as **Sample Superstore**, **Olist Brazilian E-Commerce**, and **IBM HR Attrition** on PostgreSQL, MySQL, BigQuery, or SQLite.
