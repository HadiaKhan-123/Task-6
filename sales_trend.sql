-- ===============================================
-- Task 6: Sales Trend Analysis Using Aggregations
-- Goal: Analyze monthly revenue and order volume
-- ===============================================

-- ===== PostgreSQL =====
-- Schema assumption: online_sales.orders(order_id, order_date, amount, product_id)
-- Note: CASTs ensure numeric months/years, DATE_TRUNC aligns to first day of month.
-- NULL handling: SUM ignores NULLs; COALESCE(amount,0) is defensive and optional.
-- -----------------------------------------------
-- PostgreSQL: Monthly revenue & order volume
SELECT
  DATE_TRUNC('month', order_date)::date                  AS month_start,
  EXTRACT(YEAR  FROM order_date)::int                   AS year,
  EXTRACT(MONTH FROM order_date)::int                   AS month,
  SUM(COALESCE(amount, 0))                              AS monthly_revenue,
  COUNT(DISTINCT order_id)                              AS order_volume
FROM online_sales.orders
WHERE order_date IS NOT NULL
GROUP BY 1,2,3
ORDER BY 1;

-- Top 3 months by revenue (PostgreSQL)
SELECT *
FROM (
  SELECT
    DATE_TRUNC('month', order_date)::date                AS month_start,
    SUM(COALESCE(amount, 0))                            AS monthly_revenue,
    RANK() OVER (ORDER BY SUM(COALESCE(amount, 0)) DESC) AS rnk
  FROM online_sales.orders
  WHERE order_date IS NOT NULL
  GROUP BY 1
) t
WHERE rnk <= 3
ORDER BY monthly_revenue DESC;


-- ===== MySQL 8.0+ =====
-- Schema assumption: online_sales.orders(order_id, order_date, amount, product_id)
-- DATE_FORMAT aligns to the first day of month string ('YYYY-MM-01').
-- -----------------------------------------------
-- MySQL: Monthly revenue & order volume
SELECT
  DATE_FORMAT(order_date, '%Y-%m-01')                   AS month_start,
  YEAR(order_date)                                      AS year,
  MONTH(order_date)                                     AS month,
  SUM(COALESCE(amount, 0))                              AS monthly_revenue,
  COUNT(DISTINCT order_id)                              AS order_volume
FROM online_sales.orders
WHERE order_date IS NOT NULL
GROUP BY 1,2,3
ORDER BY 1;

-- Top 3 months by revenue (MySQL 8.0+ with window functions)
SELECT month_start, monthly_revenue
FROM (
  SELECT
    DATE_FORMAT(order_date, '%Y-%m-01')                     AS month_start,
    SUM(COALESCE(amount, 0))                                AS monthly_revenue,
    RANK() OVER (ORDER BY SUM(COALESCE(amount, 0)) DESC)    AS rnk
  FROM online_sales.orders
  WHERE order_date IS NOT NULL
  GROUP BY 1
) t
WHERE rnk <= 3
ORDER BY monthly_revenue DESC;


-- ===== SQLite =====
-- Table assumption: orders(order_id, order_date, amount, product_id) in current DB
-- strftime extracts year/month; GROUP BY uses month_start/year/month for stable sort.
-- -----------------------------------------------
-- SQLite: Monthly revenue & order volume
SELECT
  date(strftime('%Y-%m-01', order_date))                AS month_start,
  CAST(strftime('%Y', order_date) AS INTEGER)           AS year,
  CAST(strftime('%m', order_date) AS INTEGER)           AS month,
  SUM(COALESCE(amount, 0))                              AS monthly_revenue,
  COUNT(DISTINCT order_id)                              AS order_volume
FROM orders
WHERE order_date IS NOT NULL
GROUP BY 1,2,3
ORDER BY 1;

-- Top 3 months by revenue (SQLite)
SELECT month_start, monthly_revenue
FROM (
  SELECT
    date(strftime('%Y-%m-01', order_date))              AS month_start,
    SUM(COALESCE(amount, 0))                            AS monthly_revenue
  FROM orders
  WHERE order_date IS NOT NULL
  GROUP BY 1
)
ORDER BY monthly_revenue DESC
LIMIT 3;
