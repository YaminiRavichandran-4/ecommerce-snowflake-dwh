"""
extract_from_s3.py
------------------
Extracts CSV files from AWS S3 and loads them into Snowflake staging tables.
"""

import boto3
import pandas as pd
import io
import logging
from config import AWS_CONFIG, SNOWFLAKE_CONFIG
import snowflake.connector

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)


S3_FILE_MAP = {
    "customers":   "ecommerce/customers/customers.csv",
    "products":    "ecommerce/products/products.csv",
    "orders":      "ecommerce/orders/orders.csv",
    "order_items": "ecommerce/order_items/order_items.csv",
    "inventory":   "ecommerce/inventory/inventory.csv",
}


def get_s3_client():
    return boto3.client(
        "s3",
        aws_access_key_id=AWS_CONFIG["access_key"],
        aws_secret_access_key=AWS_CONFIG["secret_key"],
        region_name=AWS_CONFIG["region"],
    )


def read_csv_from_s3(s3_client, bucket: str, key: str) -> pd.DataFrame:
    """Download a CSV from S3 and return as a DataFrame."""
    logger.info(f"Reading s3://{bucket}/{key}")
    response = s3_client.get_object(Bucket=bucket, Key=key)
    content = response["Body"].read()
    df = pd.read_csv(io.BytesIO(content))
    logger.info(f"  → {len(df):,} rows loaded")
    return df


def upload_df_to_stage(conn, df: pd.DataFrame, stage_table: str):
    """Write DataFrame to a Snowflake staging table using executemany."""
    cursor = conn.cursor()
    cols = ", ".join(df.columns)
    placeholders = ", ".join(["%s"] * len(df.columns))
    sql = f"INSERT INTO STAGING.{stage_table} ({cols}) VALUES ({placeholders})"
    data = [tuple(row) for row in df.itertuples(index=False, name=None)]
    cursor.executemany(sql, data)
    conn.commit()
    logger.info(f"  → {len(data):,} rows inserted into STAGING.{stage_table}")
    cursor.close()


def extract_and_stage():
    s3 = get_s3_client()
    bucket = AWS_CONFIG["bucket"]

    conn = snowflake.connector.connect(
        account=SNOWFLAKE_CONFIG["account"],
        user=SNOWFLAKE_CONFIG["user"],
        password=SNOWFLAKE_CONFIG["password"],
        warehouse=SNOWFLAKE_CONFIG["warehouse"],
        database=SNOWFLAKE_CONFIG["database"],
    )

    staging_table_map = {
        "customers":   "STG_CUSTOMERS",
        "products":    "STG_PRODUCTS",
        "orders":      "STG_ORDERS",
        "order_items": "STG_ORDER_ITEMS",
        "inventory":   "STG_INVENTORY",
    }

    for name, s3_key in S3_FILE_MAP.items():
        logger.info(f"--- Extracting: {name} ---")
        df = read_csv_from_s3(s3, bucket, s3_key)
        upload_df_to_stage(conn, df, staging_table_map[name])

    conn.close()
    logger.info("✅ Extraction complete.")


if __name__ == "__main__":
    extract_and_stage()
