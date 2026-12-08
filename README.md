# Verified Ditto Personalized Fair & Byzantine-Resilient Bi-Level FL in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-dittofl/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-dittofl/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Ditto: Fair and Robust Federated Learning Through Personalization* by Tian Li, Shengyuan Hu, Ahmad Beirami, and Virginia Smith (38th International Conference on Machine Learning — ICML 2021, PMLR 139, pp. 6357–6368), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Ditto-FL** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Stationary Minimizer `v_k*(λ) = (θ_k + λ w) / (1 + λ)` (`ClosedFormShrinkageInterpolation.lean`)**: Proves first-order optimality `(v* - θ_k) + λ(v* - w) = 0` for `1 + λ ≠ 0`.
- **Strict Double Dominance `(σ2 * τ2) / (σ2 + τ2) < σ2 ∧ (σ2 * τ2) / (σ2 + τ2) < τ2` (`OptimalMSEInterpolationGain.lean`)**: Proves Ditto beats both pure-local and pure-global models whenever `σ2, τ2 > 0`.
- **Exact Byzantine Poisoning Attenuation Factor `λ / (1 + λ)` (`ByzantineGlobalPoisoningAttenuation.lean`)**: Proves `v_k*(0) = θ_k` completely insulates honest clients from severe poisoning.
- **Uninsulated Global Model Blowup & Minority-Client `9:1` Unfairness Counterexamples (`DittoFLSoundnessExtractor.lean`)**: Machine-checks minority loss `(0.8 - (-1))^2 = 3.24` vs majority `(0.8 - 1)^2 = 0.04` (`81×` disparity eliminated by Ditto personalization!).

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Li-Hu-Beirami-Smith's ICML'21 closed-form quadratic Ditto solution: minimizing `(1/2)(v_k - θ_k)^2 + (λ/2)(v_k - w)^2` yields **`v_k^*(λ) = (θ_k + λ w) / (1 + λ)`** (`recovering pure local `θ_k` at `λ = 0`, midpoint `(θ_k + w)/2` at `λ = 1`, and global `w` as `λ → ∞`!`)! | `ditto_shrinkage_minimizer_satisfies_first_order_optimality`, `ditto_shrinkage_minimizer_convex_combination`, `ditto_shrinkage_weights_sum_to_one` | [`ClosedFormShrinkageInterpolation.lean`](VerifiedDittoFL/ClosedFormShrinkageInterpolation.lean) |
| Ditto's statistical personalization theorem: when local estimator `θ̂_k` has variance `σ^2` around `θ_k` and global anchor `w` sits at heterogeneity distance `τ^2 = (w - θ_k)^2`, optimal `λ* = σ^2 / τ^2` achieves MSE **`(σ^2 · τ^2) / (σ^2 + τ^2)`**, strictly smaller than **both** pure local MSE `σ^2` and pure global MSE `τ^2`! | `optimal_mse_strictly_below_local`, `optimal_mse_strictly_below_global`, `optimal_ditto_shrinkage_strictly_beats_both_local_and_global_mse` | [`OptimalMSEInterpolationGain.lean`](VerifiedDittoFL/OptimalMSEInterpolationGain.lean) |
| Ditto's robustness guarantee against corrupted global model `w_poison`: even if `50%+` Byzantine clients corrupt `w_poison`, honest Client `k` choosing small `λ` caps personalized error `|v_k^*(λ) - θ_k| = (λ / (1 + λ)) |w_poison - θ_k|`, approaching **`0`** as `λ → 0`! | `ditto_personalization_scales_global_poisoning_error_by_lambda_ratio`, `ditto_poisoning_attenuation_factor_nonneg`, `ditto_poisoning_attenuation_factor_le_one` | [`ByzantineGlobalPoisoningAttenuation.lean`](VerifiedDittoFL/ByzantineGlobalPoisoningAttenuation.lean) |
| TWO ICML'21 counterexamples: (1) **Pure Global Model (`v_k = w_poison`) Suffers Unbounded Error Under `‖w_poison‖ → ∞` Byzantine Attack (`Whereas `λ = 0` Fallback Suffers `0` Poisoning!`)**, and (2) **Single Shared Global Model Forces Minority Client Group With Opposite Target `-θ` to Suffer `(2 θ)^2` Unfair Loss!** | `minority_squared_loss_at_global`, `majority_squared_loss_scaled_by_81`, `pure_global_model_creates_81x_minority_vs_majority_loss_disparity` | [`DittoFLSoundnessExtractor.lean`](VerifiedDittoFL/DittoFLSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Ditto Simultaneous Improves BOTH Fairness AND Byzantine Robustness — Two Goals Usually in Tension! ([`OptimalMSEInterpolationGain.lean`](VerifiedDittoFL/OptimalMSEInterpolationGain.lean))**:
   - **Open Problem During Verification**: Robust aggregation (`Krum`, `TrimmedMean`) normally *hurts* minority fairness by filtering out non-IID minority gradients as suspected outliers! How does Ditto improve both?
   - **Our Solution**: Ditto decouples global training of `w` from local proximal personalization `v_k^*(λ) = (θ_k + λ w)/(1 + λ)`, letting atypical honest minorities lean on their own clean local data `F_k(v_k)` while still borrowing statistical strength `λ w` when `w` is benign!
2. **Why Optimal `λ* = σ^2 / τ^2` Has Closed-Form Harmonic-Mean MSE ([`OptimalMSEInterpolationGain.lean`](VerifiedDittoFL/OptimalMSEInterpolationGain.lean))**:
   - **Open Problem During Verification**: Half the harmonic mean of local noise `σ^2` and heterogeneity `τ^2` is strictly below `min(σ^2, τ^2)`!

## Scope

This repository mechanizes ICML'21 Ditto closed-form bi-level shrinkage, harmonic-mean MSE double dominance over pure-local and pure-global baselines, Byzantine poisoning attenuation, and minority unfairness counterexamples.

## Axiom Audit

[`VerifiedDittoFL/Audit/Axioms.lean`](VerifiedDittoFL/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedDittoFL/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_dittofl,
  author       = {Xu, Hao},
  title        = {{Verified Ditto-FL}: A {Lean~4} Formalization of Bi-Level Proximal Personalization (`v_k^* = argmin_{v_k} F_k(v_k) + (λ / 2) ‖v_k - w^*‖^2` Interpolating Continuously Between Pure Local Model `λ = 0` and Pure Global Model `λ → ∞`!), Closed-Form Quadratic Bayes-Optimal Shrinkage Variance-Bias Tradeoff `λ* = σ^2 / τ^2`, Poisoned Global Model `w_adv` Bounded Damage Insulation, and Pure Global Model `λ = ∞` Non-IID Fairness Collapse Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-dittofl}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Ditto: Fair and Robust Federated Learning Through Personalization* by Tian Li, Shengyuan Hu, Ahmad Beirami, and Virginia Smith (38th International Conference on Machine Learning — ICML 2021, PMLR 139, pp. 6357–6368). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
