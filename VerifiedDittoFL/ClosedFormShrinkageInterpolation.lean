import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace VerifiedDittoFL.ClosedFormShrinkageInterpolation

/-- Ditto local objective `½‖v - θ_k‖² + (λ/2)‖v - w‖²` has closed-form stationary point
`v⋆ = (θ_k + λ w) / (1 + λ)`. The first-order condition is the sum of the two linear
gradients, and the formula collapses to the local model when the shrinkage weight is zero. -/
theorem ditto_shrinkage_minimizer_satisfies_first_order_optimality
    (theta_k w lam : ℝ) (hlam : 0 ≤ lam) :
    let v_star := (theta_k + lam * w) / (1 + lam);
    (v_star - theta_k) + lam * (v_star - w) = 0 ∧ (lam = 0 → v_star = theta_k) := by
  have hden : (1 : ℝ) + lam ≠ 0 := by linarith
  dsimp only
  refine ⟨?_, ?_⟩
  · field_simp [hden]
    ring
  · intro hzero
    subst hzero
    simp

/-- The same stationary point is the convex combination of the local model and the global model. -/
lemma ditto_shrinkage_minimizer_convex_combination
    (theta_k w lam : ℝ) (hlam : 0 ≤ lam) :
    (theta_k + lam * w) / (1 + lam) =
      (1 / (1 + lam)) * theta_k + (lam / (1 + lam)) * w := by
  have hden : (1 : ℝ) + lam ≠ 0 := by linarith
  field_simp [hden]

/-- Interpolation weights on the local and global models sum to one whenever `λ ≥ 0`. -/
lemma ditto_shrinkage_weights_sum_to_one
    (lam : ℝ) (hlam : 0 ≤ lam) :
    (1 / (1 + lam)) + (lam / (1 + lam)) = 1 := by
  have hden : (1 : ℝ) + lam ≠ 0 := by linarith
  field_simp [hden]

end VerifiedDittoFL.ClosedFormShrinkageInterpolation
