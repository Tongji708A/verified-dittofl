import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

namespace VerifiedDittoFL.OptimalMSEInterpolationGain

/-- The harmonic interpolation MSE is strictly below the pure-local variance `σ²`. -/
lemma optimal_mse_strictly_below_local
    (sigma2 tau2 : ℝ) (hs : 0 < sigma2) (ht : 0 < tau2) :
    (sigma2 * tau2) / (sigma2 + tau2) < sigma2 := by
  have hsum : 0 < sigma2 + tau2 := by linarith
  rw [div_lt_iff₀ hsum]
  have hlt : tau2 < sigma2 + tau2 := by linarith
  exact mul_lt_mul_of_pos_left hlt hs

/-- The harmonic interpolation MSE is strictly below the pure-global variance `τ²`. -/
lemma optimal_mse_strictly_below_global
    (sigma2 tau2 : ℝ) (hs : 0 < sigma2) (ht : 0 < tau2) :
    (sigma2 * tau2) / (sigma2 + tau2) < tau2 := by
  have hsum : 0 < sigma2 + tau2 := by linarith
  rw [div_lt_iff₀ hsum]
  have hlt : sigma2 < sigma2 + tau2 := by linarith
  have hmul : sigma2 * tau2 < (sigma2 + tau2) * tau2 :=
    mul_lt_mul_of_pos_right hlt ht
  rwa [mul_comm (sigma2 + tau2) tau2] at hmul

/-- Ditto's optimal scalar shrinkage MSE `(σ² τ²) / (σ² + τ²)` strictly dominates
both the pure-local noise variance `σ²` and the pure-global noise variance `τ²`
whenever both variances are positive. -/
theorem optimal_ditto_shrinkage_strictly_beats_both_local_and_global_mse
    (sigma2 tau2 : ℝ) (hs : 0 < sigma2) (ht : 0 < tau2) :
    (sigma2 * tau2) / (sigma2 + tau2) < sigma2 ∧
      (sigma2 * tau2) / (sigma2 + tau2) < tau2 :=
  ⟨optimal_mse_strictly_below_local sigma2 tau2 hs ht,
    optimal_mse_strictly_below_global sigma2 tau2 hs ht⟩

end VerifiedDittoFL.OptimalMSEInterpolationGain
