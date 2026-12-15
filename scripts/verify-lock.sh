#!/usr/bin/env bash
# Truth Gate: static lock checks, no-warning build, and axiom audit of intended_correspondence
# and every public theorem. Pass --require-approval to also demand the author's approval.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 scripts/verify_lock.py "$@"
tmp=$(mktemp -d)
lake build 2>&1 | tee "$tmp/build.log"
if grep -E "warning|error" "$tmp/build.log"; then echo "[FAIL] lake build has warnings or errors" >&2; exit 1; fi
{
  echo "import TetherScalingGrid"
  echo "#print axioms TetherScalingGrid.intended_correspondence"
  python3 - <<'EOF'
import re, glob
names = set()
for f in glob.glob("TetherScalingGrid/*.lean"):
    code = re.sub(r"/-.*?-/", "", open(f, encoding="utf-8").read(), flags=re.S)
    names |= set(re.findall(r"^theorem ([A-Za-z0-9_]+)", code, re.M))
for n in sorted(names - {"intended_correspondence"}):
    print("#print axioms TetherScalingGrid." + n)
EOF
} > "$tmp/Axioms.lean"
lake env lean "$tmp/Axioms.lean" | tee "$tmp/axioms.log"
n=$(grep -c "^'TetherScalingGrid\." "$tmp/axioms.log" || true)
want=$(grep -c "^#print axioms" "$tmp/Axioms.lean")
[ "$n" = "$want" ] || { echo "[FAIL] expected $want axiom lines, got $n" >&2; exit 1; }
if grep -E "sorryAx|native|ofReduceBool|trustCompiler" "$tmp/axioms.log"; then echo "[FAIL] forbidden axiom" >&2; exit 1; fi
if grep "depends on axioms" "$tmp/axioms.log" | grep -vE "depends on axioms: \[((propext|Classical\.choice|Quot\.sound)(, )?)+\]$"; then
  echo "[FAIL] nonstandard axioms" >&2; exit 1
fi
echo "[PASS] truth gate: $n theorems (incl. intended_correspondence) use standard axioms only; build clean"
