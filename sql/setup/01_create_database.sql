-- ============================================================
-- 01_create_database.sql
-- Creates the Snowflake database, schemas, and virtual warehouse
-- ============================================================

-- Create the database
CREATE DATABASE IF NOT EXISTS ECOMMERCE_DWH;

USE DATABASE ECOMMERCE_DWH;

-- Staging schema: raw data loaded from S3
CREATE SCHEMA IF NOT EXISTS STAGING;

-- Production schema: cleaned, transformed data for analytics
CREATE SCHEMA IF NOT EXISTS PRODUCTION;

-- Virtual warehouse for ETL and query workloads
CREATE WAREHOUSE IF NOT EXISTS ECOMMERCE_WH
    WAREHOUSE_SIZE = 'X-SMALL'
    AUTO_SUSPEND   = 60
    AUTO_RESUME    = TRUE
    COMMENT        = 'Warehouse for ecommerce data pipeline';

USE WAREHOUSE ECOMMERCE_WH;

-- External stage pointing to AWS S3 bucket
CREATE OR REPLACE STAGE ECOMMERCE_DWH.STAGING.S3_STAGE
    URL = 's3://your-bucket-name/ecommerce/'
    CREDENTIALS = (
        AWS_KEY_ID     = '...'
        AWS_SECRET_KEY = '...'
    )
    FILE_FORMAT = (TYPE = 'CSV' FIELD_OPTIONALLY_ENCLOSED_BY = '"' SKIP_HEADER = 1);
