-- ============================================================
-- kpi_regional_sales.sql
-- Regional and customer demographic KPIs
-- ============================================================

USE DATABASE ECOMMERCE_DWH;
USE SCHEMA PRODUCTION;

-- Sales by region and state
CREATE OR REPLACE VIEW VW_REGIONAL_SALES AS
SELECT
    c.region,
    c.state,
    c.city,
    COUNT(DISTINCT o.order_id)      AS total_orders,
    COUNT(DISTINCT o.customer_id)   AS unique_customers,
    SUM(o.total_order_value)        AS total_revenue,
    AVG(o.total_order_value)        AS avg_order_value
FROM FACT_ORDERS o
JOIN DIM_CUSTOMERS c ON o.customer_id = c.customer_id
WHERE o.status != 'Cancelled'
GROUP BY 1, 2, 3
ORDER BY total_revenue DESC;

-- Customer segmentation by purchase behaviour
CREATE OR REPLACE VIEW VW_CUSTOMER_SEGMENTS AS
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.region,
    c.age,
    c.gender,
    COUNT(o.order_id)               AS total_orders,
    SUM(o.total_order_value)        AS lifetime_value,
    AVG(o.total_order_value)        AS avg_order_value,
    MAX(o.order_date)               AS last_order_date,
    DATEDIFF('DAY', MAX(o.order_date), CURRENT_DATE()) AS days_since_last_order,
    CASE
        WHEN SUM(o.total_order_value) >= 50000 THEN 'Platinum'
        WHEN SUM(o.total_order_value) >= 20000 THEN 'Gold'
        WHEN SUM(o.total_order_value) >= 5000  THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier
FROM DIM_CUSTOMERS c
LEFT JOIN FACT_ORDERS o ON c.customer_id = o.customer_id AND o.status != 'Cancelled'
GROUP BY 1, 2, 3, 4, 5
ORDER BY lifetime_value DESC;

-- Age group analysis
CREATE OR REPLACE VIEW VW_AGE_GROUP_ANALYSIS AS
SELECT
    CASE
        WHEN c.age BETWEEN 18 AND 25 THEN '18-25'
        WHEN c.age BETWEEN 26 AND 35 THEN '26-35'
        WHEN c.age BETWEEN 36 AND 45 THEN '36-45'
        WHEN c.age BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END AS age_group,
    COUNT(DISTINCT c.customer_id)   AS customers,
    COUNT(DISTINCT o.order_id)      AS total_orders,
    SUM(o.total_order_value)        AS total_revenue,
    AVG(o.total_order_value)        AS avg_order_value
FROM DIM_CUSTOMERS c
JOIN FACT_ORDERS o ON c.customer_id = o.customer_id
WHERE o.status != 'Cancelled'
GROUP BY 1
ORDER BY total_revenue DESC;
