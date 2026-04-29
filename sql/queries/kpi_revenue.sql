-- ============================================================
-- kpi_revenue.sql
-- Revenue KPIs for Power BI dashboards
-- ============================================================

USE DATABASE ECOMMERCE_DWH;
USE SCHEMA PRODUCTION;

-- Monthly revenue trend
CREATE OR REPLACE VIEW VW_MONTHLY_REVENUE AS
SELECT
    DATE_TRUNC('MONTH', order_date)     AS month,
    COUNT(DISTINCT order_id)            AS total_orders,
    SUM(total_order_value)              AS total_revenue,
    AVG(total_order_value)              AS avg_order_value,
    LAG(SUM(total_order_value)) OVER (ORDER BY DATE_TRUNC('MONTH', order_date)) AS prev_month_revenue,
    ROUND(
        (SUM(total_order_value) - LAG(SUM(total_order_value)) OVER (ORDER BY DATE_TRUNC('MONTH', order_date)))
        / NULLIF(LAG(SUM(total_order_value)) OVER (ORDER BY DATE_TRUNC('MONTH', order_date)), 0) * 100,
    2) AS mom_growth_pct
FROM FACT_ORDERS
WHERE status != 'Cancelled'
GROUP BY 1
ORDER BY 1;

-- Quarterly revenue summary
CREATE OR REPLACE VIEW VW_QUARTERLY_REVENUE AS
SELECT
    YEAR(order_date)                        AS year,
    QUARTER(order_date)                     AS quarter,
    CONCAT('Q', QUARTER(order_date), '-', YEAR(order_date)) AS quarter_label,
    SUM(total_order_value)                  AS total_revenue,
    COUNT(DISTINCT order_id)                AS total_orders,
    COUNT(DISTINCT customer_id)             AS unique_customers
FROM FACT_ORDERS
WHERE status != 'Cancelled'
GROUP BY 1, 2, 3
ORDER BY 1, 2;

-- Revenue by shipping mode
CREATE OR REPLACE VIEW VW_REVENUE_BY_SHIP_MODE AS
SELECT
    ship_mode,
    COUNT(order_id)         AS total_orders,
    SUM(total_order_value)  AS total_revenue,
    AVG(total_order_value)  AS avg_order_value,
    AVG(DATEDIFF('DAY', order_date, ship_date)) AS avg_delivery_days
FROM FACT_ORDERS
WHERE status = 'Delivered'
GROUP BY ship_mode
ORDER BY total_revenue DESC;
