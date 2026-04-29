"""
config.py
---------
Loads environment variables for Snowflake and AWS connections.
Copy .env.example to .env and fill in your credentials.
"""

import os
from dotenv import load_dotenv

load_dotenv()

SNOWFLAKE_CONFIG = {
    "account":   os.getenv("SNOWFLAKE_ACCOUNT"),
    "user":      os.getenv("SNOWFLAKE_USER"),
    "password":  os.getenv("SNOWFLAKE_PASSWORD"),
    "warehouse": os.getenv("SNOWFLAKE_WAREHOUSE", "ECOMMERCE_WH"),
    "database":  os.getenv("SNOWFLAKE_DATABASE",  "ECOMMERCE_DWH"),
    "schema":    os.getenv("SNOWFLAKE_SCHEMA",     "STAGING"),
}

AWS_CONFIG = {
    "access_key": os.getenv("AWS_ACCESS_KEY_ID"),
    "secret_key": os.getenv("AWS_SECRET_ACCESS_KEY"),
    "region":     os.getenv("AWS_REGION", "ap-south-1"),
    "bucket":     os.getenv("AWS_BUCKET_NAME"),
}
