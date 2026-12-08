import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace VerifiedDittoFL.ByzantineGlobalPoisoningAttenuation

/-- Ditto's personalized model mixes the local solution `θ_k` with a (possibly
poisoned) global model `w_adv` as `(θ_k + λ w_adv) / (1 + λ)`. The deviation of
that mixture from `θ_k` is exactly the factor `λ / (1 + λ)` times the poisoning
gap `w_adv - θ_k`. -/
theorem ditto_personalization_scales_global_poisoning_error_by_lambda_ratio
    (theta_k w_adv lam : ℝ) (h : 0 ≤ lam) :
    (theta_k + lam * w_adv) / (1 + lam) - theta_k =
      (lam / (1 + lam)) * (w_adv - theta_k) := by
  have hden : (1 : ℝ) + lam ≠ 0 := by linarith
  field_simp [hden]
  ring

/-- The attenuation factor is nonnegative whenever the shrinkage weight is. -/
lemma ditto_poisoning_attenuation_factor_nonneg
    (lam : ℝ) (h : 0 ≤ lam) :
    0 ≤ lam / (1 + lam) := by
  have hden : 0 < (1 : ℝ) + lam := by linarith
  exact div_nonneg h hden.le

/-- The attenuation factor is at most one, so personalization never amplifies the gap. -/
lemma ditto_poisoning_attenuation_factor_le_one
    (lam : ℝ) (h : 0 ≤ lam) :
    lam / (1 + lam) ≤ 1 := by
  have hden : 0 < (1 : ℝ) + lam := by linarith
  rw [div_le_one hden]
  linarith

end VerifiedDittoFL.ByzantineGlobalPoisoningAttenuation
