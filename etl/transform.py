"""
transform.py
------------
Cleans and transforms raw staging DataFrames before loading into Snowflake production.
"""

import pandas as pd
import logging

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)


def transform_customers(df: pd.DataFrame) -> pd.DataFrame:
    logger.info("Transforming customers...")
    df = df.drop_duplicates(subset=["customer_id"])
    df["first_name"] = df["first_name"].str.strip().str.title()
    df["last_name"]  = df["last_name"].str.strip().str.title()
    df["email"]      = df["email"].str.strip().str.lower()
    df["signup_date"] = pd.to_datetime(df["signup_date"], errors="coerce").dt.date
    df["age"] = pd.to_numeric(df["age"], errors="coerce").fillna(0).astype(int)
    df = df[df["age"].between(18, 100)]  # Remove invalid ages
    df = df.dropna(subset=["customer_id", "first_name", "last_name"])
    logger.info(f"  → {len(df):,} customers after transformation")
    return df


def transform_products(df: pd.DataFrame) -> pd.DataFrame:
    logger.info("Transforming products...")
    df = df.drop_duplicates(subset=["product_id"])
    df["product_name"] = df["product_name"].str.strip()
    df["cost_price"]    = pd.to_numeric(df["cost_price"],    errors="coerce").fillna(0).round(2)
    df["selling_price"] = pd.to_numeric(df["selling_price"], errors="coerce").fillna(0).round(2)
    df["profit_margin"] = ((df["selling_price"] - df["cost_price"]) / df["selling_price"].replace(0, pd.NA) * 100).round(2)
    df = df[df["selling_price"] > 0]
    logger.info(f"  → {len(df):,} products after transformation")
    return df


def transform_orders(df: pd.DataFrame) -> pd.DataFrame:
    logger.info("Transforming orders...")
    df = df.drop_duplicates(subset=["order_id"])
    df["order_date"] = pd.to_datetime(df["order_date"], errors="coerce").dt.date
    df["ship_date"]  = pd.to_datetime(df["ship_date"],  errors="coerce").dt.date
    df["status"] = df["status"].str.strip().str.title()
    valid_statuses = ["Delivered", "Shipped", "Processing", "Cancelled", "Returned"]
    df = df[df["status"].isin(valid_statuses)]
    df = df.dropna(subset=["order_id", "customer_id", "order_date"])
    logger.info(f"  → {len(df):,} orders after transformation")
    return df


def transform_order_items(df: pd.DataFrame) -> pd.DataFrame:
    logger.info("Transforming order items...")
    df = df.drop_duplicates(subset=["item_id"])
    df["quantity"]     = pd.to_numeric(df["quantity"],     errors="coerce").fillna(0).astype(int)
    df["unit_price"]   = pd.to_numeric(df["unit_price"],   errors="coerce").fillna(0).round(2)
    df["discount"]     = pd.to_numeric(df["discount"],     errors="coerce").fillna(0).clip(0, 1).round(4)
    df["total_amount"] = (df["unit_price"] * df["quantity"] * (1 - df["discount"])).round(2)
    df = df[df["quantity"] > 0]
    logger.info(f"  → {len(df):,} order items after transformation")
    return df


def transform_inventory(df: pd.DataFrame) -> pd.DataFrame:
    logger.info("Transforming inventory...")
    df = df.drop_duplicates(subset=["inventory_id"])
    df["stock_qty"]    = pd.to_numeric(df["stock_qty"],    errors="coerce").fillna(0).astype(int)
    df["reorder_level"]= pd.to_numeric(df["reorder_level"],errors="coerce").fillna(0).astype(int)
    df["last_updated"] = pd.to_datetime(df["last_updated"], errors="coerce").dt.date
    logger.info(f"  → {len(df):,} inventory rows after transformation")
    return df


def generate_dim_date(start: str = "2020-01-01", end: str = "2026-12-31") -> pd.DataFrame:
    """Generate a date dimension table."""
    dates = pd.date_range(start=start, end=end, freq="D")
    df = pd.DataFrame({"full_date": dates})
    df["date_id"]      = df["full_date"].dt.strftime("%Y%m%d").astype(int)
    df["day"]          = df["full_date"].dt.day
    df["month"]        = df["full_date"].dt.month
    df["month_name"]   = df["full_date"].dt.strftime("%B")
    df["quarter"]      = df["full_date"].dt.quarter
    df["year"]         = df["full_date"].dt.year
    df["week_of_year"] = df["full_date"].dt.isocalendar().week.astype(int)
    df["day_of_week"]  = df["full_date"].dt.strftime("%A")
    df["is_weekend"]   = df["full_date"].dt.dayofweek >= 5
    logger.info(f"Generated DIM_DATE with {len(df):,} rows")
    return df


TRANSFORMERS = {
    "customers":   transform_customers,
    "products":    transform_products,
    "orders":      transform_orders,
    "order_items": transform_order_items,
    "inventory":   transform_inventory,
}
