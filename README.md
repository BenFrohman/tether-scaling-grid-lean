# tether-scaling-grid-lean

[![ci](https://github.com/BenFrohman/tether-scaling-grid-lean/actions/workflows/ci.yml/badge.svg)](https://github.com/BenFrohman/tether-scaling-grid-lean/actions/workflows/ci.yml)
[![Lean header](https://github.com/BenFrohman/tether-scaling-grid-lean/actions/workflows/lean-header.yml/badge.svg)](https://github.com/BenFrohman/tether-scaling-grid-lean/actions/workflows/lean-header.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
[![Lean 4](https://img.shields.io/badge/Lean%204-v4.34.1-blueviolet.svg)](lean-toolchain)
[![ORCID](https://img.shields.io/badge/ORCID-0009--0006--7068--3718-a6ce39.svg)](https://orcid.org/0009-0006-7068-3718)

Zero-dependency Lean 4 core package (no Mathlib, no `require`). It embeds the 12 recorded rows of the Tether scaling grid exactly, and proves 19 target theorems about them, plus one corollary, by the kernel `decide` procedure. Every one of the 20 theorems is kernel-checked with **no axioms at all** (not even the standard ones), and CI replays every module with `leanchecker`.

Author: Benjamin Stanley Frohman (ORCID [0009-0006-7068-3718](https://orcid.org/0009-0006-7068-3718)), Independent Researcher, Texas, United States.

Copyright (c) 2026 Benjamin Stanley Frohman

AI-assistance disclosure: this repository was prepared with AI assistance from Grok. Benjamin Stanley Frohman is the sole author. Grok is not an author or co-author.

## Dataset and provenance

* `data/tether_scaling_grid.json`: 2,496 bytes, no trailing newline, SHA-256 `7db3944c701a94f3bfe49eabaa41cfb4e2f09a1e22d7a134fc4175ce64be82de` (checked in CI against `data/tether_scaling_grid.sha256`). It is byte-for-byte `light_results.json`, the output of `light_tether_test.py` (two identical copies on Google Drive, created Jul 6 and Jul 7, 2026).
* `sources/light_tether_test.py`: the generating script, included for provenance only, SHA-256 `12e3a748edcff17d8d1c3285deb3df133c4019d10bd82b0590f5694eb134de97`. It was not re-run for this repository; the attribution rests on the matching keys, grid, file name and Drive timestamps.
* Experiment (from the script): a toy linear superposition model, `W` of shape (200, m), reconstruction `x @ (W @ W.T)`, sparse power-law features p_i ∝ 1/i^alpha, Adam (lr 0.02, 800 epochs), weight decay **-0.8**, and the tether penalty `tether * (norm_var + var_sq_ol + 5 (mean_sq_ol - 1/m)^2)`. Grid: m ∈ {32, 64, 96}, alpha ∈ {0.9, 1.3}, tether ∈ {0.0, 0.05}, 2 seeds per cell. `avg_loss` is the mean test reconstruction MSE over the 2 seeds, `std_loss` its population std, `mean_sq_ol` / `var_sq_ol` the mean / variance of the squared off-diagonal cosines between the normalized rows of `W`, averaged over the seeds.

| # | m | alpha | tether | avg_loss | std_loss | mean_sq_ol | var_sq_ol |
|---|---|---|---|---|---|---|---|
| 1 | 32 | 0.9 | 0.0 | 3853.5991821289062 | 1871.5253295898438 | 0.043778443709015846 | 0.0038502446841448545 |
| 2 | 32 | 0.9 | 0.05 | 3.5796587467193604 | 0.483661413192749 | 0.037107596173882484 | 0.002824869006872177 |
| 3 | 32 | 1.3 | 0.0 | 26998.9072265625 | 10419.4013671875 | 0.0544417891651392 | 0.007447288371622562 |
| 4 | 32 | 1.3 | 0.05 | 7.690967082977295 | 0.5701651573181152 | 0.0355311818420887 | 0.005851562134921551 |
| 5 | 64 | 0.9 | 0.0 | 10667.923095703125 | 6480.864013671875 | 0.02845696359872818 | 0.0018778462545014918 |
| 6 | 64 | 0.9 | 0.05 | 0.6516154110431671 | 0.06854680180549622 | 0.024124840274453163 | 0.0015614021103829145 |
| 7 | 64 | 1.3 | 0.0 | 68567.240234375 | 17803.220703125 | 0.02849323395639658 | 0.003210080089047551 |
| 8 | 64 | 1.3 | 0.05 | 0.7688203454017639 | 0.027275919914245605 | 0.024064673110842705 | 0.004629514645785093 |
| 9 | 96 | 0.9 | 0.0 | 15761.549072265625 | 10001.120849609375 | 0.02151073608547449 | 0.0011791044380515814 |
| 10 | 96 | 0.9 | 0.05 | 0.26101648062467575 | 0.025331325829029083 | 0.01815204042941332 | 0.0011135429958812892 |
| 11 | 96 | 1.3 | 0.0 | 129975.453125 | 31676.15625 | 0.02030267845839262 | 0.002137644973117858 |
| 12 | 96 | 1.3 | 0.05 | 0.2703414708375931 | 0.008997902274131775 | 0.017977041192352772 | 0.0029374914010986686 |

Encoding in `TetherScalingGrid/Data.lean`: each metric is the JSON decimal literal times 10^20, an exact natural number (every literal has at most 19 decimals); alpha is stored times 10 and tether times 100. `scripts/check_json_table.py` parses the raw JSON with `Decimal`, multiplies by 10^20 exactly, and checks all 12 rows × 4 metrics (and m, alpha, tether) against the Lean table in CI.

## The certified theorems (`TetherScalingGrid/Theorems.lean`)

Notation: `avg m a t`, `std m a t`, `ol m a t`, `vr m a t` are avg_loss, std_loss, mean_sq_ol, var_sq_ol (×10^20) at m, alpha = a/10, tether = t/100; `t = 0` is tether off, `t = 5` is tether 0.05. `pairs` is the six (m, alpha) pairs. Ratios are stated cross-multiplied.

| # | Theorem | Statement (on the 12 recorded rows) |
|---|---|---|
| 1 | `data_has_12_rows` | the table has exactly 12 rows |
| 2 | `every_grid_point_present` | each of the 12 (m, alpha, tether) grid points occurs in exactly one row |
| 3 | `all_metrics_positive` | every recorded metric is > 0 |
| 4 | `loss_collapse_gt_1000` | ∀ pair, 1000 · avg(on) < avg(off) |
| 5 | `loss_collapse_gt_1076` | ∀ pair, 1076 · avg(on) < avg(off) |
| 6 | `std_collapse_gt_3000` | ∀ pair, 3000 · std(on) < std(off) |
| 7 | `untethered_loss_increases_in_m` | ∀ alpha, avg(32) < avg(64) < avg(96) with tether off |
| 8 | `tethered_loss_decreases_in_m` | ∀ alpha, avg(96) < avg(64) < avg(32) with tether 0.05 |
| 10 | `untethered_std_increases_in_m` | ∀ alpha, std(32) < std(64) < std(96) with tether off |
| 11 | `tethered_std_decreases_in_m` | ∀ alpha, std(96) < std(64) < std(32) with tether 0.05 |
| 12 | `mean_sq_ol_reduced` | ∀ pair, ol(on) < ol(off) |
| 13 | `mean_sq_ol_reduced_by_11pct` | ∀ pair, 11 · ol(off) ≤ 100 · (ol(off) − ol(on)) |
| 14 | `mean_sq_ol_decreases_in_m` | ∀ alpha, ∀ tether, ol(96) < ol(64) < ol(32) |
| 15 | `cv_reduced` | ∀ pair, std(on) · avg(off) < std(off) · avg(on) (lower std/avg with the tether) |
| 16 | `alpha_sensitivity_untethered` | ∀ m, 6 · avg(alpha 0.9) < avg(alpha 1.3) with tether off |
| 17 | `alpha_sensitivity_tethered` | ∀ m, 10 · avg(alpha 1.3) < 22 · avg(alpha 0.9) with tether 0.05 |
| 18a | `var_sq_ol_increases_at_64_13` | caveat: vr(64, 1.3, off) < vr(64, 1.3, on) |
| 18b | `var_sq_ol_increases_at_96_13` | caveat: vr(96, 1.3, off) < vr(96, 1.3, on) |
| 18c | `var_sq_ol_decreases_elsewhere` | vr(on) < vr(off) at (32, 0.9), (32, 1.3), (64, 0.9), (96, 0.9) |
| 9 (corollary) | `scaling_sign_flip` | the conjunction of 7 and 8: loss increases with m without the tether and decreases with m with it, at both alphas |

The numbering follows `FORMALIZATION_BRIEF.md` (items 1–18; item 9 is the corollary). The optional per-row exact-value theorems of brief item 19 are replaced by the CI script `scripts/check_json_table.py`, which checks every table entry against the raw JSON.

## What is and is not proved

* **Proved:** the 19 target theorems and the corollary above certify exact arithmetic properties of the 12 recorded rows in `data/tether_scaling_grid.json`, encoded as exact integers scaled by 10^20. On this grid, switching the tether (0.05) on lowers the test loss by more than a factor of 1076 (over three orders of magnitude) and its seed std by more than a factor of 3000 at every (m, alpha) pair, and the m-scaling of the loss flips sign: strictly increasing in m without the tether, strictly decreasing in m with it, at both alphas.
* The dataset comes from a **2-seed toy linear superposition model** (200 features, m ∈ {32, 64, 96}, alpha ∈ {0.9, 1.3}, **negative weight decay -0.8**). The theorems are about the recorded numbers; they do not certify that a re-run reproduces them, and with 2 seeds the std and CV statements are descriptive.
* **`var_sq_ol` is NOT uniformly reduced:** with the tether it increases at (64, 1.3) (+44.22%) and at (96, 1.3) (+37.42%). Both increases are certified as the caveat theorems `var_sq_ol_increases_at_64_13` and `var_sq_ol_increases_at_96_13`; the claim "the tether reduces overlap variance" is false on this grid.
* Nothing in the Lean code proves a general analytic loss bound, that the tether term implies any loss bound, or a `1/m` scaling law beyond these 12 recorded rows. (On this grid the tethered loss falls faster than 1/m; that is an observation about the numbers, not a theorem here.) No claim is made about Navier–Stokes, neural scaling theory in general, or any prize problem.
* This repository is separate from [`BenFrohman/frohmanian-tether-discrete-scaling-proximity`](https://github.com/BenFrohman/frohmanian-tether-discrete-scaling-proximity), which concerns a different, larger run (`scaled_tether_experiment.py`: 512 features, 3 seeds, other alphas and tether values).

## Reproduce

Requires [elan](https://github.com/leanprover/elan). No Mathlib and no other dependency. Lean toolchain: `leanprover/lean4:v4.34.1` (pinned in `lean-toolchain`).

```bash
git clone https://github.com/BenFrohman/tether-scaling-grid-lean && cd tether-scaling-grid-lean && bash rebuild.sh
```

`rebuild.sh` runs `lake build` (no warnings allowed), `sha256sum -c data/tether_scaling_grid.sha256`, `scripts/check_json_table.py`, `scripts/check_banned.sh` (fails on `sorry`, `admit`, `native_decide`, `axiom` declarations, `warn.sorry`, `implemented_by`, `extern`), the `leanchecker` kernel replay of `TetherScalingGrid.Data`, `TetherScalingGrid.Theorems` and `TetherScalingGrid`, `VerifyAxioms.lean` (prints `[PASS]` for every theorem and definition in the namespace `TetherScalingGrid`, fails on any axiom outside `propext`, `Classical.choice`, `Quot.sound`), `PrintAxioms.lean` (`#print axioms` on every explicit target), `scripts/check_print_axioms.py` (cross-checks the two outputs: identical theorem sets, identical axiom sets, no `sorryAx`), and `scripts/lean_header.py`.

The CI job `ci` runs the same checks on every push and uploads the artifact `lean-verification-bundle-<commit>` with all logs, `lake-manifest.json` and its SHA-256, the dataset and its SHA-256, and a `kernel-certificate.txt` generated by the run. The axiom table is generated by CI; it is not hand-written here.

## Truth Gate (semantics lock)

`TetherScalingGrid/Semantics.lean` holds `formal_claim` (what the Lean development proves, stated over the Lean definitions), `paper_claim` (an independent, literal Lean transcription, written directly over the raw 10^20-scaled table values, of the statements in the two sections above) and `theorem intended_correspondence : formal_claim ↔ paper_claim`. `truth-gate.lock.json` records the hashes of both statements and of the source file. The lock status is `APPROVED`, recorded on 2026-12-15 under the owner's standing publication rule, after the paper was verified to match the statements proved in this repository. See `TRUTH_GATE.md`; the workflow `truth-gate` runs `scripts/verify-lock.sh --require-approval` on every push and pull request.

## License and copyright

Copyright (c) 2026 Benjamin Stanley Frohman

Licensed under Apache-2.0 (see `LICENSE` and `NOTICE`).
