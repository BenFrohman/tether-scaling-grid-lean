/-
Copyright (c) 2026 Benjamin Stanley Frohman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Benjamin Stanley Frohman
  (ORCID 0009-0006-7068-3718; Independent Researcher, Texas, United States)

The 12 recorded rows of `data/tether_scaling_grid.json` (SHA-256
7db3944c701a94f3bfe49eabaa41cfb4e2f09a1e22d7a134fc4175ce64be82de, 2496 bytes), stored exactly.

Encoding (exact, zero rounding): every metric is stored as a natural number equal to the JSON
decimal literal multiplied by 10^20 (every literal has at most 19 decimals). `alpha` is stored as
alpha * 10 and `tether` as tether * 100. `scripts/check_json_table.py` checks every entry of this
table against the raw JSON file in CI.

Prepared with AI assistance from Grok (a writing and checking aid). Benjamin Stanley
Frohman is the sole author. Grok is not an author.
-/

namespace TetherScalingGrid

/-- One recorded row. Metrics are the JSON decimal literal times 10^20. -/
structure Row where
  /-- representation dimension -/
  m : Nat
  /-- power-law exponent alpha, times 10 -/
  alpha : Nat
  /-- tether coefficient, times 100 -/
  tether : Nat
  /-- mean test reconstruction MSE over 2 seeds, times 10^20 -/
  avg_loss : Nat
  /-- population std of the test MSE over 2 seeds, times 10^20 -/
  std_loss : Nat
  /-- mean squared off-diagonal cosine, times 10^20 -/
  mean_sq_ol : Nat
  /-- variance of the squared off-diagonal cosines, times 10^20 -/
  var_sq_ol : Nat
  deriving Repr, DecidableEq

/-- The 12 rows, in the order of the JSON file. -/
def data : List Row := [
  { m := 32, alpha := 9, tether := 0,
    avg_loss := 385359918212890620000000,
    std_loss := 187152532958984380000000,
    mean_sq_ol := 4377844370901584600,
    var_sq_ol := 385024468414485450 },
  { m := 32, alpha := 9, tether := 5,
    avg_loss := 357965874671936040000,
    std_loss := 48366141319274900000,
    mean_sq_ol := 3710759617388248400,
    var_sq_ol := 282486900687217700 },
  { m := 32, alpha := 13, tether := 0,
    avg_loss := 2699890722656250000000000,
    std_loss := 1041940136718750000000000,
    mean_sq_ol := 5444178916513920000,
    var_sq_ol := 744728837162256200 },
  { m := 32, alpha := 13, tether := 5,
    avg_loss := 769096708297729500000,
    std_loss := 57016515731811520000,
    mean_sq_ol := 3553118184208870000,
    var_sq_ol := 585156213492155100 },
  { m := 64, alpha := 9, tether := 0,
    avg_loss := 1066792309570312500000000,
    std_loss := 648086401367187500000000,
    mean_sq_ol := 2845696359872818000,
    var_sq_ol := 187784625450149180 },
  { m := 64, alpha := 9, tether := 5,
    avg_loss := 65161541104316710000,
    std_loss := 6854680180549622000,
    mean_sq_ol := 2412484027445316300,
    var_sq_ol := 156140211038291450 },
  { m := 64, alpha := 13, tether := 0,
    avg_loss := 6856724023437500000000000,
    std_loss := 1780322070312500000000000,
    mean_sq_ol := 2849323395639658000,
    var_sq_ol := 321008008904755100 },
  { m := 64, alpha := 13, tether := 5,
    avg_loss := 76882034540176390000,
    std_loss := 2727591991424560500,
    mean_sq_ol := 2406467311084270500,
    var_sq_ol := 462951464578509300 },
  { m := 96, alpha := 9, tether := 0,
    avg_loss := 1576154907226562500000000,
    std_loss := 1000112084960937500000000,
    mean_sq_ol := 2151073608547449000,
    var_sq_ol := 117910443805158140 },
  { m := 96, alpha := 9, tether := 5,
    avg_loss := 26101648062467575000,
    std_loss := 2533132582902908300,
    mean_sq_ol := 1815204042941332000,
    var_sq_ol := 111354299588128920 },
  { m := 96, alpha := 13, tether := 0,
    avg_loss := 12997545312500000000000000,
    std_loss := 3167615625000000000000000,
    mean_sq_ol := 2030267845839262000,
    var_sq_ol := 213764497311785800 },
  { m := 96, alpha := 13, tether := 5,
    avg_loss := 27034147083759310000,
    std_loss := 899790227413177500,
    mean_sq_ol := 1797704119235277200,
    var_sq_ol := 293749140109866860 }
]

/-- The row at grid point `(m, a, t)` (a = alpha * 10, t = tether * 100). -/
def get (m a t : Nat) : Option Row :=
  data.find? (fun r => r.m == m && r.alpha == a && r.tether == t)

/-- `avg_loss` at `(m, a, t)`, times 10^20. -/
def avg (m a t : Nat) : Nat := ((get m a t).map (·.avg_loss)).getD 0
/-- `std_loss` at `(m, a, t)`, times 10^20. -/
def std (m a t : Nat) : Nat := ((get m a t).map (·.std_loss)).getD 0
/-- `mean_sq_ol` at `(m, a, t)`, times 10^20. -/
def ol (m a t : Nat) : Nat := ((get m a t).map (·.mean_sq_ol)).getD 0
/-- `var_sq_ol` at `(m, a, t)`, times 10^20. -/
def vr (m a t : Nat) : Nat := ((get m a t).map (·.var_sq_ol)).getD 0

/-- The three representation dimensions. -/
def ms : List Nat := [32, 64, 96]
/-- The two alphas, times 10. -/
def alphas : List Nat := [9, 13]
/-- The two tether values, times 100. -/
def tethers : List Nat := [0, 5]
/-- The six `(m, alpha * 10)` pairs. -/
def pairs : List (Nat × Nat) := ms.flatMap (fun m => alphas.map (fun a => (m, a)))

end TetherScalingGrid
