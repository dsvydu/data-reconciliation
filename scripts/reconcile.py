"""Synthetic reconciliation example (stdlib only). No real data."""
from collections import Counter

source = [
    {"order_id": 1, "status": "PAID", "amount": 100.00},
    {"order_id": 2, "status": "PAID", "amount": 50.50},
    {"order_id": 3, "status": "OPEN", "amount": 25.00},
]
target = [
    {"order_id": 1, "status": "PAID", "amount": 100.00},
    {"order_id": 2, "status": "PAID", "amount": 50.51},
    {"order_id": 4, "status": "OPEN", "amount": 10.00},
]
TOLERANCE = 0.01

def index(rows):
    counts = Counter(r["order_id"] for r in rows)
    dupes = [k for k, n in counts.items() if n > 1]
    return {r["order_id"]: r for r in rows}, dupes

src, src_dupes = index(source)
tgt, tgt_dupes = index(target)
print("missing_in_target", sorted(src.keys() - tgt.keys()))
print("extra_in_target", sorted(tgt.keys() - src.keys()))
print("duplicates", src_dupes, tgt_dupes)
print("source_total", round(sum(r["amount"] for r in source), 2))
print("target_total", round(sum(r["amount"] for r in target), 2))
for key in sorted(src.keys() & tgt.keys()):
    s, t = src[key], tgt[key]
    if s["status"] != t["status"] or abs(s["amount"] - t["amount"]) > TOLERANCE:
        print("attribute_diff", key, s, t)
