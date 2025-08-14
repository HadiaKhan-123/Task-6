# Task 6: Sales Trend Analysis Using Aggregations

**Goal:** Analyze monthly revenue and order volume from an `orders` table.

## Files
- `online_sales.db` — SQLite database with a demo `orders` table.
- `sales_trend.sql` — Portable SQL with PostgreSQL, MySQL, and SQLite variants.
- `monthly_sales_summary.csv` — Output of the monthly aggregation (from SQLite demo).

## How to run (SQLite)
1. Open a terminal in this folder.
2. Start SQLite shell:
   ```bash
   sqlite3 online_sales.db
   ```
3. Paste the **SQLite** section from `sales_trend.sql` to get monthly revenue and order volume.

To export the results to CSV inside sqlite3:
```sql
.mode csv
.headers on
.output monthly_sales_summary.csv
-- paste the SELECT for SQLite here
.output stdout
```

## Notes on Aggregations
- Group by month/year using date truncation functions per dialect.
- Monthly revenue uses `SUM(amount)`. Order volume uses `COUNT(DISTINCT order_id)`.
- Handle NULLs with `COALESCE(amount, 0)` if needed.
- Sort results with `ORDER BY month_start`.

## Top 3 months by revenue
Use the provided "Top 3 months" query per dialect.

---

*This repo is ready to upload to GitHub along with your task submission form.*
