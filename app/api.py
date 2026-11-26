from app.orders import validate_order_payload


def handle_request(method, path, body=None):
    """Tiny request handler returning (status_code, json_dict)."""
    if method == "GET" and path == "/health":
        return 200, {"status": "ok"}
    if method == "POST" and path == "/checkout":
        if validate_order_payload(body or {}):
            total = int(body["qty"]) * float(body["price"])
            return 201, {"status": "created", "total": round(total, 2)}
        return 400, {"error": "invalid order"}
    return 404, {"error": "not found"}
