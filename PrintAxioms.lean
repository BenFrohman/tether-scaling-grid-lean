/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
  (ORCID 0009-0006-7068-3718; Independent Researcher, Texas, United States)

Independent double-check of `VerifyAxioms.lean`: the built-in `#print axioms` command is
run explicitly on each explicit target of `VerifyAxioms.lean` (the 19 target theorems and the
corollary `scaling_sign_flip` and `intended_correspondence`). `scripts/check_print_axioms.py` compares the two outputs.
Run: lake env lean PrintAxioms.lean

Prepared with AI assistance from Grok (a writing and checking aid). Benjamin Stanley
Frohman is the sole author. Grok is not an author.
-/

import TetherScalingGrid

#print axioms TetherScalingGrid.data_has_12_rows
#print axioms TetherScalingGrid.every_grid_point_present
#print axioms TetherScalingGrid.all_metrics_positive
#print axioms TetherScalingGrid.loss_collapse_gt_1000
#print axioms TetherScalingGrid.loss_collapse_gt_1076
#print axioms TetherScalingGrid.std_collapse_gt_3000
#print axioms TetherScalingGrid.untethered_loss_increases_in_m
#print axioms TetherScalingGrid.tethered_loss_decreases_in_m
#print axioms TetherScalingGrid.untethered_std_increases_in_m
#print axioms TetherScalingGrid.tethered_std_decreases_in_m
#print axioms TetherScalingGrid.mean_sq_ol_reduced
#print axioms TetherScalingGrid.mean_sq_ol_reduced_by_11pct
#print axioms TetherScalingGrid.mean_sq_ol_decreases_in_m
#print axioms TetherScalingGrid.cv_reduced
#print axioms TetherScalingGrid.alpha_sensitivity_untethered
#print axioms TetherScalingGrid.alpha_sensitivity_tethered
#print axioms TetherScalingGrid.var_sq_ol_increases_at_64_13
#print axioms TetherScalingGrid.var_sq_ol_increases_at_96_13
#print axioms TetherScalingGrid.var_sq_ol_decreases_elsewhere
#print axioms TetherScalingGrid.scaling_sign_flip
#print axioms TetherScalingGrid.intended_correspondence
