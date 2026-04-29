"""
generate_sample_data.py
-----------------------
Generates realistic sample CSV files for testing the pipeline
without needing real data. Saves to data/sample/.
"""

import pandas as pd
import random
import os
from datetime import date, timedelta

OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "..", "data", "sample")
os.makedirs(OUTPUT_DIR, exist_ok=True)

random.seed(42)

REGIONS = {
    "North": ["Delhi", "Punjab", "Haryana", "Uttar Pradesh"],
    "South": ["Tamil Nadu", "Karnataka", "Kerala", "Telangana"],
    "West":  ["Maharashtra", "Gujarat", "Rajasthan"],
    "East":  ["West Bengal", "Odisha", "Bihar"],
}

CATEGORIES = {
    "Electronics": ["Smartphones", "Laptops", "Headphones", "Cameras"],
    "Clothing":    ["Men's Wear", "Women's Wear", "Kids Wear"],
    "Home":        ["Furniture", "Kitchen", "Decor"],
    "Sports":      ["Fitness", "Outdoor", "Cricket"],
}

BRANDS = ["Samsung", "Apple", "Sony", "LG", "Nike", "Adidas", "IKEA", "Prestige"]

SHIP_MODES = ["Standard", "Express", "Same Day", "Economy"]
STATUSES   = ["Delivered", "Delivered", "Delivered", "Shipped", "Processing", "Cancelled"]


def random_date(start: date, end: date) -> str:
    delta = (end - start).days
    return (start + timedelta(days=random.randint(0, delta))).isoformat()


# ── Customers ──────────────────────────────────────────────
first_names = ["Priya", "Ravi", "Ananya", "Karthik", "Meera", "Arun", "Divya", "Suresh", "Nisha", "Vikram"]
last_names  = ["Sharma", "Reddy", "Iyer", "Nair", "Gupta", "Patel", "Menon", "Kumar", "Singh", "Joshi"]

customers = []
for i in range(1, 201):
    region = random.choice(list(REGIONS.keys()))
    state  = random.choice(REGIONS[region])
    fn, ln = random.choice(first_names), random.choice(last_names)
    customers.append({
        "customer_id": f"CUST{i:04d}",
        "first_name":  fn,
        "last_name":   ln,
        "email":       f"{fn.lower()}.{ln.lower()}{i}@email.com",
        "phone":       f"9{random.randint(100000000, 999999999)}",
        "city":        state.split()[0],
        "state":       state,
        "region":      region,
        "age":         random.randint(20, 60),
        "gender":      random.choice(["Male", "Female"]),
        "signup_date": random_date(date(2020, 1, 1), date(2023, 12, 31)),
    })

pd.DataFrame(customers).to_csv(f"{OUTPUT_DIR}/customers.csv", index=False)
print(f"✅ customers.csv — {len(customers)} rows")


# ── Products ───────────────────────────────────────────────
products = []
for i in range(1, 51):
    cat = random.choice(list(CATEGORIES.keys()))
    sub = random.choice(CATEGORIES[cat])
    cost  = round(random.uniform(200, 5000), 2)
    price = round(cost * random.uniform(1.2, 2.0), 2)
    products.append({
        "product_id":    f"PROD{i:04d}",
        "product_name":  f"{random.choice(BRANDS)} {sub} Model-{i}",
        "category":      cat,
        "sub_category":  sub,
        "brand":         random.choice(BRANDS),
        "cost_price":    cost,
        "selling_price": price,
    })

pd.DataFrame(products).to_csv(f"{OUTPUT_DIR}/products.csv", index=False)
print(f"✅ products.csv — {len(products)} rows")


# ── Orders & Order Items ───────────────────────────────────
orders, order_items = [], []
item_counter = 1

for i in range(1, 501):
    cust    = random.choice(customers)
    odate   = date(2022, 1, 1) + timedelta(days=random.randint(0, 900))
    sdate   = odate + timedelta(days=random.randint(1, 7))
    status  = random.choice(STATUSES)

    order_id = f"ORD{i:05d}"
    orders.append({
        "order_id":   order_id,
        "customer_id": cust["customer_id"],
        "order_date": odate.isoformat(),
        "ship_date":  sdate.isoformat(),
        "ship_mode":  random.choice(SHIP_MODES),
        "status":     status,
    })

    num_items = random.randint(1, 4)
    for _ in range(num_items):
        prod     = random.choice(products)
        qty      = random.randint(1, 5)
        price    = prod["selling_price"]
        discount = round(random.choice([0, 0, 0.05, 0.10, 0.15]), 2)
        total    = round(price * qty * (1 - discount), 2)

        order_items.append({
            "item_id":     f"ITEM{item_counter:06d}",
            "order_id":    order_id,
            "product_id":  prod["product_id"],
            "quantity":    qty,
            "unit_price":  price,
            "discount":    discount,
            "total_amount": total,
        })
        item_counter += 1

pd.DataFrame(orders).to_csv(f"{OUTPUT_DIR}/orders.csv", index=False)
pd.DataFrame(order_items).to_csv(f"{OUTPUT_DIR}/order_items.csv", index=False)
print(f"✅ orders.csv — {len(orders)} rows")
print(f"✅ order_items.csv — {len(order_items)} rows")


# ── Inventory ──────────────────────────────────────────────
inventory = []
for i, prod in enumerate(products, 1):
    inventory.append({
        "inventory_id": f"INV{i:04d}",
        "product_id":   prod["product_id"],
        "warehouse_id": f"WH{random.randint(1, 3):02d}",
        "stock_qty":    random.randint(0, 500),
        "reorder_level": random.randint(20, 80),
        "last_updated": random_date(date(2024, 1, 1), date(2024, 12, 31)),
    })

pd.DataFrame(inventory).to_csv(f"{OUTPUT_DIR}/inventory.csv", index=False)
print(f"✅ inventory.csv — {len(inventory)} rows")

print("\n🎉 All sample data generated in data/sample/")
