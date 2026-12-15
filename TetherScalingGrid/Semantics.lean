/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
  (ORCID 0009-0006-7068-3718; Independent Researcher, Texas, United States)

Truth Gate semantics lock: `formal_claim` (what the Lean development proves), `paper_claim` (an
independent literal transcription of the English claim) and `intended_correspondence`. The lock is
APPROVED, recorded 2026-12-15 under the owner's standing publication rule (see `truth-gate.lock.json` and `TRUTH_GATE.md`). The two statements between
the LOCK markers are hashed into `truth-gate.lock.json` by `scripts/verify_lock.py`.

Prepared with AI assistance from Grok (a writing and checking aid). Benjamin Stanley
Frohman is the sole author. Grok is not an author.
-/

import TetherScalingGrid.Data
import TetherScalingGrid.Theorems

namespace TetherScalingGrid

-- LOCK-BEGIN formal_claim
/-- **Formal claim**: the conjunction of the statements of the 19 target theorems of
`TetherScalingGrid/Theorems.lean`, stated over the Lean definitions `data`, `avg`, `std`, `ol`, `vr`,
`pairs`, `alphas`, `tethers`, `ms` (items 1-8 and 10-18 of the brief). -/
def formal_claim : Prop :=
  data.length = 12 ∧
  (∀ p ∈ pairs, ∀ t ∈ tethers,
      (data.filter (fun r => r.m == p.1 && r.alpha == p.2 && r.tether == t)).length = 1) ∧
  (∀ r ∈ data, 0 < r.avg_loss ∧ 0 < r.std_loss ∧ 0 < r.mean_sq_ol ∧ 0 < r.var_sq_ol) ∧
  (∀ p ∈ pairs, 1000 * avg p.1 p.2 5 < avg p.1 p.2 0) ∧
  (∀ p ∈ pairs, 1076 * avg p.1 p.2 5 < avg p.1 p.2 0) ∧
  (∀ p ∈ pairs, 3000 * std p.1 p.2 5 < std p.1 p.2 0) ∧
  (∀ a ∈ alphas, avg 32 a 0 < avg 64 a 0 ∧ avg 64 a 0 < avg 96 a 0) ∧
  (∀ a ∈ alphas, avg 96 a 5 < avg 64 a 5 ∧ avg 64 a 5 < avg 32 a 5) ∧
  (∀ a ∈ alphas, std 32 a 0 < std 64 a 0 ∧ std 64 a 0 < std 96 a 0) ∧
  (∀ a ∈ alphas, std 96 a 5 < std 64 a 5 ∧ std 64 a 5 < std 32 a 5) ∧
  (∀ p ∈ pairs, ol p.1 p.2 5 < ol p.1 p.2 0) ∧
  (∀ p ∈ pairs, 11 * ol p.1 p.2 0 ≤ 100 * (ol p.1 p.2 0 - ol p.1 p.2 5)) ∧
  (∀ a ∈ alphas, ∀ t ∈ tethers, ol 96 a t < ol 64 a t ∧ ol 64 a t < ol 32 a t) ∧
  (∀ p ∈ pairs, std p.1 p.2 5 * avg p.1 p.2 0 < std p.1 p.2 0 * avg p.1 p.2 5) ∧
  (∀ m ∈ ms, 6 * avg m 9 0 < avg m 13 0) ∧
  (∀ m ∈ ms, 10 * avg m 13 5 < 22 * avg m 9 5) ∧
  vr 64 13 0 < vr 64 13 5 ∧
  vr 96 13 0 < vr 96 13 5 ∧
  (∀ p ∈ [(32, 9), (32, 13), (64, 9), (96, 9)], vr p.1 p.2 5 < vr p.1 p.2 0)
-- LOCK-END formal_claim

-- LOCK-BEGIN paper_claim
/-- **Paper claim** (independent literal Lean transcription; it does not mention the formal side).

