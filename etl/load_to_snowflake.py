"""
load_to_snowflake.py
--------------------
Loads transformed DataFrames into Snowflake production tables using
write_pandas for efficient bulk loading.
"""

import pandas as pd
import logging
import snowflake.connector
from snowflake.connector.pandas_tools import write_pandas
from config import SNOWFLAKE_CONFIG

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)


PROD_TABLE_MAP = {
    "customers":   "DIM_CUSTOMERS",
    "products":    "DIM_PRODUCTS",
    "orders":      "FACT_ORDERS",
    "order_items": "FACT_ORDER_ITEMS",
    "inventory":   "FACT_INVENTORY",
    "dim_date":    "DIM_DATE",
}

COLUMN_MAP = {
    "customers": [
        "customer_id", "first_name", "last_name", "email",
        "phone", "city", "state", "region", "age", "gender", "signup_date"
    ],
    "products": [
        "product_id", "product_name", "category", "sub_category",
        "brand", "cost_price", "selling_price", "profit_margin"
    ],
    "orders": [
        "order_id", "customer_id", "order_date", "ship_date",
        "ship_mode", "status", "total_order_value"
    ],
    "order_items": [
        "item_id", "order_id", "product_id",
        "quantity", "unit_price", "discount", "total_amount", "profit"
    ],
    "inventory": [
        "inventory_id", "product_id", "warehouse_id",
        "stock_qty", "reorder_level", "last_updated"
    ],
    "dim_date": [
        "date_id", "full_date", "day", "month", "month_name",
        "quarter", "year", "week_of_year", "day_of_week", "is_weekend"
    ],
}


def get_connection():
    return snowflake.connector.connect(
        account=SNOWFLAKE_CONFIG["account"],
        user=SNOWFLAKE_CONFIG["user"],
        password=SNOWFLAKE_CONFIG["password"],
        warehouse=SNOWFLAKE_CONFIG["warehouse"],
        database=SNOWFLAKE_CONFIG["database"],
        schema="PRODUCTION",
    )


def load_dataframe(conn, df: pd.DataFrame, entity: str, overwrite: bool = False):
    """Load a DataFrame into the corresponding Snowflake production table."""
    table = PROD_TABLE_MAP[entity]
    cols  = COLUMN_MAP[entity]

    # Keep only the expected columns
    df = df[[c for c in cols if c in df.columns]].copy()
    df.columns = [c.upper() for c in df.columns]

    logger.info(f"Loading {len(df):,} rows into PRODUCTION.{table}...")

    success, nchunks, nrows, _ = write_pandas(
        conn=conn,
        df=df,
        table_name=table,
        schema="PRODUCTION",
        overwrite=overwrite,
        quote_identifiers=False,
    )

    if success:
        logger.info(f"  ✅ {nrows:,} rows loaded in {nchunks} chunk(s)")
    else:
        logger.error(f"  ❌ Load failed for {table}")


def truncate_table(conn, table: str):
    cursor = conn.cursor()
    cursor.execute(f"TRUNCATE TABLE PRODUCTION.{table}")
    conn.commit()
    cursor.close()
    logger.info(f"Truncated PRODUCTION.{table}")
