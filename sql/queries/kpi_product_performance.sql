-- ============================================================
-- kpi_product_performance.sql
-- Product-level KPIs
-- ============================================================

USE DATABASE ECOMMERCE_DWH;
USE SCHEMA PRODUCTION;

-- Top products by revenue
CREATE OR REPLACE VIEW VW_TOP_PRODUCTS AS
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    p.brand,
    SUM(oi.quantity)                AS total_units_sold,
    SUM(oi.total_amount)            AS total_revenue,
    SUM(oi.profit)                  AS total_profit,
    ROUND(SUM(oi.profit) / NULLIF(SUM(oi.total_amount), 0) * 100, 2) AS profit_margin_pct,
    COUNT(DISTINCT oi.order_id)     AS order_count
FROM FACT_ORDER_ITEMS oi
JOIN DIM_PRODUCTS p ON oi.product_id = p.product_id
GROUP BY 1, 2, 3, 4, 5
ORDER BY total_revenue DESC;

-- Category performance summary
CREATE OR REPLACE VIEW VW_CATEGORY_PERFORMANCE AS
SELECT
    p.category,
    p.sub_category,
    SUM(oi.quantity)            AS units_sold,
    SUM(oi.total_amount)        AS revenue,
    SUM(oi.profit)              AS profit,
    COUNT(DISTINCT oi.order_id) AS orders,
    ROUND(AVG(oi.discount) * 100, 2) AS avg_discount_pct
FROM FACT_ORDER_ITEMS oi
JOIN DIM_PRODUCTS p ON oi.product_id = p.product_id
GROUP BY 1, 2
ORDER BY revenue DESC;

-- Low stock alert (inventory)
CREATE OR REPLACE VIEW VW_LOW_STOCK_ALERT AS
SELECT
    i.product_id,
    p.product_name,
    p.category,
    i.warehouse_id,
    i.stock_qty,
    i.reorder_level,
    (i.reorder_level - i.stock_qty) AS units_to_reorder
FROM FACT_INVENTORY i
JOIN DIM_PRODUCTS p ON i.product_id = p.product_id
WHERE i.stock_qty <= i.reorder_level
ORDER BY units_to_reorder DESC;
