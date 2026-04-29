-- ============================================================
-- 03_snowpipe_streams_tasks.sql
-- Snowpipe for auto-ingest, Streams for CDC, Tasks for scheduling
-- ============================================================

USE DATABASE ECOMMERCE_DWH;
USE WAREHOUSE ECOMMERCE_WH;

-- -------------------------------------------------------
-- SNOWPIPE: Auto-ingest new files from S3 as they arrive
-- -------------------------------------------------------

CREATE OR REPLACE PIPE STAGING.PIPE_CUSTOMERS
    AUTO_INGEST = TRUE
    AS
    COPY INTO STAGING.STG_CUSTOMERS (customer_id, first_name, last_name, email, phone, city, state, region, age, gender, signup_date)
    FROM @STAGING.S3_STAGE/customers/
    FILE_FORMAT = (TYPE = 'CSV' FIELD_OPTIONALLY_ENCLOSED_BY = '"' SKIP_HEADER = 1);

CREATE OR REPLACE PIPE STAGING.PIPE_ORDERS
    AUTO_INGEST = TRUE
    AS
    COPY INTO STAGING.STG_ORDERS (order_id, customer_id, order_date, ship_date, ship_mode, status)
    FROM @STAGING.S3_STAGE/orders/
    FILE_FORMAT = (TYPE = 'CSV' FIELD_OPTIONALLY_ENCLOSED_BY = '"' SKIP_HEADER = 1);

CREATE OR REPLACE PIPE STAGING.PIPE_ORDER_ITEMS
    AUTO_INGEST = TRUE
    AS
    COPY INTO STAGING.STG_ORDER_ITEMS (item_id, order_id, product_id, quantity, unit_price, discount, total_amount)
    FROM @STAGING.S3_STAGE/order_items/
    FILE_FORMAT = (TYPE = 'CSV' FIELD_OPTIONALLY_ENCLOSED_BY = '"' SKIP_HEADER = 1);

-- Check pipe status
-- SELECT SYSTEM$PIPE_STATUS('STAGING.PIPE_CUSTOMERS');


-- -------------------------------------------------------
-- STREAMS: Track incremental changes (CDC) on staging tables
-- -------------------------------------------------------

CREATE OR REPLACE STREAM STAGING.STREAM_CUSTOMERS
    ON TABLE STAGING.STG_CUSTOMERS
    APPEND_ONLY = FALSE;  -- Captures INSERT, UPDATE, DELETE

CREATE OR REPLACE STREAM STAGING.STREAM_ORDERS
    ON TABLE STAGING.STG_ORDERS
    APPEND_ONLY = TRUE;   -- Orders are append-only

CREATE OR REPLACE STREAM STAGING.STREAM_ORDER_ITEMS
    ON TABLE STAGING.STG_ORDER_ITEMS
    APPEND_ONLY = TRUE;


-- -------------------------------------------------------
-- TASKS: Schedule automated incremental loads
-- -------------------------------------------------------

-- Task to merge customers from stream into production
CREATE OR REPLACE TASK STAGING.TASK_LOAD_CUSTOMERS
    WAREHOUSE = ECOMMERCE_WH
    SCHEDULE  = '60 MINUTE'
    WHEN SYSTEM$STREAM_HAS_DATA('STAGING.STREAM_CUSTOMERS')
AS
MERGE INTO PRODUCTION.DIM_CUSTOMERS AS target
USING (
    SELECT
        customer_id,
        TRIM(first_name)    AS first_name,
        TRIM(last_name)     AS last_name,
        LOWER(TRIM(email))  AS email,
        phone,
        city,
        state,
        region,
        age,
        gender,
        TRY_TO_DATE(signup_date, 'YYYY-MM-DD') AS signup_date
    FROM STAGING.STREAM_CUSTOMERS
    WHERE METADATA$ACTION = 'INSERT'
) AS source
ON target.customer_id = source.customer_id
WHEN MATCHED THEN UPDATE SET
    first_name   = source.first_name,
    last_name    = source.last_name,
    email        = source.email,
    phone        = source.phone,
    city         = source.city,
    state        = source.state,
    region       = source.region,
    age          = source.age,
    gender       = source.gender,
    updated_at   = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
    customer_id, first_name, last_name, email, phone,
    city, state, region, age, gender, signup_date
) VALUES (
    source.customer_id, source.first_name, source.last_name, source.email, source.phone,
    source.city, source.state, source.region, source.age, source.gender, source.signup_date
);

-- Task to load orders from stream into production
CREATE OR REPLACE TASK STAGING.TASK_LOAD_ORDERS
    WAREHOUSE = ECOMMERCE_WH
    SCHEDULE  = '60 MINUTE'
    WHEN SYSTEM$STREAM_HAS_DATA('STAGING.STREAM_ORDERS')
AS
INSERT INTO PRODUCTION.FACT_ORDERS (order_id, customer_id, order_date, ship_date, ship_mode, status, total_order_value)
SELECT
    s.order_id,
    s.customer_id,
    TRY_TO_DATE(s.order_date, 'YYYY-MM-DD'),
    TRY_TO_DATE(s.ship_date,  'YYYY-MM-DD'),
    s.ship_mode,
    s.status,
    COALESCE(SUM(i.total_amount), 0)
FROM STAGING.STREAM_ORDERS s
LEFT JOIN STAGING.STG_ORDER_ITEMS i ON s.order_id = i.order_id
WHERE s.METADATA$ACTION = 'INSERT'
  AND NOT EXISTS (SELECT 1 FROM PRODUCTION.FACT_ORDERS t WHERE t.order_id = s.order_id)
GROUP BY s.order_id, s.customer_id, s.order_date, s.ship_date, s.ship_mode, s.status;

-- Activate tasks
ALTER TASK STAGING.TASK_LOAD_CUSTOMERS RESUME;
ALTER TASK STAGING.TASK_LOAD_ORDERS    RESUME;


-- -------------------------------------------------------
-- TIME TRAVEL: Query historical data
-- -------------------------------------------------------

-- Example: See orders table as it was 1 day ago
-- SELECT * FROM PRODUCTION.FACT_ORDERS AT (OFFSET => -86400);

-- Example: Restore accidentally deleted rows
-- INSERT INTO PRODUCTION.FACT_ORDERS
-- SELECT * FROM PRODUCTION.FACT_ORDERS BEFORE (STATEMENT => '<query_id>');