Source file: `README.md` of this repository at the commit of this file (sections "The certified
theorems" and "What is and is not proved"). No separate preprint draft existed on the box when this
lock was written. Source sha256: `e0584a723a83dfba4162870b64adeeecae7378ee4f0da0c044dabe3ecdbe8204`.
Section: README "What is and is not proved" (first bullet and the `var_sq_ol` bullet) and the
table of theorems in README "The certified theorems" (rows 1-18c; the corollary row 9 is the conjunction
of rows 7 and 8, so it is covered by (7) and (8)).

Verbatim English quote (each line below is a verbatim substring of `README.md`, checked by
`scripts/verify_lock.py`):

> On this grid, switching the tether (0.05) on lowers the test loss by more than a factor of 1076 (over three orders of magnitude) and its seed std by more than a factor of 3000 at every (m, alpha) pair, and the m-scaling of the loss flips sign: strictly increasing in m without the tether, strictly decreasing in m with it, at both alphas.
> **`var_sq_ol` is NOT uniformly reduced:** with the tether it increases at (64, 1.3)
> at (96, 1.3)
> the claim "the tether reduces overlap variance" is false on this grid.
> | 1 | `data_has_12_rows` | the table has exactly 12 rows |
> | 2 | `every_grid_point_present` | each of the 12 (m, alpha, tether) grid points occurs in exactly one row |
> | 3 | `all_metrics_positive` | every recorded metric is > 0 |
> | 4 | `loss_collapse_gt_1000` | ∀ pair, 1000 · avg(on) < avg(off) |
> | 5 | `loss_collapse_gt_1076` | ∀ pair, 1076 · avg(on) < avg(off) |
> | 6 | `std_collapse_gt_3000` | ∀ pair, 3000 · std(on) < std(off) |
> | 7 | `untethered_loss_increases_in_m` | ∀ alpha, avg(32) < avg(64) < avg(96) with tether off |
> | 8 | `tethered_loss_decreases_in_m` | ∀ alpha, avg(96) < avg(64) < avg(32) with tether 0.05 |
> | 10 | `untethered_std_increases_in_m` | ∀ alpha, std(32) < std(64) < std(96) with tether off |
> | 11 | `tethered_std_decreases_in_m` | ∀ alpha, std(96) < std(64) < std(32) with tether 0.05 |
> | 12 | `mean_sq_ol_reduced` | ∀ pair, ol(on) < ol(off) |
> | 13 | `mean_sq_ol_reduced_by_11pct` | ∀ pair, 11 · ol(off) ≤ 100 · (ol(off) − ol(on)) |
> | 14 | `mean_sq_ol_decreases_in_m` | ∀ alpha, ∀ tether, ol(96) < ol(64) < ol(32) |
> | 15 | `cv_reduced` | ∀ pair, std(on) · avg(off) < std(off) · avg(on) (lower std/avg with the tether) |
> | 16 | `alpha_sensitivity_untethered` | ∀ m, 6 · avg(alpha 0.9) < avg(alpha 1.3) with tether off |
> | 17 | `alpha_sensitivity_tethered` | ∀ m, 10 · avg(alpha 1.3) < 22 · avg(alpha 0.9) with tether 0.05 |
> | 18a | `var_sq_ol_increases_at_64_13` | caveat: vr(64, 1.3, off) < vr(64, 1.3, on) |
> | 18b | `var_sq_ol_increases_at_96_13` | caveat: vr(96, 1.3, off) < vr(96, 1.3, on) |
> | 18c | `var_sq_ol_decreases_elsewhere` | vr(on) < vr(off) at (32, 0.9), (32, 1.3), (64, 0.9), (96, 0.9) |
> | 9 (corollary) | `scaling_sign_flip` | the conjunction of 7 and 8: loss increases with m without the tether and decreases with m with it, at both alphas |

Reading: for the 12 rows recorded in `data/tether_scaling_grid.json` (exact integers = decimal literal
times 10^20; alpha times 10; tether times 100), written out below as explicit numerals: the table is
exactly those 12 rows; the 12 grid points are distinct; all metrics are positive; with tether 0.05
the avg_loss is more than 1076 times smaller (hence more than 1000 times) and the std_loss more than
3000 times smaller at all six (m, alpha) pairs; without the tether avg_loss and std_loss strictly
increase with m and with tether 0.05 they strictly decrease with m (both alphas); mean_sq_ol is lower
with the tether at every pair and by at least 11%, and it strictly decreases with m (both alphas,
both tether values); std/avg is lower with the tether; avg_loss at alpha 1.3 exceeds 6 times that at
alpha 0.9 untethered and is below 2.2 times it tethered; and the caveat: var_sq_ol INCREASES with the
tether at (64, 1.3) and (96, 1.3) and decreases at the other four pairs. Context statements of the
quote (2-seed toy model, weight decay -0.8, the rounded percentages, and the disclaimers that no
general bound or 1/m law is proved) are not formalizable arithmetic and are not part of this
proposition; the disclaimers remain true because nothing beyond these 12 rows is asserted. -/
def paper_claim : Prop :=
  -- (1) the recorded table is exactly these 12 rows, in JSON order (alpha times 10, tether times 100, metrics times 10^20)
  (data =
      [{ m := 32, alpha := 9, tether := 0, avg_loss := 385359918212890620000000,
          std_loss := 187152532958984380000000, mean_sq_ol := 4377844370901584600, var_sq_ol := 385024468414485450 },
       { m := 32, alpha := 9, tether := 5, avg_loss := 357965874671936040000,
          std_loss := 48366141319274900000, mean_sq_ol := 3710759617388248400, var_sq_ol := 282486900687217700 },
       { m := 32, alpha := 13, tether := 0, avg_loss := 2699890722656250000000000,
          std_loss := 1041940136718750000000000, mean_sq_ol := 5444178916513920000, var_sq_ol := 744728837162256200 },
       { m := 32, alpha := 13, tether := 5, avg_loss := 769096708297729500000,
          std_loss := 57016515731811520000, mean_sq_ol := 3553118184208870000, var_sq_ol := 585156213492155100 },
       { m := 64, alpha := 9, tether := 0, avg_loss := 1066792309570312500000000,
          std_loss := 648086401367187500000000, mean_sq_ol := 2845696359872818000, var_sq_ol := 187784625450149180 },
       { m := 64, alpha := 9, tether := 5, avg_loss := 65161541104316710000,
          std_loss := 6854680180549622000, mean_sq_ol := 2412484027445316300, var_sq_ol := 156140211038291450 },
       { m := 64, alpha := 13, tether := 0, avg_loss := 6856724023437500000000000,
          std_loss := 1780322070312500000000000, mean_sq_ol := 2849323395639658000, var_sq_ol := 321008008904755100 },
       { m := 64, alpha := 13, tether := 5, avg_loss := 76882034540176390000,
          std_loss := 2727591991424560500, mean_sq_ol := 2406467311084270500, var_sq_ol := 462951464578509300 },
       { m := 96, alpha := 9, tether := 0, avg_loss := 1576154907226562500000000,
          std_loss := 1000112084960937500000000, mean_sq_ol := 2151073608547449000, var_sq_ol := 117910443805158140 },
       { m := 96, alpha := 9, tether := 5, avg_loss := 26101648062467575000,
          std_loss := 2533132582902908300, mean_sq_ol := 1815204042941332000, var_sq_ol := 111354299588128920 },
       { m := 96, alpha := 13, tether := 0, avg_loss := 12997545312500000000000000,
          std_loss := 3167615625000000000000000, mean_sq_ol := 2030267845839262000, var_sq_ol := 213764497311785800 },
       { m := 96, alpha := 13, tether := 5, avg_loss := 27034147083759310000,
          std_loss := 899790227413177500, mean_sq_ol := 1797704119235277200, var_sq_ol := 293749140109866860 }]) ∧
  -- (2) the grid is m in {32, 64, 96} x alpha in {0.9, 1.3} x tether in {0, 0.05}: twelve distinct points, each in exactly one row
  (data.map (fun r => (r.m, r.alpha, r.tether)) =
      [(32, 9, 0),
       (32, 9, 5),
       (32, 13, 0),
       (32, 13, 5),
       (64, 9, 0),
       (64, 9, 5),
       (64, 13, 0),
       (64, 13, 5),
       (96, 9, 0),
       (96, 9, 5),
       (96, 13, 0),
       (96, 13, 5)]) ∧
  -- (3) every recorded metric is strictly positive
  (0 < 385359918212890620000000) ∧
  (0 < 187152532958984380000000) ∧
  (0 < 4377844370901584600) ∧
  (0 < 385024468414485450) ∧
  (0 < 357965874671936040000) ∧
  (0 < 48366141319274900000) ∧
  (0 < 3710759617388248400) ∧
  (0 < 282486900687217700) ∧
  (0 < 2699890722656250000000000) ∧
  (0 < 1041940136718750000000000) ∧
  (0 < 5444178916513920000) ∧
  (0 < 744728837162256200) ∧
  (0 < 769096708297729500000) ∧
  (0 < 57016515731811520000) ∧
  (0 < 3553118184208870000) ∧
  (0 < 585156213492155100) ∧
  (0 < 1066792309570312500000000) ∧
  (0 < 648086401367187500000000) ∧
  (0 < 2845696359872818000) ∧
  (0 < 187784625450149180) ∧
  (0 < 65161541104316710000) ∧
  (0 < 6854680180549622000) ∧
  (0 < 2412484027445316300) ∧
  (0 < 156140211038291450) ∧
  (0 < 6856724023437500000000000) ∧
  (0 < 1780322070312500000000000) ∧
  (0 < 2849323395639658000) ∧
  (0 < 321008008904755100) ∧
  (0 < 76882034540176390000) ∧
  (0 < 2727591991424560500) ∧
  (0 < 2406467311084270500) ∧
  (0 < 462951464578509300) ∧
  (0 < 1576154907226562500000000) ∧
  (0 < 1000112084960937500000000) ∧
  (0 < 2151073608547449000) ∧
  (0 < 117910443805158140) ∧
  (0 < 26101648062467575000) ∧
  (0 < 2533132582902908300) ∧
  (0 < 1815204042941332000) ∧
  (0 < 111354299588128920) ∧
  (0 < 12997545312500000000000000) ∧
  (0 < 3167615625000000000000000) ∧
  (0 < 2030267845839262000) ∧
  (0 < 213764497311785800) ∧
  (0 < 27034147083759310000) ∧
  (0 < 899790227413177500) ∧
  (0 < 1797704119235277200) ∧
  (0 < 293749140109866860) ∧
  -- (4) loss collapse by a factor greater than 1000 at every (m, alpha) pair: 1000 * avg_loss(0.05) < avg_loss(0)
  (1000 * 357965874671936040000 < 385359918212890620000000) ∧
  (1000 * 769096708297729500000 < 2699890722656250000000000) ∧
  (1000 * 65161541104316710000 < 1066792309570312500000000) ∧
  (1000 * 76882034540176390000 < 6856724023437500000000000) ∧
  (1000 * 26101648062467575000 < 1576154907226562500000000) ∧
  (1000 * 27034147083759310000 < 12997545312500000000000000) ∧
  -- (5) loss collapse by a factor greater than 1076 at every pair
  (1076 * 357965874671936040000 < 385359918212890620000000) ∧
  (1076 * 769096708297729500000 < 2699890722656250000000000) ∧
  (1076 * 65161541104316710000 < 1066792309570312500000000) ∧
  (1076 * 76882034540176390000 < 6856724023437500000000000) ∧
  (1076 * 26101648062467575000 < 1576154907226562500000000) ∧
  (1076 * 27034147083759310000 < 12997545312500000000000000) ∧
  -- (6) std_loss collapse by a factor greater than 3000 at every pair
  (3000 * 48366141319274900000 < 187152532958984380000000) ∧
  (3000 * 57016515731811520000 < 1041940136718750000000000) ∧
  (3000 * 6854680180549622000 < 648086401367187500000000) ∧
  (3000 * 2727591991424560500 < 1780322070312500000000000) ∧
  (3000 * 2533132582902908300 < 1000112084960937500000000) ∧
  (3000 * 899790227413177500 < 3167615625000000000000000) ∧
  -- (7) tether off: avg_loss strictly increases with m (32 < 64 < 96), at alpha 0.9 and at alpha 1.3
  (385359918212890620000000 < 1066792309570312500000000 ∧ 1066792309570312500000000 < 1576154907226562500000000) ∧
  (2699890722656250000000000 < 6856724023437500000000000 ∧ 6856724023437500000000000 < 12997545312500000000000000) ∧
  -- (8) tether 0.05: avg_loss strictly decreases with m (96 < 64 < 32), at alpha 0.9 and at alpha 1.3
  (26101648062467575000 < 65161541104316710000 ∧ 65161541104316710000 < 357965874671936040000) ∧
  (27034147083759310000 < 76882034540176390000 ∧ 76882034540176390000 < 769096708297729500000) ∧
  -- (10) tether off: std_loss strictly increases with m, at both alphas
  (187152532958984380000000 < 648086401367187500000000 ∧ 648086401367187500000000 < 1000112084960937500000000) ∧
  (1041940136718750000000000 < 1780322070312500000000000 ∧ 1780322070312500000000000 < 3167615625000000000000000) ∧
  -- (11) tether 0.05: std_loss strictly decreases with m, at both alphas
  (2533132582902908300 < 6854680180549622000 ∧ 6854680180549622000 < 48366141319274900000) ∧
  (899790227413177500 < 2727591991424560500 ∧ 2727591991424560500 < 57016515731811520000) ∧
  -- (12) mean_sq_ol is lower with the tether at every pair
  (3710759617388248400 < 4377844370901584600) ∧
  (3553118184208870000 < 5444178916513920000) ∧
  (2412484027445316300 < 2845696359872818000) ∧
  (2406467311084270500 < 2849323395639658000) ∧
  (1815204042941332000 < 2151073608547449000) ∧
  (1797704119235277200 < 2030267845839262000) ∧
  -- (13) the reduction of mean_sq_ol is at least 11% at every pair: 11 * off <= 100 * (off - on)
  (11 * 4377844370901584600 ≤ 100 * (4377844370901584600 - 3710759617388248400)) ∧
  (11 * 5444178916513920000 ≤ 100 * (5444178916513920000 - 3553118184208870000)) ∧
  (11 * 2845696359872818000 ≤ 100 * (2845696359872818000 - 2412484027445316300)) ∧
  (11 * 2849323395639658000 ≤ 100 * (2849323395639658000 - 2406467311084270500)) ∧
  (11 * 2151073608547449000 ≤ 100 * (2151073608547449000 - 1815204042941332000)) ∧
  (11 * 2030267845839262000 ≤ 100 * (2030267845839262000 - 1797704119235277200)) ∧
  -- (14) mean_sq_ol strictly decreases with m (96 < 64 < 32), for both alphas and both tether values
  (2151073608547449000 < 2845696359872818000 ∧ 2845696359872818000 < 4377844370901584600) ∧
  (2030267845839262000 < 2849323395639658000 ∧ 2849323395639658000 < 5444178916513920000) ∧
  (1815204042941332000 < 2412484027445316300 ∧ 2412484027445316300 < 3710759617388248400) ∧
  (1797704119235277200 < 2406467311084270500 ∧ 2406467311084270500 < 3553118184208870000) ∧
  -- (15) the ratio std_loss/avg_loss is lower with the tether at every pair, cross-multiplied: std_on * avg_off < std_off * avg_on
  (48366141319274900000 * 385359918212890620000000 < 187152532958984380000000 * 357965874671936040000) ∧
  (57016515731811520000 * 2699890722656250000000000 < 1041940136718750000000000 * 769096708297729500000) ∧
  (6854680180549622000 * 1066792309570312500000000 < 648086401367187500000000 * 65161541104316710000) ∧
  (2727591991424560500 * 6856724023437500000000000 < 1780322070312500000000000 * 76882034540176390000) ∧
  (2533132582902908300 * 1576154907226562500000000 < 1000112084960937500000000 * 26101648062467575000) ∧
  (899790227413177500 * 12997545312500000000000000 < 3167615625000000000000000 * 27034147083759310000) ∧
  -- (16) tether off: avg_loss at alpha 1.3 exceeds 6 times avg_loss at alpha 0.9, at every m
  (6 * 385359918212890620000000 < 2699890722656250000000000) ∧
  (6 * 1066792309570312500000000 < 6856724023437500000000000) ∧
  (6 * 1576154907226562500000000 < 12997545312500000000000000) ∧
  -- (17) tether 0.05: 10 * avg_loss(alpha 1.3) < 22 * avg_loss(alpha 0.9) (ratio below 2.2), at every m
  (10 * 769096708297729500000 < 22 * 357965874671936040000) ∧
  (10 * 76882034540176390000 < 22 * 65161541104316710000) ∧
  (10 * 27034147083759310000 < 22 * 26101648062467575000) ∧
  -- (18) CAVEAT: var_sq_ol INCREASES with the tether at (64, 1.3) and at (96, 1.3); it is lower with the tether at the other four pairs
  (321008008904755100 < 462951464578509300) ∧
  (213764497311785800 < 293749140109866860) ∧
  (282486900687217700 < 385024468414485450) ∧
  (585156213492155100 < 744728837162256200) ∧
  (156140211038291450 < 187784625450149180) ∧
  (111354299588128920 < 117910443805158140)
-- LOCK-END paper_claim

/-- **Intended correspondence.** `mpr` proves the Lean side from the 19 existing theorems; `mp` proves
the numeral side by kernel evaluation of every explicit inequality and of the explicit table equation
(1) against `data`. Neither direction is `Iff.rfl` or `rfl`; the statements are different propositions
(lookups into `data` versus explicit numerals). -/
theorem intended_correspondence : formal_claim ↔ paper_claim := by
  constructor
  · intro _
    unfold paper_claim
    repeat' apply And.intro
    all_goals decide
  · intro _
    exact ⟨data_has_12_rows, every_grid_point_present, all_metrics_positive,
      loss_collapse_gt_1000, loss_collapse_gt_1076, std_collapse_gt_3000,
      untethered_loss_increases_in_m, tethered_loss_decreases_in_m,
      untethered_std_increases_in_m, tethered_std_decreases_in_m,
      mean_sq_ol_reduced, mean_sq_ol_reduced_by_11pct, mean_sq_ol_decreases_in_m,
      cv_reduced, alpha_sensitivity_untethered, alpha_sensitivity_tethered,
      var_sq_ol_increases_at_64_13, var_sq_ol_increases_at_96_13,
      var_sq_ol_decreases_elsewhere⟩

end TetherScalingGrid
