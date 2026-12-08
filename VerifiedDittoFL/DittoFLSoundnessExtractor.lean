import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum

namespace VerifiedDittoFL.DittoFLSoundnessExtractor

/-- Population-weighted global model for a `90%` majority at optimum `1` and a
`10%` minority at optimum `-1`: `w = 0.9 · 1 + 0.1 · (-1) = 4/5`. -/
def w_glob : ℚ := 4 / 5

/-- Squared loss of the global model on the minority optimum `-1`. -/
lemma minority_squared_loss_at_global :
    (w_glob - (-1)) ^ 2 = (9 / 5) ^ 2 := by
  unfold w_glob
  norm_num

/-- Eighty-one times the squared loss of the global model on the majority optimum `1`. -/
lemma majority_squared_loss_scaled_by_81 :
    81 * ((w_glob - 1) ^ 2) = (9 / 5) ^ 2 := by
  unfold w_glob
  norm_num

/-- ICML'21 counterexample: one global model `w = 4/5` (the `90%`/`10%` mixture of
majority optimum `1` and minority optimum `-1`) makes squared loss on the minority
group `81` times the squared loss on the majority group. -/
theorem pure_global_model_creates_81x_minority_vs_majority_loss_disparity :
    let w_glob : ℚ := 4 / 5
    (w_glob - (-1)) ^ 2 = 81 * ((w_glob - 1) ^ 2) := by
  norm_num

end VerifiedDittoFL.DittoFLSoundnessExtractor
