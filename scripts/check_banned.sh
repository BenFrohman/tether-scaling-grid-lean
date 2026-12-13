#!/usr/bin/env bash
# Fails if any Lean source contains a forbidden tactic, axiom declaration, option or attribute.
set -euo pipefail
cd "$(dirname "$0")/.."
pat='\b(sorry|admit|native_decide|sorryAx|implemented_by|extern)\b|warn\.sorry|^[[:space:]]*(axiom|unsafe|partial)[[:space:]]'
files=$(find . -name '*.lean' -not -path './.lake/*' -not -path './.git/*' | sort)
echo "scanned files:"; echo "$files"
if grep -En "$pat" $files; then
  echo "[FAIL] forbidden keyword found" >&2
  exit 1
fi
echo "[PASS] no sorry / admit / native_decide / axiom / warn.sorry / implemented_by / extern in any .lean file"
