# Truth Gate

This is the first file every agent and reviewer reads before touching a Lean obligation or writing
a public claim about it. Nothing is published, cited or claimed as proved unless the gate passes.

## The vacuity trap

A claim is written in English, so Lean can compare it with what was proved only once the English
claim is itself written in Lean. If `paper_claim` is defined as `formal_claim`, unfolds to it, or is
merely an alias, then `intended_correspondence : formal_claim ↔ paper_claim` is `Iff.rfl`: it proves
nothing and the gate would pass anything. That is forbidden.

## The rule

* `TetherScalingGrid/Semantics.lean` holds `formal_claim` (what the Lean development proves, over the
  Lean definitions), `paper_claim` (an independent literal transcription of the English claim, written
  directly over the raw 10^20-scaled numerals and never mentioning `formal_claim`) and
  `theorem intended_correspondence : formal_claim ↔ paper_claim`, proved by real reasoning (not `rfl`),
  with the standard axioms only and no `sorry`, `admit` or `native_decide`.
* The doc comment of `paper_claim` carries the verbatim English quote (lines starting with `> `), the
  source file path and its sha256, and the section. Every quote line must be a verbatim substring of the
  source file. The source here is `README.md` (no separate preprint draft existed when the lock was
  written); when a preprint exists, the lock must be re-made against it with the author's approval.
* Conditional results keep their hypotheses explicit on both sides; the honest caveats (here:
  `var_sq_ol` increases at (64, 1.3) and (96, 1.3)) stay inside both claims and are never dropped.
* `truth-gate.lock.json` stores the sha256 of both statement blocks (the text between the
  `-- LOCK-BEGIN` / `-- LOCK-END` markers in `Semantics.lean`, trailing whitespace stripped), the source
  sha256, the base commit, the toolchain and the approver. Changing a locked statement needs the author's
  explicit approval and a new lock.
* `scripts/verify-lock.sh` (workflow `truth-gate`, on push and pull request to main) fails on: sorry or
  admit; nonstandard axioms in `#print axioms intended_correspondence` and every public theorem; a missing
  `Semantics.lean` or correspondence; a `paper_claim` that mentions `formal_claim`; a correspondence
  proved by `rfl` / `Iff.rfl`; a missing quote or sha256; a lock hash mismatch; a failed or warning
  `lake build`.
* Approval: the approval of the `paper_claim` transcription is recorded in the lock (`"approver"`,
  `"approval_basis"`, `"status": "APPROVED"`). Status values are `AWAITING_AUTHOR_APPROVAL` (the gate
  checks consistency only) and `APPROVED`. This lock was approved on 2026-12-15 under the owner's standing
  publication rule, after the paper was verified to match the statements proved here.
  `bash scripts/verify-lock.sh --require-approval` fails unless the lock is approved; the workflow
  `truth-gate` and `rebuild.sh` both use it.

## What the kernel does and does not certify

The kernel certifies that the proofs inhabit the locked propositions. Whether `paper_claim` is a
faithful transcription of the English quote is a judgment that needs the author's (or an independent
reviewer's) sign-off; the equivalence here is between two decidable statements about 12 recorded rows,
so it detects a wrong numeral or a drifted statement, not a mistranslation of the English.
