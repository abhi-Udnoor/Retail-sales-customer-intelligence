"""Creates SYNTHETIC (made-up) messy data for FreshBox Praha, a fictional online grocery.
Run from the project folder:  python python/01_generate_data.py
Patterns are planted on purpose: evenings and some districts are later,
and late deliveries lead to lower ratings and fewer repeat orders."""
import os, random
from datetime import datetime, timedelta
import pandas as pd

random.seed(42)                      # same data on every run
os.makedirs("data", exist_ok=True)
START, END = datetime(2026, 1, 1), datetime(2026, 10, 31)

catalog = {"Fruit & Veg": (25, 90), "Dairy": (18, 120), "Bakery": (8, 75),
           "Meat": (80, 260), "Drinks": (15, 180), "Household": (40, 300)}
products = []
for category, (low, high) in catalog.items():
    for n in range(1, 8):
        products.append([f"P{len(products)+1:03}", f"{category} item {n}",
                         category, round(random.uniform(low, high), 1)])

def messy_district(number):          # same district, written many ways
    if random.random() < 0.02:
        return ""
    return random.choice([f"Praha {number}"] * 6 + [f"praha {number}", f"PRAHA {number}",
                         f" Praha {number} ", f"Prague {number}", f"Praha{number}"])

def messy_date(d):                   # 80% ISO format, 20% Czech format
    return d.strftime("%Y-%m-%d %H:%M" if random.random() < 0.8 else "%d.%m.%Y %H:%M")

customers, orders, items = [], [], []
for c in range(1, 1801):
    cid, district = f"C{c:05}", random.randint(1, 10)
    signup = START + timedelta(days=random.randint(0, 270))
    customers.append([cid, messy_district(district), signup.strftime("%Y-%m-%d")])
    when = signup + timedelta(days=random.randint(0, 10))
    while when <= END:
        hour = random.choice([7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 17, 18, 18, 18, 19, 19, 20])
        ordered = when.replace(hour=hour, minute=random.randint(0, 59))
        promised = ordered + timedelta(minutes=120)
        late_chance = 0.08 + (0.17 if hour >= 17 else 0) + (0.18 if district in (4, 9) else 0)
        cancelled = random.random() < 0.04
        late = (not cancelled) and random.random() < late_chance
        delivered = promised + timedelta(minutes=random.randint(5, 75) if late
                                         else -random.randint(0, 45))
        status = random.choice(["Cancelled", "canceled", "CANCELLED"] if cancelled
                               else ["Delivered"] * 6 + ["delivered", "DELIVERED "])
        rating = ""
        if not cancelled and random.random() < 0.7:
            rating = random.choices([1, 2, 3, 4, 5],
                     [18, 22, 28, 20, 12] if late else [2, 4, 10, 34, 50])[0]
        delivered_text = "" if cancelled else messy_date(delivered)
        if delivered_text and random.random() < 0.01:      # impossible time (system error)
            delivered_text = messy_date(ordered - timedelta(minutes=30))
        oid = f"O{len(orders)+1:06}"
        orders.append([oid, cid, messy_date(ordered), messy_date(promised),
                       delivered_text, status, rating])
        for p in random.sample(products, random.randint(2, 6)):
            qty = random.choice([1, 1, 1, 2, 2, 3])
            if random.random() < 0.005:
                qty = -qty
            price = f"{p[3]:.2f}"
            roll = random.random()
            if roll < 0.08:
                price = price.replace(".", ",")
            elif roll < 0.12:
                price += " Kč"
            items.append([oid, p[0], qty, price])
        # a late order makes the customer less likely to come back
        if random.random() > (0.62 if late else 0.82):
            break
        when += timedelta(days=int(random.expovariate(1 / 18)) + 3)

def save(name, rows, cols, duplicate_share=0.0):
    rows = rows + random.sample(rows, int(len(rows) * duplicate_share))
    random.shuffle(rows)
    pd.DataFrame(rows, columns=cols).to_csv(f"data/{name}.csv", index=False,
                                            lineterminator="\n", encoding="utf-8")
    print(name, len(rows), "rows")

save("customers", customers, ["customer_id", "district", "signup_date"], 0.02)
save("products", products, ["product_id", "product_name", "category", "list_price"])
save("orders", orders, ["order_id", "customer_id", "ordered_at", "promised_at",
                        "delivered_at", "status", "rating"], 0.015)
save("order_items", items, ["order_id", "product_id", "quantity", "unit_price"], 0.01)
