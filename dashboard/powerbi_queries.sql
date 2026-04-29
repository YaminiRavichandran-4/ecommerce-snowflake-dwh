-- ============================================================
-- powerbi_queries.sql
-- SQL views used as data sources in Power BI
-- Connect Power BI to Snowflake using the native connector
-- and point each report page to the corresponding view
-- ============================================================

USE DATABASE ECOMMERCE_DWH;
USE SCHEMA PRODUCTION;

-- -------------------------------------------------------
-- VIEW 1: Full Sales Summary (main fact table join)
-- -------------------------------------------------------
CREATE OR REPLACE VIEW VW_SALES_SUMMARY AS
SELECT
    o.order_id,
    o.order_date,
    YEAR(o.order_date)                          AS year,
    MONTHNAME(o.order_date)                     AS month_name,
    MONTH(o.order_date)                         AS month_num,
    QUARTER(o.order_date)                       AS quarter,
    o.ship_mode,
    o.status,
    c.customer_id,
    c.first_name || ' ' || c.last_name          AS customer_name,
    c.region,
    c.state,
    c.city,
    c.age,
    c.gender,
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    p.brand,
    oi.quantity,
    oi.unit_price,
    oi.discount,
    oi.total_amount,
    oi.profit
FROM FACT_ORDER_ITEMS oi
JOIN FACT_ORDERS     o  ON oi.order_id   = o.order_id
JOIN DIM_CUSTOMERS   c  ON o.customer_id = c.customer_id
JOIN DIM_PRODUCTS    p  ON oi.product_id = p.product_id
WHERE o.status != 'Cancelled';

-- -------------------------------------------------------
-- VIEW 2: Inventory Status for Power BI
-- -------------------------------------------------------
CREATE OR REPLACE VIEW VW_INVENTORY_STATUS AS
SELECT
    i.inventory_id,
    i.warehouse_id,
    i.stock_qty,
    i.reorder_level,
    i.last_updated,
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    p.brand,
    CASE
        WHEN i.stock_qty = 0                THEN 'Out of Stock'
        WHEN i.stock_qty <= i.reorder_level THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status
FROM FACT_INVENTORY i
JOIN DIM_PRODUCTS p ON i.product_id = p.product_id;

-- -------------------------------------------------------
-- Power BI Connection Guide
-- -------------------------------------------------------
-- 1. Open Power BI Desktop
-- 2. Get Data → Snowflake
-- 3. Server:   <your-account>.snowflakecomputing.com
-- 4. Warehouse: ECOMMERCE_WH
-- 5. Database:  ECOMMERCE_DWH
-- 6. Import the views above as separate tables
-- 7. Build relationships in the Model view:
--      VW_SALES_SUMMARY.product_id ↔ DIM_PRODUCTS.product_id
--      VW_SALES_SUMMARY.customer_id ↔ DIM_CUSTOMERS.customer_id
--      VW_SALES_SUMMARY.order_date ↔ DIM_DATE.full_date
