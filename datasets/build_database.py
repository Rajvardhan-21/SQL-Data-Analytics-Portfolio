"""Build the reproducible SQLite practice database for SQL-Data-Analytics-Portfolio.

NOTE: All records generated here are deterministic, fictional educational sample data
(random.seed(42)) created strictly to practice and validate SQL queries locally.
They do NOT represent real companies, customers, employees, or financial performance.
"""
from __future__ import annotations

import datetime
import pathlib
import random
import sqlite3

HERE = pathlib.Path(__file__).resolve().parent
SCHEMA_PATH = HERE / "schema.sql"
DB_PATH = HERE / "analytics_practice.db"


def main() -> None:
    rng = random.Random(42)
    if DB_PATH.exists():
        DB_PATH.unlink()

    conn = sqlite3.connect(DB_PATH)
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))

    departments = [
        (1, "Engineering", "Mumbai", 1800000.0),
        (2, "Analytics", "Mumbai", 950000.0),
        (3, "Sales", "Delhi", 1300000.0),
        (4, "Marketing", "Bengaluru", 850000.0),
        (5, "Finance", "Mumbai", 700000.0),
        (6, "Operations", "Pune", 1100000.0),
    ]
    conn.executemany("INSERT INTO departments VALUES (?, ?, ?, ?)", departments)

    roles_by_dept = {
        1: [("Engineering Manager", 145000), ("Senior Engineer", 112000), ("Data Engineer", 96000), ("Software Engineer", 82000)],
        2: [("Analytics Lead", 128000), ("Data Scientist", 104000), ("Data Analyst", 76000), ("BI Analyst", 72000)],
        3: [("Sales Director", 132000), ("Account Executive", 84000), ("Sales Rep", 58000)],
        4: [("Marketing Head", 118000), ("Growth Analyst", 78000), ("Content Specialist", 56000)],
        5: [("Finance Manager", 120000), ("FP&A Analyst", 80000), ("Accountant", 62000)],
        6: [("Ops Manager", 105000), ("Supply Analyst", 74000), ("Ops Coordinator", 52000)],
    }
    first_names = ["Aarav", "Vivaan", "Aditya", "Rohan", "Kabir", "Ishaan", "Ananya", "Diya", "Meera", "Priya", "Sneha", "Kavya", "Vikram", "Neha", "Siddharth", "Tanvi"]
    last_names = ["Sharma", "Patel", "Nair", "Desai", "Kulkarni", "Mehta", "Joshi", "Verma", "Rao", "Iyer", "Gupta", "Singh"]

    employees = []
    emp_id = 1
    for dept_id, role_list in roles_by_dept.items():
        mgr_id = emp_id
        for idx in range(6):
            role_title, base_sal = role_list[0] if idx == 0 else rng.choice(role_list[1:])
            manager_id = None if idx == 0 else mgr_id
            hire_date = datetime.date(2020, 1, 1) + datetime.timedelta(days=rng.randint(0, 1900))
            salary = round(base_sal * rng.uniform(0.9, 1.15), 2)
            rating = round(rng.uniform(2.8, 4.9), 2)
            attrition = 1 if (rating < 3.4 and rng.random() < 0.45) or rng.random() < 0.1 else 0
            if idx == 0:
                attrition = 0
            name = f"{rng.choice(first_names)} {rng.choice(last_names)}"
            employees.append((emp_id, name, dept_id, manager_id, role_title, hire_date.isoformat(), salary, rating, attrition))
            emp_id += 1
    conn.executemany("INSERT INTO employees VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)", employees)

    cities = [
        ("Mumbai", "West"), ("Pune", "West"), ("Ahmedabad", "West"),
        ("Delhi", "North"), ("Jaipur", "North"), ("Chandigarh", "North"),
        ("Bengaluru", "South"), ("Hyderabad", "South"), ("Chennai", "South"),
        ("Kolkata", "East"),
    ]
    segments = ["Consumer", "Corporate", "SMB"]
    customers = []
    for cid in range(1, 121):
        city, region = rng.choice(cities)
        signup = datetime.date(2023, 1, 1) + datetime.timedelta(days=rng.randint(0, 900))
        customers.append((cid, f"Customer_{cid:03d}", rng.choices(segments, weights=[55, 25, 20])[0], city, region, signup.isoformat()))
    conn.executemany("INSERT INTO customers VALUES (?, ?, ?, ?, ?, ?)", customers)

    products = [
        (1, "Analytics Pro Seat", "Software", 18.0, 79.0),
        (2, "BI Dashboard Pack", "Software", 12.0, 49.0),
        (3, "SQL Query Studio", "Software", 10.0, 39.0),
        (4, "Cloud Storage 1TB", "Cloud", 22.0, 65.0),
        (5, "ETL Connector Hub", "Cloud", 30.0, 95.0),
        (6, "API Compute Unit", "Cloud", 15.0, 55.0),
        (7, "Mechanical Keyboard", "Hardware", 42.0, 89.0),
        (8, "Ultrawide Monitor", "Hardware", 190.0, 349.0),
        (9, "Ergonomic Mouse", "Hardware", 18.0, 45.0),
        (10, "Noise-Cancel Headset", "Hardware", 68.0, 149.0),
        (11, "Onboarding Workshop", "Services", 120.0, 400.0),
        (12, "Data Audit Sprint", "Services", 250.0, 750.0),
    ]
    conn.executemany("INSERT INTO products VALUES (?, ?, ?, ?, ?)", products)
    price_map = {p[0]: p[4] for p in products}

    orders = []
    order_items = []
    payments = []
    oid = 1
    oiid = 1
    pid = 1
    start = datetime.date(2024, 1, 1)
    for _ in range(420):
        cust = rng.choice(customers)
        signup_dt = datetime.date.fromisoformat(cust[5])
        earliest = max(start, signup_dt)
        latest = datetime.date(2025, 12, 31)
        if earliest > latest:
            earliest = latest
        odate = earliest + datetime.timedelta(days=rng.randint(0, (latest - earliest).days))
        status = rng.choices(["Completed", "Completed", "Completed", "Shipped", "Returned", "Cancelled"], weights=[55, 15, 10, 8, 7, 5])[0]
        channel = rng.choices(["Web", "Mobile App", "Partner", "Direct Sales"], weights=[45, 25, 15, 15])[0]
        orders.append((oid, cust[0], odate.isoformat(), status, channel))

        n_items = rng.choices([1, 2, 3], weights=[55, 32, 13])[0]
        chosen = rng.sample([p[0] for p in products], k=n_items)
        order_total = 0.0
        for prod_id in chosen:
            qty = rng.choices([1, 2, 3, 4], weights=[50, 28, 14, 8])[0]
            disc = rng.choices([0.0, 0.05, 0.10, 0.15, 0.25], weights=[50, 20, 15, 10, 5])[0]
            up = price_map[prod_id]
            order_items.append((oiid, oid, prod_id, qty, disc, up))
            order_total += qty * up * (1.0 - disc)
            oiid += 1

        if status not in ("Cancelled",):
            method = rng.choices(["UPI", "Credit Card", "Net Banking", "Invoice"], weights=[35, 35, 15, 15])[0]
            pay_date = odate + datetime.timedelta(days=rng.randint(0, 3))
            payments.append((pid, oid, pay_date.isoformat(), method, round(order_total, 2)))
            pid += 1
        oid += 1

    conn.executemany("INSERT INTO orders VALUES (?, ?, ?, ?, ?)", orders)
    conn.executemany("INSERT INTO order_items VALUES (?, ?, ?, ?, ?, ?)", order_items)
    conn.executemany("INSERT INTO payments VALUES (?, ?, ?, ?, ?)", payments)

    ledger = []
    eid = 1
    for year in (2024, 2025):
        for month in range(1, 13):
            dt = datetime.date(year, month, 1).isoformat()
            for dept_id, *_ in departments:
                base_rev = 120000 if dept_id == 3 else (45000 if dept_id in (1, 2) else 25000)
                budget_rev = round(base_rev * rng.uniform(0.95, 1.1), 2)
                actual_rev = round(budget_rev * rng.uniform(0.85, 1.18), 2)
                ledger.append((eid, dt, dept_id, "Revenue", actual_rev, budget_rev))
                eid += 1

                budget_cogs = round(budget_rev * rng.uniform(0.32, 0.42), 2)
                actual_cogs = round(actual_rev * rng.uniform(0.30, 0.45), 2)
                ledger.append((eid, dt, dept_id, "COGS", actual_cogs, budget_cogs))
                eid += 1

                budget_opex = round(rng.uniform(22000, 62000), 2)
                actual_opex = round(budget_opex * rng.uniform(0.88, 1.16), 2)
                ledger.append((eid, dt, dept_id, "OpEx", actual_opex, budget_opex))
                eid += 1

    conn.executemany("INSERT INTO financial_ledger VALUES (?, ?, ?, ?, ?, ?)", ledger)
    conn.commit()

    print(f"Created {DB_PATH.name}:")
    for tbl in ["departments", "employees", "customers", "products", "orders", "order_items", "payments", "financial_ledger"]:
        cnt = conn.execute(f"SELECT COUNT(*) FROM {tbl}").fetchone()[0]
        print(f"  {tbl}: {cnt} rows")
    conn.close()


if __name__ == "__main__":
    main()
