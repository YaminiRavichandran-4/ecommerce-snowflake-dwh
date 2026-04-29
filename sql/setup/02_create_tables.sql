-- ============================================================
-- 02_create_tables.sql
-- Creates staging and production tables
-- ============================================================

USE DATABASE ECOMMERCE_DWH;

-- -------------------------------------------------------
-- STAGING TABLES (raw data, no constraints)
-- -------------------------------------------------------

USE SCHEMA STAGING;

CREATE OR REPLACE TABLE STG_CUSTOMERS (
    customer_id     STRING,
    first_name      STRING,
    last_name       STRING,
    email           STRING,
    phone           STRING,
    city            STRING,
    state           STRING,
    region          STRING,
    age             INT,
    gender          STRING,
    signup_date     STRING,
    loaded_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE STG_PRODUCTS (
    product_id      STRING,
    product_name    STRING,
    category        STRING,
    sub_category    STRING,
    brand           STRING,
    cost_price      FLOAT,
    selling_price   FLOAT,
    loaded_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE STG_ORDERS (
    order_id        STRING,
    customer_id     STRING,
    order_date      STRING,
    ship_date       STRING,
    ship_mode       STRING,
    status          STRING,
    loaded_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE STG_ORDER_ITEMS (
    item_id         STRING,
    order_id        STRING,
    product_id      STRING,
    quantity        INT,
    unit_price      FLOAT,
    discount        FLOAT,
    total_amount    FLOAT,
    loaded_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE STG_INVENTORY (
    inventory_id    STRING,
    product_id      STRING,
    warehouse_id    STRING,
    stock_qty       INT,
    reorder_level   INT,
    last_updated    STRING,
    loaded_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
);

-- -------------------------------------------------------
-- PRODUCTION TABLES (cleaned, typed, with constraints)
-- -------------------------------------------------------

USE SCHEMA PRODUCTION;

CREATE OR REPLACE TABLE DIM_CUSTOMERS (
    customer_id     STRING      PRIMARY KEY,
    first_name      STRING      NOT NULL,
    last_name       STRING      NOT NULL,
    email           STRING,
    phone           STRING,
    city            STRING,
    state           STRING,
    region          STRING,
    age             INT,
    gender          STRING,
    signup_date     DATE,
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP(),
    updated_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE DIM_PRODUCTS (
    product_id      STRING      PRIMARY KEY,
    product_name    STRING      NOT NULL,
    category        STRING,
    sub_category    STRING,
    brand           STRING,
    cost_price      DECIMAL(10,2),
    selling_price   DECIMAL(10,2),
    profit_margin   DECIMAL(5,2),
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE DIM_DATE (
    date_id         INT         PRIMARY KEY,  -- Format: YYYYMMDD
    full_date       DATE,
    day             INT,
    month           INT,
    month_name      STRING,
    quarter         INT,
    year            INT,
    week_of_year    INT,
    day_of_week     STRING,
    is_weekend      BOOLEAN
);

CREATE OR REPLACE TABLE FACT_ORDERS (
    order_id        STRING      PRIMARY KEY,
    customer_id     STRING      REFERENCES DIM_CUSTOMERS(customer_id),
    order_date      DATE,
    ship_date       DATE,
    ship_mode       STRING,
    status          STRING,
    total_order_value DECIMAL(12,2),
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE FACT_ORDER_ITEMS (
    item_id         STRING      PRIMARY KEY,
    order_id        STRING      REFERENCES FACT_ORDERS(order_id),
    product_id      STRING      REFERENCES DIM_PRODUCTS(product_id),
    quantity        INT,
    unit_price      DECIMAL(10,2),
    discount        DECIMAL(5,2),
    total_amount    DECIMAL(12,2),
    profit          DECIMAL(12,2),
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE FACT_INVENTORY (
    inventory_id    STRING      PRIMARY KEY,
    product_id      STRING      REFERENCES DIM_PRODUCTS(product_id),
    warehouse_id    STRING,
    stock_qty       INT,
    reorder_level   INT,
    last_updated    DATE,
    created_at      TIMESTAMP   DEFAULT CURRENT_TIMESTAMP()
);
