#!/usr/bin/env bash
# One command from a fresh clone: build, replay, axiom checks, dataset and table checks, banned keywords.
set -euo pipefail
cd "$(dirname "$0")"
out=$(mktemp -d)
echo "commit:    $(git rev-parse HEAD 2>/dev/null || echo unknown)"
echo "toolchain: $(cat lean-toolchain)"
lake build 2>&1 | tee "$out/lake-build.log"
if grep -E "warning|error" "$out/lake-build.log"; then echo "[FAIL] build log has warnings or errors" >&2; exit 1; fi
sha256sum -c data/tether_scaling_grid.sha256
python3 scripts/check_json_table.py
bash scripts/check_banned.sh
for m in TetherScalingGrid.Data TetherScalingGrid.Theorems TetherScalingGrid.Semantics TetherScalingGrid; do lake env leanchecker "$m"; echo "[OK] leanchecker replayed $m"; done
lake env lean VerifyAxioms.lean | tee "$out/verify-axioms.log"
lake env lean PrintAxioms.lean | tee "$out/print-axioms.log"
python3 scripts/check_print_axioms.py VerifyAxioms.lean "$out/verify-axioms.log" "$out/print-axioms.log"
python3 scripts/lean_header.py --check .
bash scripts/verify-lock.sh --require-approval
sha256sum lake-manifest.json
echo "[PASS] all local checks"
