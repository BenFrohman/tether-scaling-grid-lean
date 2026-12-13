/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
  (ORCID 0009-0006-7068-3718; Independent Researcher, Texas, United States)

Exact arithmetic facts about the 12 recorded rows of `data/tether_scaling_grid.json`.
Every statement is about the recorded numbers only (scaled by 10^20, exact), and every proof is
the kernel `decide` procedure on natural numbers. Ratios are stated cross-multiplied, so no
division occurs. Tether off is `t = 0`, tether on (0.05) is `t = 5`.

Prepared with AI assistance from Grok (a writing and checking aid). Benjamin Stanley
Frohman is the sole author. Grok is not an author.
-/

import TetherScalingGrid.Data

namespace TetherScalingGrid

/-- (1) The dataset has exactly 12 rows. -/
theorem data_has_12_rows : data.length = 12 := by decide

/-- (2) Each of the 12 grid points `(m, alpha, tether)` occurs in exactly one row. -/
theorem every_grid_point_present :
    ∀ p ∈ pairs, ∀ t ∈ tethers,
      (data.filter (fun r => r.m == p.1 && r.alpha == p.2 && r.tether == t)).length = 1 := by
  decide

/-- (3) Every recorded metric is strictly positive. -/
theorem all_metrics_positive :
    ∀ r ∈ data, 0 < r.avg_loss ∧ 0 < r.std_loss ∧ 0 < r.mean_sq_ol ∧ 0 < r.var_sq_ol := by
  decide

/-- (4) Switching the tether on lowers avg_loss by a factor greater than 1000 at every pair. -/
theorem loss_collapse_gt_1000 : ∀ p ∈ pairs, 1000 * avg p.1 p.2 5 < avg p.1 p.2 0 := by decide

/-- (5) Switching the tether on lowers avg_loss by a factor greater than 1076 at every pair. -/
theorem loss_collapse_gt_1076 : ∀ p ∈ pairs, 1076 * avg p.1 p.2 5 < avg p.1 p.2 0 := by decide

/-- (6) Switching the tether on lowers std_loss by a factor greater than 3000 at every pair. -/
theorem std_collapse_gt_3000 : ∀ p ∈ pairs, 3000 * std p.1 p.2 5 < std p.1 p.2 0 := by decide

/-- (7) Without the tether, avg_loss strictly increases with m (32 < 64 < 96), at both alphas. -/
theorem untethered_loss_increases_in_m :
    ∀ a ∈ alphas, avg 32 a 0 < avg 64 a 0 ∧ avg 64 a 0 < avg 96 a 0 := by decide

/-- (8) With tether 0.05, avg_loss strictly decreases with m (32 < 64 < 96), at both alphas. -/
theorem tethered_loss_decreases_in_m :
    ∀ a ∈ alphas, avg 96 a 5 < avg 64 a 5 ∧ avg 64 a 5 < avg 32 a 5 := by decide

/-- (9) Sign flip of the m-scaling of avg_loss: increasing in m without the tether, decreasing in m
with tether 0.05, at both alphas (the conjunction of (7) and (8)). -/
theorem scaling_sign_flip :
    (∀ a ∈ alphas, avg 32 a 0 < avg 64 a 0 ∧ avg 64 a 0 < avg 96 a 0) ∧
    (∀ a ∈ alphas, avg 96 a 5 < avg 64 a 5 ∧ avg 64 a 5 < avg 32 a 5) :=
  ⟨untethered_loss_increases_in_m, tethered_loss_decreases_in_m⟩

/-- (10) Without the tether, std_loss strictly increases with m, at both alphas. -/
theorem untethered_std_increases_in_m :
    ∀ a ∈ alphas, std 32 a 0 < std 64 a 0 ∧ std 64 a 0 < std 96 a 0 := by decide

/-- (11) With tether 0.05, std_loss strictly decreases with m, at both alphas. -/
theorem tethered_std_decreases_in_m :
    ∀ a ∈ alphas, std 96 a 5 < std 64 a 5 ∧ std 64 a 5 < std 32 a 5 := by decide

/-- (12) Switching the tether on lowers mean_sq_ol at every pair. -/
theorem mean_sq_ol_reduced : ∀ p ∈ pairs, ol p.1 p.2 5 < ol p.1 p.2 0 := by decide

/-- (13) The reduction of mean_sq_ol is at least 11% at every pair. -/
theorem mean_sq_ol_reduced_by_11pct :
    ∀ p ∈ pairs, 11 * ol p.1 p.2 0 ≤ 100 * (ol p.1 p.2 0 - ol p.1 p.2 5) := by decide

/-- (14) mean_sq_ol strictly decreases with m, for both alphas and both tether values. -/
theorem mean_sq_ol_decreases_in_m :
    ∀ a ∈ alphas, ∀ t ∈ tethers, ol 96 a t < ol 64 a t ∧ ol 64 a t < ol 32 a t := by decide

/-- (15) The coefficient of variation std_loss / avg_loss is lower with the tether at every pair,
cross-multiplied: std_on / avg_on < std_off / avg_off. -/
theorem cv_reduced :
    ∀ p ∈ pairs, std p.1 p.2 5 * avg p.1 p.2 0 < std p.1 p.2 0 * avg p.1 p.2 5 := by decide

/-- (16) Without the tether, avg_loss at alpha 1.3 exceeds 6 times avg_loss at alpha 0.9, at every m. -/
theorem alpha_sensitivity_untethered : ∀ m ∈ ms, 6 * avg m 9 0 < avg m 13 0 := by decide

/-- (17) With tether 0.05, avg_loss at alpha 1.3 is below 2.2 times avg_loss at alpha 0.9, at every m. -/
theorem alpha_sensitivity_tethered : ∀ m ∈ ms, 10 * avg m 13 5 < 22 * avg m 9 5 := by decide

/-- (18a) Caveat: at (m, alpha) = (64, 1.3) the tether INCREASES var_sq_ol. -/
theorem var_sq_ol_increases_at_64_13 : vr 64 13 0 < vr 64 13 5 := by decide

/-- (18b) Caveat: at (m, alpha) = (96, 1.3) the tether INCREASES var_sq_ol. -/
theorem var_sq_ol_increases_at_96_13 : vr 96 13 0 < vr 96 13 5 := by decide

/-- (18c) At the other four pairs the tether lowers var_sq_ol. -/
theorem var_sq_ol_decreases_elsewhere :
    ∀ p ∈ [(32, 9), (32, 13), (64, 9), (96, 9)], vr p.1 p.2 5 < vr p.1 p.2 0 := by decide

end TetherScalingGrid
