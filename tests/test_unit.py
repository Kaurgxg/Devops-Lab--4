import pytest
from app.orders import calculate_discount, validate_order_payload


def test_calculate_discount():
    assert calculate_discount(200, 10) == 180.0
    with pytest.raises(ValueError):
        calculate_discount(100, 150)


def test_validate_order_payload():
    assert validate_order_payload({"item": "book", "qty": 2, "price": 10})
    assert not validate_order_payload({"item": "book", "qty": 0, "price": 10})
    assert not validate_order_payload({})
