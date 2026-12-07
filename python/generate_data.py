"""Generate deterministic, synthetic Retail 360 data for the BIAS portfolio project.

All company, customer, branch, product and transaction records are fictional.
Run from the project root: python python/generate_data.py
"""
from __future__ import annotations

import csv
import random
from collections import defaultdict
from datetime import date, timedelta
from pathlib import Path

SEED = 20261123
START_DATE = date(2023, 1, 1)
END_DATE = date(2025, 12, 31)
N_ORDERS = 50_000
N_PRODUCTS = 500
N_CUSTOMERS = 8_000

ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data"
DATA_DIR.mkdir(parents=True, exist_ok=True)
rng = random.Random(SEED)


def write_csv(filename: str, fieldnames: list[str], rows) -> None:
    path = DATA_DIR / filename
    with path.open("w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)
    print(f"Created {path.name}")


def date_key(d: date) -> int:
    return int(d.strftime("%Y%m%d"))


# ------------------------------ Dimensions ------------------------------
branch_specs = [
    ("BR001", "Nasr City Main", "Cairo", "Greater Cairo"),
    ("BR002", "Maadi Branch", "Cairo", "Greater Cairo"),
    ("BR003", "Heliopolis Branch", "Cairo", "Greater Cairo"),
    ("BR004", "Dokki Branch", "Giza", "Greater Cairo"),
    ("BR005", "6th October Branch", "Giza", "Greater Cairo"),
    ("BR006", "Alexandria Central", "Alexandria", "Alexandria"),
    ("BR007", "Smouha Branch", "Alexandria", "Alexandria"),
    ("BR008", "Tanta Branch", "Tanta", "Delta"),
    ("BR009", "Mansoura Branch", "Mansoura", "Delta"),
    ("BR010", "Zagazig Branch", "Zagazig", "Delta"),
    ("BR011", "Ismailia Branch", "Ismailia", "Canal"),
    ("BR012", "Port Said Branch", "Port Said", "Canal"),
    ("BR013", "Suez Branch", "Suez", "Canal"),
    ("BR014", "Assiut Branch", "Assiut", "Upper Egypt"),
    ("BR015", "Luxor Branch", "Luxor", "Upper Egypt"),
]
branches = []
for i, (code, name, city, region) in enumerate(branch_specs, start=1):
    branches.append({
        "BranchKey": i, "BranchCode": code, "BranchName": name,
        "City": city, "Region": region,
        "OpeningDate": (date(2017, 1, 1) + timedelta(days=i * 95)).isoformat(),
        "StoreType": "Flagship" if i in (1, 6) else ("Mall" if i in (3, 5, 7) else "Standard"),
    })
write_csv("dim_branch.csv", list(branches[0]), branches)

categories = {
    "Electronics": ["Audio", "Mobile Accessories", "Computing", "Home Electronics"],
    "Home & Kitchen": ["Cookware", "Small Appliances", "Storage", "Home Decor"],
    "Fashion": ["Men", "Women", "Shoes", "Accessories"],
    "Beauty": ["Skincare", "Haircare", "Personal Care", "Fragrance"],
    "Grocery": ["Beverages", "Packaged Food", "Household", "Snacks"],
}
brands = ["NileChoice", "UrbanPeak", "HomeNest", "NovaPlus", "DailyBasics", "CairoSelect", "Orbit", "EverGreen"]
products = []
product_costs = {}
for pk in range(1, N_PRODUCTS + 1):
    category = list(categories)[(pk - 1) % len(categories)]
    subcategory = categories[category][(pk * 7) % len(categories[category])]
    cost = round(rng.uniform(35, 2200), 2)
    margin = rng.uniform(1.18, 1.85)
    price = round(cost * margin, 2)
    products.append({
        "ProductKey": pk,
        "SKU": f"SKU-{pk:05d}",
        "ProductName": f"{subcategory} Item {pk:03d}",
        "Category": category,
        "Subcategory": subcategory,
        "Brand": rng.choice(brands),
        "UnitCost": cost,
        "ListPrice": price,
        "LaunchDate": (date(2020, 1, 1) + timedelta(days=rng.randint(0, 2100))).isoformat(),
        "IsActive": 1 if rng.random() > 0.07 else 0,
    })
    product_costs[pk] = (cost, price)
write_csv("dim_product.csv", list(products[0]), products)

first_names = ["Omar", "Mariam", "Youssef", "Salma", "Adam", "Laila", "Karim", "Nour", "Ali", "Farah", "Ziad", "Hana", "Malek", "Jana", "Amr"]
last_names = ["Hassan", "Mahmoud", "Ibrahim", "Mostafa", "Khaled", "Nabil", "Fathy", "Adel", "Samir", "Tarek", "Sayed", "Farouk"]
cities = ["Cairo", "Giza", "Alexandria", "Tanta", "Mansoura", "Zagazig", "Ismailia", "Port Said", "Suez", "Assiut", "Luxor"]
segments = ["Consumer", "Small Business", "Corporate", "Wholesale"]
acquisition_channels = ["Organic Search", "Social Media", "Referral", "In-Store", "Paid Ads", "Email"]
customers = []
for ck in range(1, N_CUSTOMERS + 1):
    signup = date(2021, 1, 1) + timedelta(days=rng.randint(0, 1825))
    customers.append({
        "CustomerKey": ck,
        "CustomerID": f"CUS-{ck:06d}",
        "CustomerName": f"{rng.choice(first_names)} {rng.choice(last_names)}",
        "City": rng.choice(cities),
        "CustomerSegment": rng.choices(segments, weights=[65, 18, 7, 10], k=1)[0],
        "AcquisitionChannel": rng.choice(acquisition_channels),
        "SignupDate": signup.isoformat(),
    })
write_csv("dim_customer.csv", list(customers[0]), customers)

# Calendar dimension: complete daily date range, including leap day.
dates = []
current = START_DATE
while current <= END_DATE:
    dates.append({
        "DateKey": date_key(current),
        "FullDate": current.isoformat(),
        "Year": current.year,
        "Quarter": f"Q{((current.month - 1) // 3) + 1}",
        "MonthNumber": current.month,
        "MonthName": current.strftime("%B"),
        "YearMonth": current.strftime("%Y-%m"),
        "DayOfMonth": current.day,
        "DayOfWeekNumber": current.isoweekday(),
        "DayName": current.strftime("%A"),
        "IsWeekend": 1 if current.isoweekday() >= 5 else 0,
    })
    current += timedelta(days=1)
write_csv("dim_date.csv", list(dates[0]), dates)

# ------------------------------ Sales fact ------------------------------
channels = ["In-Store", "E-Commerce", "Mobile App", "Phone Order"]
payments = ["Cash", "Card", "Wallet", "Bank Transfer"]
branch_weights = [12, 8, 8, 7, 7, 9, 6, 6, 6, 5, 5, 4, 4, 7, 6]
category_to_products = defaultdict(list)
for p in products:
    category_to_products[p["Category"]].append(p["ProductKey"])

sales_rows = []
monthly_units = defaultdict(int)
monthly_net_sales = defaultdict(float)
for order_num in range(1, N_ORDERS + 1):
    days_range = (END_DATE - START_DATE).days
    order_date = START_DATE + timedelta(days=rng.randint(0, days_range))
    branch_key = rng.choices(range(1, 16), weights=branch_weights, k=1)[0]
    customer_key = rng.randint(1, N_CUSTOMERS)
    order_id = f"ORD-{order_num:07d}"
    channel = rng.choices(channels, weights=[52, 25, 15, 8], k=1)[0]
    payment = rng.choices(payments, weights=[25, 48, 20, 7], k=1)[0]
    line_count = rng.choices([1, 2, 3, 4], weights=[35, 38, 20, 7], k=1)[0]
    month_key = order_date.strftime("%Y-%m")
    for line_no in range(1, line_count + 1):
        product_key = rng.randint(1, N_PRODUCTS)
        unit_cost, list_price = product_costs[product_key]
        quantity = rng.choices([1, 2, 3, 4, 5], weights=[55, 25, 12, 6, 2], k=1)[0]
        seasonal_factor = 1.08 if order_date.month in (11, 12) else (0.96 if order_date.month in (2, 6) else 1.0)
        unit_price = round(list_price * seasonal_factor * rng.uniform(0.94, 1.06), 2)
        discount_pct = rng.choices([0, 0.05, 0.10, 0.15, 0.20], weights=[48, 22, 18, 9, 3], k=1)[0]
        gross_sales = round(quantity * unit_price, 2)
        discount_amount = round(gross_sales * discount_pct, 2)
        net_sales = round(gross_sales - discount_amount, 2)
        cogs = round(quantity * unit_cost, 2)
        gross_profit = round(net_sales - cogs, 2)
        row = {
            "OrderID": order_id,
            "OrderLineNumber": line_no,
            "DateKey": date_key(order_date),
            "BranchKey": branch_key,
            "ProductKey": product_key,
            "CustomerKey": customer_key,
            "SalesChannel": channel,
            "PaymentMethod": payment,
            "Quantity": quantity,
            "UnitPrice": unit_price,
            "DiscountPct": discount_pct,
            "GrossSales": gross_sales,
            "DiscountAmount": discount_amount,
            "NetSales": net_sales,
            "UnitCost": unit_cost,
            "COGS": cogs,
            "GrossProfit": gross_profit,
        }
        sales_rows.append(row)
        monthly_units[(month_key, branch_key, product_key)] += quantity
        monthly_net_sales[(month_key, branch_key, product_key)] += net_sales
write_csv("fact_sales.csv", list(sales_rows[0]), sales_rows)

# ------------------------- Monthly inventory fact -----------------------
# One row per branch, product and calendar month (15 x 500 x 36 = 270,000 rows).
inventory_rows = []
month_starts = []
for year in range(2023, 2026):
    for month in range(1, 13):
        month_starts.append(date(year, month, 1))
# Use a separate deterministic random stream so inventory tuning never changes sales.
stock_rng = random.Random(SEED + 360)
stock_state = {(b, p): stock_rng.randint(12, 65) for b in range(1, 16) for p in range(1, N_PRODUCTS + 1)}
for month_start in month_starts:
    month_key = month_start.strftime("%Y-%m")
    for branch_key in range(1, 16):
        for product_key in range(1, N_PRODUCTS + 1):
            opening = stock_state[(branch_key, product_key)]
            sold = monthly_units.get((month_key, branch_key, product_key), 0)
            reorder_point = max(8, round(sold * stock_rng.uniform(0.25, 0.45) + 6))
            # Most items are replenished toward a practical target; a small share
            # experience delayed/partial replenishment and finish the month low.
            target_closing = max(reorder_point * 2, round(sold * 1.15 + 5))
            if stock_rng.random() < 0.07:
                received = max(0, sold - opening) + stock_rng.randint(0, 3)
            else:
                received = max(0, target_closing - opening + sold)
                received = max(0, round(received * stock_rng.uniform(0.92, 1.08)))
            closing = max(0, opening + received - sold)
            unit_cost, _ = product_costs[product_key]
            # A modest share of branch-product pairs use a higher safety-stock
            # policy, creating realistic reorder alerts in the synthetic case.
            if stock_rng.random() < 0.06 and closing > 0:
                reorder_point = max(reorder_point, closing + stock_rng.randint(1, 12))
            status = "OUT_OF_STOCK" if closing == 0 else ("LOW_STOCK" if closing <= reorder_point else "HEALTHY")
            inventory_rows.append({
                "SnapshotDateKey": date_key(month_start),
                "BranchKey": branch_key,
                "ProductKey": product_key,
                "OpeningStock": opening,
                "ReceivedQty": received,
                "SoldQty": sold,
                "ClosingStock": closing,
                "ReorderPoint": reorder_point,
                "StockValue": round(closing * unit_cost, 2),
                "StockStatus": status,
            })
            stock_state[(branch_key, product_key)] = closing
write_csv("fact_inventory_monthly.csv", list(inventory_rows[0]), inventory_rows)

# Manifest for reproducibility and project documentation.
manifest = [
    {"Dataset": "dim_branch.csv", "Rows": len(branches), "Grain": "One row per retail branch"},
    {"Dataset": "dim_product.csv", "Rows": len(products), "Grain": "One row per product"},
    {"Dataset": "dim_customer.csv", "Rows": len(customers), "Grain": "One row per customer"},
    {"Dataset": "dim_date.csv", "Rows": len(dates), "Grain": "One row per calendar date"},
    {"Dataset": "fact_sales.csv", "Rows": len(sales_rows), "Grain": "One row per order line"},
    {"Dataset": "fact_inventory_monthly.csv", "Rows": len(inventory_rows), "Grain": "One row per branch-product-month"},
]
write_csv("manifest.csv", list(manifest[0]), manifest)
print("\nSynthetic dataset generation completed.")
print(f"Sales lines: {len(sales_rows):,}")
print(f"Inventory snapshots: {len(inventory_rows):,}")
