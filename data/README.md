# Dataset

CommerceScope uses a synthetic grocery e-commerce dataset representing an online grocery delivery business operating in Prague, Czech Republic.

The dataset covers January–October 2026 and contains four source tables:

- `customers`
- `products`
- `orders`
- `order_items`

The data supports analysis of:

- Sales and revenue trends
- Customer purchasing behaviour
- Delivery performance
- Product performance
- Customer repeat purchasing behaviour

The dataset is generated locally using [`python/01_generate_data.py`](../python/01_generate_data.py).

**Note:** Generated CSV files are not included in this repository. Run the Python data-generation script to create them locally.
