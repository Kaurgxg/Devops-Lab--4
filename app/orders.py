def calculate_discount(total, pct):
    """Return total after applying a percentage discount (0-100)."""
    if total < 0 or not 0 <= pct <= 100:
        raise ValueError("invalid total or discount")
    return round(total * (1 - pct / 100), 2)


def validate_order_payload(payload):
    """An order needs an item name, qty > 0 and price >= 0."""
    try:
        return (
            bool(payload["item"])
            and int(payload["qty"]) > 0
            and float(payload["price"]) >= 0
        )
    except (KeyError, TypeError, ValueError):
        return False
