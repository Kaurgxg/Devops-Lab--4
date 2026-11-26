import sqlite3
from app.api import handle_request


def test_health_and_checkout_api():
    assert handle_request("GET", "/health") == (200, {"status": "ok"})
    status, body = handle_request("POST", "/checkout", {"item": "pen", "qty": 3, "price": 5})
    assert status == 201 and body["total"] == 15.0
    assert handle_request("POST", "/checkout", {"qty": 1})[0] == 400


def test_db_transaction_rollback():
    db = sqlite3.connect(":memory:")
    db.execute("CREATE TABLE orders (id INTEGER PRIMARY KEY, item TEXT NOT NULL)")
    try:
        with db:
            db.execute("INSERT INTO orders (item) VALUES ('pen')")
            db.execute("INSERT INTO orders (item) VALUES (NULL)")  # fails
    except sqlite3.IntegrityError:
        pass
    assert db.execute("SELECT COUNT(*) FROM orders").fetchone()[0] == 0
