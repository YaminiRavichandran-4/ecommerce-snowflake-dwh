"""
pipeline.py
-----------
Orchestrates the full E-Commerce ETL pipeline:
  1. Extract raw data from AWS S3 → Snowflake Staging
  2. Read from Snowflake Staging
  3. Transform / clean DataFrames
  4. Load into Snowflake Production tables

Run:
    python etl/pipeline.py
"""

import logging
import time
import snowflake.connector
import pandas as pd

from extract_from_s3  import extract_and_stage, read_csv_from_s3, get_s3_client
from transform        import TRANSFORMERS, generate_dim_date
from load_to_snowflake import get_connection, load_dataframe
from config           import AWS_CONFIG, SNOWFLAKE_CONFIG

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    handlers=[
        logging.StreamHandler(),
        logging.FileHandler("pipeline.log"),
    ],
)
logger = logging.getLogger(__name__)

STAGING_TABLE_MAP = {
    "customers":   "STG_CUSTOMERS",
    "products":    "STG_PRODUCTS",
    "orders":      "STG_ORDERS",
    "order_items": "STG_ORDER_ITEMS",
    "inventory":   "STG_INVENTORY",
}


def read_from_staging(conn, entity: str) -> pd.DataFrame:
    """Read all rows from a Snowflake staging table."""
    table = STAGING_TABLE_MAP[entity]
    cursor = conn.cursor()
    cursor.execute(f"SELECT * FROM STAGING.{table}")
    cols = [desc[0].lower() for desc in cursor.description]
    rows = cursor.fetchall()
    cursor.close()
    return pd.DataFrame(rows, columns=cols)


def run_pipeline(load_dim_date: bool = False):
    start = time.time()
    logger.info("=" * 60)
    logger.info("🚀 Starting E-Commerce Snowflake ETL Pipeline")
    logger.info("=" * 60)

    # ── Step 1: Extract from S3 → Staging ──────────────────────
    logger.info("\n📥 STEP 1: Extracting from S3 to Staging...")
    extract_and_stage()

    # ── Step 2 & 3: Read Staging → Transform ───────────────────
    logger.info("\n🔄 STEP 2 & 3: Reading from Staging and Transforming...")
    stg_conn = snowflake.connector.connect(
        account=SNOWFLAKE_CONFIG["account"],
        user=SNOWFLAKE_CONFIG["user"],
        password=SNOWFLAKE_CONFIG["password"],
        warehouse=SNOWFLAKE_CONFIG["warehouse"],
        database=SNOWFLAKE_CONFIG["database"],
        schema="STAGING",
    )

    transformed = {}
    for entity, transformer in TRANSFORMERS.items():
        logger.info(f"  Processing: {entity}")
        raw_df = read_from_staging(stg_conn, entity)
        transformed[entity] = transformer(raw_df)

    stg_conn.close()

    # ── Step 4: Load into Production ────────────────────────────
    logger.info("\n📤 STEP 4: Loading into Production...")
    prod_conn = get_connection()

    for entity, df in transformed.items():
        load_dataframe(prod_conn, df, entity)

    # Optional: Populate DIM_DATE (run once)
    if load_dim_date:
        logger.info("  Generating DIM_DATE...")
        dim_date_df = generate_dim_date()
        load_dataframe(prod_conn, dim_date_df, "dim_date", overwrite=True)

    prod_conn.close()

    elapsed = round(time.time() - start, 2)
    logger.info("\n" + "=" * 60)
    logger.info(f"✅ Pipeline completed successfully in {elapsed}s")
    logger.info("=" * 60)


if __name__ == "__main__":
    run_pipeline(load_dim_date=False)
