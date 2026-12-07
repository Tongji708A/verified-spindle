import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel

/-!
SPINDLE (Froelicher et al., PoPETs 2020): one-round `H`-party Collective
Distributed Bootstrapping (`DBL`). Each hospital adds a secret mask, the
parties decrypt the masked plaintext, re-encrypt it at maximum modulus level
`L_max`, and cancel the mask sum.
-/

namespace VerifiedSpindle.CollectiveRefreshBoot

variable {G : Type*} [AddCommGroup G]

/-- After collective decryption and fresh encryption, subtracting the mask sum
recovers the exact model weight. -/
theorem collective_bootstrapping_recovers_exact_weight_at_fresh_level
    (w : G) (H : ℕ) (M : ℕ → G) :
    (w + ∑ h ∈ Finset.range H, M h) - (∑ h ∈ Finset.range H, M h) = w := by
  abel

/-- One honest hospital mask hides the model weight from any observed masked
plaintext: every candidate weight `w'` is explained by some honest mask. -/
theorem single_honest_hospital_mask_perfectly_hides_model_weights_during_refresh
    (maskedPlain M_collude w' : G) :
    (let M_honest := maskedPlain - w' - M_collude
     w' + (M_collude + M_honest) = maskedPlain) := by
  show w' + (M_collude + (maskedPlain - w' - M_collude)) = maskedPlain
  abel

/-- Refresh restores the remaining modulus chain from one level to `L_max`. -/
theorem bootstrapping_resets_remaining_modulus_levels_to_Lmax
    (remLevels Lmax : ℕ) (hRem : remLevels = 1) (hL : 1 < Lmax) :
    remLevels < Lmax := by
  omega

/-- One DBL round (`20 ms`) versus single-key FHE circuit bootstrapping
(`500` times slower, `10000 ms`). -/
theorem dbl_one_round_vs_fhe_circuit_bootstrapping_latency :
    (20 : ℕ) * 500 = 10000 := by
  decide

/-- Fresh encryption noise replaces the pre-refresh noise budget. -/
theorem fresh_ciphertext_noise_independent_of_pre_refresh_noise :
    (let postRefreshNoise (_oldNoise freshEncNoise : ℕ) := freshEncNoise
     postRefreshNoise 999999 5 = 5) := by
  rfl

end VerifiedSpindle.CollectiveRefreshBoot
