# ❄️ E-Commerce Sales Data Warehouse — Snowflake

A cloud-based data warehouse pipeline built on **Snowflake** that consolidates e-commerce sales, inventory, and customer data from AWS S3, enabling analytics through Power BI dashboards.

---

## 📁 Project Structure

```
ecommerce-snowflake-dwh/
│
├── sql/
│   ├── setup/
│   │   ├── 01_create_database.sql       # Database, schemas, warehouse setup
│   │   ├── 02_create_tables.sql         # Staging + production table DDLs
│   │   └── 03_snowpipe_streams_tasks.sql# Snowpipe, Streams, Tasks config
│   └── queries/
│       ├── kpi_revenue.sql              # Revenue KPI queries
│       ├── kpi_product_performance.sql  # Product performance queries
│       └── kpi_regional_sales.sql       # Regional sales queries
│
├── etl/
│   ├── extract_from_s3.py              # Extract raw data from AWS S3
│   ├── transform.py                    # Data cleaning & transformation
│   ├── load_to_snowflake.py            # Load transformed data to Snowflake
│   └── pipeline.py                     # Orchestrates full ETL pipeline
│
├── data/
│   └── sample/
│       ├── customers.csv               # Sample customer data
│       ├── orders.csv                  # Sample orders data
│       ├── products.csv                # Sample products data
│       └── inventory.csv              # Sample inventory data
│
├── scripts/
│   └── generate_sample_data.py        # Script to generate sample CSV data
│
├── dashboard/
│   └── powerbi_queries.sql            # SQL views used in Power BI
│
├── requirements.txt
├── .env.example
└── README.md
```

---

## 🏗️ Architecture

```
AWS S3 (Raw Data)
      │
      ▼
Python ETL (extract → transform → load)
      │
      ▼
Snowflake Staging Schema
      │
      ▼  (Streams + Tasks for incremental load)
Snowflake Production Schema
      │
      ▼
Power BI Dashboards
```

---

## ⚙️ Tech Stack

| Layer         | Technology                        |
|---------------|-----------------------------------|
| Cloud Storage | AWS S3                            |
| Data Warehouse| Snowflake                         |
| ETL           | Python, Pandas, Boto3             |
| Connector     | snowflake-connector-python        |
| Visualization | Power BI                          |
| Scheduling    | Snowflake Tasks                   |
| Incremental   | Snowflake Streams + Time Travel   |

---

## 🚀 Getting Started

### 1. Clone the repo
```bash
git clone https://github.com/YaminiRavichandran-4/ecommerce-snowflake-dwh.git
cd ecommerce-snowflake-dwh
```

### 2. Install dependencies
```bash
pip install -r requirements.txt
```

### 3. Configure environment variables
```bash
cp .env.example .env
# Fill in your Snowflake and AWS credentials in .env
```

### 4. Set up Snowflake
Run SQL scripts in order:
```bash
# In your Snowflake worksheet, execute:
sql/setup/01_create_database.sql
sql/setup/02_create_tables.sql
sql/setup/03_snowpipe_streams_tasks.sql
```

### 5. Generate sample data (optional)
```bash
python scripts/generate_sample_data.py
```

### 6. Run the ETL pipeline
```bash
python etl/pipeline.py
```

---

## 📊 Key Snowflake Features Used

- **Time Travel** — Query historical data states and recover from accidental changes
- **Streams** — Track incremental row-level changes for efficient CDC (Change Data Capture)
- **Tasks** — Schedule automated incremental loads without external orchestration
- **Snowpipe** — Auto-ingest new files from S3 as they arrive
- **Stages** — External stage pointing to S3 bucket for seamless data loading

---

## 📈 Power BI Dashboards

The `dashboard/powerbi_queries.sql` file contains all SQL views used as data sources in Power BI:

- **Revenue Trends** — Monthly/quarterly revenue over time
- **Product Performance** — Top products by revenue and units sold
- **Regional Sales KPIs** — Sales breakdown by region and state
- **Customer Demographics** — Segment analysis by age, location, and purchase frequency

---

## 📌 Sample KPI Outputs

| KPI                     | Value (Sample) |
|-------------------------|----------------|
| Total Revenue           | ₹42,31,500     |
| Top Product Category    | Electronics    |
| Highest Sales Region    | Maharashtra    |
| Avg Order Value         | ₹3,450         |
| Monthly Growth Rate     | 8.3%           |

---

## 🔐 Environment Variables

See `.env.example` for required variables:

```
SNOWFLAKE_ACCOUNT=
SNOWFLAKE_USER=
SNOWFLAKE_PASSWORD=
SNOWFLAKE_WAREHOUSE=
SNOWFLAKE_DATABASE=
SNOWFLAKE_SCHEMA=
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_BUCKET_NAME=
AWS_REGION=
```

---

## 👩‍💻 Author

**Yamini Ravichandran**  
Data Engineer | Data Analyst  
[LinkedIn](https://www.linkedin.com/in/yamini-ravichandran-/) | [GitHub](https://github.com/YaminiRavichandran-4)
