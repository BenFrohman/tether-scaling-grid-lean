#!/usr/bin/env python3
"""Truth Gate static checks for TetherScalingGrid/Semantics.lean and truth-gate.lock.json.

Usage:
  python3 scripts/verify_lock.py                     check (passes while the lock is AWAITING_AUTHOR_APPROVAL)
  python3 scripts/verify_lock.py --require-approval  additionally fail unless the author has approved
  python3 scripts/verify_lock.py --print-hashes      print the statement hashes (used to write the lock)

Checks (every failure is reported, exit code 1 if any):
  * Semantics.lean exists with `def formal_claim : Prop`, `def paper_claim : Prop` and
    `theorem intended_correspondence : formal_claim ↔ paper_claim`;
  * no sorry / admit / native_decide in Semantics.lean;
  * the `paper_claim` block (doc comment, statement and body) never mentions `formal_claim`;
  * the proof of `intended_correspondence` does not use rfl, Iff.rfl, Iff.intro id id or ⟨id, id⟩;
  * the doc comment of `paper_claim` carries a verbatim quote (lines starting with "> "), each line a
    verbatim substring of the source file, and a `Source sha256: <hex>` equal to the source file's hash;
  * truth-gate.lock.json hashes of both statement blocks and of the source match the current text.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SEM = ROOT / "TetherScalingGrid" / "Semantics.lean"
LOCK = ROOT / "truth-gate.lock.json"


def norm_block(text: str, name: str) -> str:
    m = re.search(r"^-- LOCK-BEGIN %s\n(.*?)^-- LOCK-END %s$" % (name, name), text, re.S | re.M)
    if not m:
        raise KeyError(name)
    return "\n".join(l.rstrip() for l in m.group(1).rstrip("\n").split("\n")) + "\n"


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()


def main() -> int:
    args = sys.argv[1:]
    problems = []
    if not SEM.exists():
        print("[FAIL] TetherScalingGrid/Semantics.lean is missing")
        return 1
    text = SEM.read_text(encoding="utf-8")
    try:
        formal = norm_block(text, "formal_claim")
        paper = norm_block(text, "paper_claim")
    except KeyError as e:
        print(f"[FAIL] LOCK-BEGIN/LOCK-END block missing for {e}")
        return 1
    if "--print-hashes" in args:
        print(json.dumps({"formal_claim_sha256": sha(formal), "paper_claim_sha256": sha(paper)}, indent=2))
        return 0
    if not re.search(r"^def formal_claim : Prop :=", formal, re.M):
        problems.append("formal_claim is not declared as 'def formal_claim : Prop :='")
    if not re.search(r"^def paper_claim : Prop :=", paper, re.M):
        problems.append("paper_claim is not declared as 'def paper_claim : Prop :='")
    thm = re.search(r"^theorem intended_correspondence : formal_claim ↔ paper_claim :=(.*?)^end ", text, re.S | re.M)
    if not thm:
        problems.append("theorem intended_correspondence : formal_claim ↔ paper_claim is missing")
        proof = ""
    else:
        proof = thm.group(1)
    code = re.sub(r"/-.*?-/", "", text, flags=re.S)
    if re.search(r"\b(sorry|admit|native_decide|sorryAx)\b", code):
        problems.append("sorry / admit / native_decide found in Semantics.lean")
    if "formal_claim" in paper:
        problems.append("paper_claim block mentions formal_claim (alias / reference is forbidden)")
    if re.search(r"\brfl\b|Iff\.rfl|Iff\.intro id id|⟨id, id⟩", proof):
        problems.append("intended_correspondence is proved by rfl / Iff.rfl / identity (vacuity trap)")
    if proof and "decide" not in proof and "exact" not in proof:
        problems.append("intended_correspondence proof shows no real reasoning (no decide / exact)")
    # doc comment of paper_claim
    lock = json.loads(LOCK.read_text(encoding="utf-8")) if LOCK.exists() else None
    if lock is None:
        problems.append("truth-gate.lock.json is missing")
    doc = re.search(r"(/--.*?-/)\ndef paper_claim", paper, re.S)
    if not doc:
        problems.append("paper_claim has no doc comment")
    else:
        d = doc.group(1)
        src_rel = (lock or {}).get("source", {}).get("path", "README.md")
        src = ROOT / src_rel
        if not src.exists():
            problems.append(f"source file {src_rel} does not exist")
        else:
            src_text = src.read_text(encoding="utf-8")
            quotes = [l[2:] for l in d.split("\n") if l.startswith("> ")]
            if not quotes:
                problems.append("paper_claim doc comment has no verbatim quote lines ('> ...')")
            for q in quotes:
                if q not in src_text:
                    problems.append(f"quote line is not a verbatim substring of {src_rel}: {q[:80]}")
            m = re.search(r"Source sha256: ([0-9a-f]{64})", d.replace("`", ""))
            actual = hashlib.sha256(src.read_bytes()).hexdigest()
            if not m:
                problems.append("paper_claim doc comment has no 'Source sha256: <64 hex>'")
            elif m.group(1) != actual:
                problems.append(f"doc-comment source sha256 {m.group(1)} != actual {actual} of {src_rel}")
            if lock and lock.get("source", {}).get("sha256") != actual:
                problems.append("lock source sha256 does not match the source file")
            print(f"quote lines checked: {len(quotes)} (all verbatim substrings of {src_rel}); source sha256 {actual}")
    if lock:
        if lock.get("formal_claim_sha256") != sha(formal):
            problems.append("lock formal_claim_sha256 does not match the current formal_claim text")
        if lock.get("paper_claim_sha256") != sha(paper):
            problems.append("lock paper_claim_sha256 does not match the current paper_claim text")
        tc = (ROOT / "lean-toolchain").read_text().strip()
        if lock.get("toolchain") != tc:
            problems.append(f"lock toolchain {lock.get('toolchain')} != lean-toolchain {tc}")
        approved = lock.get("approver") is not None and lock.get("status") == "APPROVED"
        if "--require-approval" in args and not approved:
            problems.append(f"lock is not approved by the author (status={lock.get('status')}, approver={lock.get('approver')})")
        if not approved:
            print(f"[NOTE] lock status {lock.get('status')}: the author has NOT approved the paper_claim transcription")
    if problems:
        for p in problems:
            print("[FAIL] " + p)
        return 1
    print("[PASS] verify_lock: Semantics.lean + truth-gate.lock.json consistent (formal_claim sha256 "
          + sha(formal)[:16] + "…, paper_claim sha256 " + sha(paper)[:16] + "…)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
