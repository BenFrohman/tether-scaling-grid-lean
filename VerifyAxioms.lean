/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
  (ORCID 0009-0006-7068-3718; Independent Researcher, Texas, United States)

Axiom check for every theorem and definition in the namespace `TetherScalingGrid`.
Run: lake env lean VerifyAxioms.lean   (exit code 0 only if every target passes).

Prepared with AI assistance from Grok (a writing and checking aid). Benjamin Stanley
Frohman is the sole author. Grok is not an author.
-/

import Lean
import TetherScalingGrid

open Lean Elab Command

/-- Allowed axioms: the three standard ones. -/
def allowedAxioms : List Name := [`propext, `Classical.choice, `Quot.sound]

/-- The 19 target theorems of FORMALIZATION_BRIEF.md (items 1-8 and 10-18). -/
def targetTheorems : List Name :=
  [`TetherScalingGrid.data_has_12_rows,
   `TetherScalingGrid.every_grid_point_present,
   `TetherScalingGrid.all_metrics_positive,
   `TetherScalingGrid.loss_collapse_gt_1000,
   `TetherScalingGrid.loss_collapse_gt_1076,
   `TetherScalingGrid.std_collapse_gt_3000,
   `TetherScalingGrid.untethered_loss_increases_in_m,
   `TetherScalingGrid.tethered_loss_decreases_in_m,
   `TetherScalingGrid.untethered_std_increases_in_m,
   `TetherScalingGrid.tethered_std_decreases_in_m,
   `TetherScalingGrid.mean_sq_ol_reduced,
   `TetherScalingGrid.mean_sq_ol_reduced_by_11pct,
   `TetherScalingGrid.mean_sq_ol_decreases_in_m,
   `TetherScalingGrid.cv_reduced,
   `TetherScalingGrid.alpha_sensitivity_untethered,
   `TetherScalingGrid.alpha_sensitivity_tethered,
   `TetherScalingGrid.var_sq_ol_increases_at_64_13,
   `TetherScalingGrid.var_sq_ol_increases_at_96_13,
   `TetherScalingGrid.var_sq_ol_decreases_elsewhere]

/-- Corollary (brief item 9): the conjunction of two targets. -/
def corollaryTheorems : List Name :=
  [`TetherScalingGrid.scaling_sign_flip]

/-- The Truth Gate correspondence theorem (`Semantics.lean`). -/
def correspondenceTheorems : List Name :=
  [`TetherScalingGrid.intended_correspondence]

/-- A name is a user-facing theorem or definition of this package. -/
def isPackageDecl (env : Environment) (n : Name) : Bool :=
  (`TetherScalingGrid).isPrefixOf n && !n.isInternal && !n.isInternalDetail &&
  match env.find? n with
  | some (.thmInfo _) => true
  | some (.defnInfo _) => true
  | _ => false

elab "#verify_axioms" : command => do
  let env ← getEnv
  let explicit := targetTheorems ++ corollaryTheorems ++ correspondenceTheorems
  let mut failed : Nat := 0
  -- 1. every explicit target must exist, be a theorem, and use only allowed axioms
  for n in explicit do
    match env.find? n with
    | some (.thmInfo _) => pure ()
    | _ =>
      logError m!"[FAIL] {n}: not found as a theorem"
      failed := failed + 1
      continue
    let axs ← liftCoreM (collectAxioms n)
    let bad := axs.filter (fun a => !allowedAxioms.contains a)
    if bad.isEmpty then
      logInfo m!"[PASS] {n}  axioms: {axs.toList}"
    else
      logError m!"[FAIL] {n}: non-standard axioms {bad.toList}"
      failed := failed + 1
  -- 2. every other package declaration (theorems and definitions) must also be standard-only
  let rest := ((env.constants.toList.map (·.1)).filter
    (fun n => isPackageDecl env n && !explicit.contains n)).toArray.qsort
    (fun a b => a.toString < b.toString)
  for n in rest do
    let axs ← liftCoreM (collectAxioms n)
    let bad := axs.filter (fun a => !allowedAxioms.contains a)
    if bad.isEmpty then
      logInfo m!"[PASS] {n}  axioms: {axs.toList}"
    else
      logError m!"[FAIL] {n}: non-standard axioms {bad.toList}"
      failed := failed + 1
  if failed == 0 then
    logInfo m!"[PASS] all targets: standard axioms only ({targetTheorems.length} targets, {corollaryTheorems.length} corollary, {rest.size} other declarations)"
  else
    throwError "[FAIL] {failed} target(s) failed"

#verify_axioms
