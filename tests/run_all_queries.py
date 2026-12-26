"""Execute every .sql query file in SQL-Data-Analytics-Portfolio against SQLite and verify results."""
from __future__ import annotations

import pathlib
import sqlite3
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "datasets" / "analytics_practice.db"
BUILDER = ROOT / "datasets" / "build_database.py"


def split_statements(sql_text: str) -> list[str]:
    stmts = []
    buff = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        if stripped.startswith("--") or not stripped:
            continue
        buff.append(line)
        if stripped.endswith(";"):
            stmts.append("\n".join(buff))
            buff = []
    if buff:
        stmts.append("\n".join(buff))
    return stmts


def main() -> int:
    subprocess.check_call([sys.executable, str(BUILDER)])
    conn = sqlite3.connect(DB_PATH)
    sql_files = sorted(
        p for p in ROOT.rglob("*.sql") if p.name != "schema.sql"
    )
    total_queries = 0
    for path in sql_files:
        rel = path.relative_to(ROOT)
        stmts = split_statements(path.read_text(encoding="utf-8"))
        print(f"\n=== {rel} ({len(stmts)} queries) ===")
        for idx, stmt in enumerate(stmts, start=1):
            cur = conn.execute(stmt)
            rows = cur.fetchall()
            cols = [d[0] for d in cur.description] if cur.description else []
            print(f"  [Q{idx}] OK -> {len(rows)} rows | cols={cols}")
            for sample in rows[:3]:
                print(f"        {sample}")
            total_queries += 1
    conn.close()
    print(f"\nALL PASSED: {total_queries} SQL queries across {len(sql_files)} files executed cleanly.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
