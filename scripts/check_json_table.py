#!/usr/bin/env python3
"""Check the Lean table in TetherScalingGrid/Data.lean against the raw JSON dataset.

Usage: python3 scripts/check_json_table.py [data/tether_scaling_grid.json] [TetherScalingGrid/Data.lean]

* The JSON is parsed with parse_float=Decimal, so every decimal literal is kept verbatim.
* Each metric literal is multiplied by 10^20 with exact Decimal arithmetic; the product must be an
  integer (zero rounding) and must equal the Lean natural number in the same row and field.
* m must match, alpha * 10 and tether * 100 must be integers equal to the Lean fields.
* Row count, row order and the key set of every JSON object are checked.
"""
import json
import re
import sys
from decimal import Decimal
from pathlib import Path

KEYS = ["m", "alpha", "tether", "avg_loss", "std_loss", "mean_sq_ol", "var_sq_ol"]
METRICS = ["avg_loss", "std_loss", "mean_sq_ol", "var_sq_ol"]
SCALE = Decimal(10) ** 20


def exact_int(x, k):
    v = Decimal(x) * k
    if v != v.to_integral_value():
        raise ValueError(f"{x} * {k} is not an integer")
    return int(v)


def main() -> int:
    jpath = Path(sys.argv[1] if len(sys.argv) > 1 else "data/tether_scaling_grid.json")
    lpath = Path(sys.argv[2] if len(sys.argv) > 2 else "TetherScalingGrid/Data.lean")
    rows = json.loads(jpath.read_text(encoding="utf-8"), parse_float=Decimal,
                      object_pairs_hook=lambda kv: kv)
    src = lpath.read_text(encoding="utf-8")
    body = src[src.index("def data : List Row := ["):]
    body = body[:body.index("\n]")]
    lean_rows = []
    for blk in re.findall(r"\{([^{}]*)\}", body):
        fields = dict((k, int(v)) for k, v in re.findall(r"(\w+)\s*:=\s*(\d+)", blk))
        lean_rows.append(fields)
    problems = []
    if len(rows) != 12:
        problems.append(f"JSON has {len(rows)} rows, expected 12")
    if len(lean_rows) != len(rows):
        problems.append(f"Lean table has {len(lean_rows)} rows, JSON has {len(rows)}")
    checked = 0
    for i, (pairs, lr) in enumerate(zip(rows, lean_rows), start=1):
        keys = [k for k, _ in pairs]
        if keys != KEYS:
            problems.append(f"row {i}: JSON keys {keys} != {KEYS}")
            continue
        jr = dict(pairs)
        if set(lr) != set(KEYS):
            problems.append(f"row {i}: Lean fields {sorted(lr)} != {sorted(KEYS)}")
            continue
        expect = {"m": int(jr["m"]), "alpha": exact_int(jr["alpha"], 10),
                  "tether": exact_int(jr["tether"], 100)}
        for k in METRICS:
            expect[k] = exact_int(jr[k], SCALE)
        for k in KEYS:
            if expect[k] != lr[k]:
                problems.append(f"row {i} {k}: JSON {jr[k]} -> {expect[k]} != Lean {lr[k]}")
        for k in METRICS:
            print(f"row {i:2d} (m={jr['m']}, alpha={jr['alpha']}, tether={jr['tether']}) {k:10s} "
                  f"JSON {jr[k]}  x 10^20 = {expect[k]}  Lean {lr[k]}  "
                  f"{'OK' if expect[k] == lr[k] else 'MISMATCH'}")
            checked += 1
    if problems:
        for p in problems:
            print(f"[FAIL] {p}")
        return 1
    print(f"[PASS] JSON table check: {len(rows)} rows x {len(METRICS)} metrics = {checked} values, "
          "plus m / alpha / tether, match TetherScalingGrid/Data.lean exactly (Decimal x 10^20, zero rounding)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
