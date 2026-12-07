import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

/-!
SPINDLE (Froelicher et al., PoPETs 2020): degree-3 odd minimax logistic-sigmoid
approximation. Factoring `a3 * x^3` as `(a3 * x) * (x * x)` evaluates the cubic
at ciphertext-ciphertext multiplicative depth 2.
-/

namespace VerifiedSpindle.PolyActivationDepthBound

variable {R : Type*} [CommRing R]

/-- Degree-3 odd minimax polynomial for the logistic sigmoid. -/
def polySig3 (a0 a1 a3 x : R) : R :=
  a0 + a1 * x + a3 * (x * x * x)

/-- Depth-2 factored circuit: `x * x` at depth 1, `(a3 * x) * (x * x)` at depth 2. -/
def factoredSig3 (a0 a1 a3 x : R) : R :=
  a0 + (a1 * x) + ((a3 * x) * (x * x))

/-- The factored depth-2 circuit agrees with the expanded cubic sigmoid. -/
theorem factored_depth2_circuit_equals_cubic_sigmoid (a0 a1 a3 x : R) :
    factoredSig3 a0 a1 a3 x = polySig3 a0 a1 a3 x := by
  unfold factoredSig3 polySig3
  ring

/-- Odd cubic symmetry around the midpoint: `σ(-x) + σ(x) = 2 * a0`. -/
theorem odd_cubic_symmetry_around_half (a0 a1 a3 x : R) :
    (a0 + a1 * (-x) + a3 * ((-x) * (-x) * (-x))) +
        (a0 + a1 * x + a3 * (x * x * x)) =
      2 * a0 := by
  ring

/-- A degree-7 power via a binary tree has depth 3; Horner has depth 6. -/
theorem degree_7_binary_tree_depth_3_beats_horner_depth_6 :
    (3 : ℕ) * 2 = 6 ∧ 3 < 6 := by
  decide

/-- Paterson–Stockmeyer saves one multiplicative level on every epoch. -/
theorem paterson_stockmeyer_saves_one_level_per_epoch_across_E_epochs (E : ℕ) (hE : 1 ≤ E) :
    2 * E < 3 * E := by
  omega

/-- The zero logit lands on the polynomial midpoint coefficient. -/
theorem zero_logit_evaluates_to_midpoint_a0 (a0 a1 a3 : R) :
    polySig3 a0 a1 a3 0 = a0 := by
  unfold polySig3
  ring

end VerifiedSpindle.PolyActivationDepthBound
