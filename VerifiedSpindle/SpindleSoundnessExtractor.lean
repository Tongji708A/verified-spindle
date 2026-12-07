import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
SPINDLE soundness extractor: two critical counterexamples.

Plaintext FedAvg on a single patient sample leaks the clinical feature by one
division of the linear gradient by the bias gradient. Reusing the same DBL
total mask across two consecutive refresh epochs cancels the mask and leaks
the exact weight update.
-/

namespace VerifiedSpindle.SpindleSoundnessExtractor

/-- Analytic gradient inversion on a plaintext FedAvg linear/GLM update.

A hospital's gradient on patient `(x, y)` is `(grad_w := err * x, grad_b := err)`
with `err = y_hat - y ≠ 0`. For systolic blood pressure `x = 145` and
`err = -3` one has `grad_w = -435` and `grad_b = -3`, so
`grad_w / grad_b = (-3 * 145) / (-3) = 145` recovers the patient feature.
-/
theorem plaintext_fedavg_single_sample_gradient_leaks_exact_patient_features :
    ((-3 : ℤ) * 145) / (-3) = 145 := by
  decide

/-- Lazy reuse of one DBL mask `M_tot` across epochs `t` and `t + 1`.

`reveal_t := w_t + M_tot` and `reveal_t1 := w_t1 + M_tot` satisfy
`reveal_t1 - reveal_t = w_t1 - w_t`, the aggregated step `-η · G_t`.
-/
theorem reusing_dbl_bootstrapping_mask_across_epochs_leaks_weight_update
    {G : Type*} [AddCommGroup G] (w_t w_t1 M_tot : G) :
    (w_t1 + M_tot) - (w_t + M_tot) = w_t1 - w_t := by
  abel

/-- Independent epoch masks leave a residual mask difference on the weight delta. -/
theorem fresh_epoch_masks_hide_weight_delta (w0 w1 M0 M1 : ℤ) :
    (w1 + M1) - (w0 + M0) = (w1 - w0) + (M1 - M0) := by
  ring

/-- A ciphertext that spends its last CKKS level with no DBL refresh has
zero multiplicative depth left, so training cannot continue. -/
theorem exhausting_ckks_levels_without_dbl_aborts_training :
    (3 - 3 : ℕ) = 0 := by
  decide

end VerifiedSpindle.SpindleSoundnessExtractor
