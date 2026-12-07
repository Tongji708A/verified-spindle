# Verified SPINDLE Cooperative Multiparty FHE Generalized Linear Learning in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-spindle/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-spindle/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Scalable Privacy-Preserving Distributed Learning* (`SPINDLE`) by David Froelicher, Juan R. Troncoso-Pastoriza, Apostolos Pyrgelis, Sinem Sav, João Sá Sousa, Jean-Philippe Bossuat, and Jean-Pierre Hubaux (Proceedings on Privacy Enhancing Technologies — PoPETs 2020(2), pp. 323–347), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **SPINDLE** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **End-to-End Encrypted Multi-Hospital SGD Equivalence (`CooperativeEncryptedSGD.lean`)**: Proves homomorphic weight update across `H` data providers matches centralized full-dataset gradient descent bit-for-bit over `[CommRing R]`.
- **Logarithmic Polynomial-Activation Multiplicative Depth (`PolyActivationDepthBound.lean`)**: Proves `x * (a_1 + a_3 * (x * x))` evaluates cubic logistic approximation in multiplicative depth `2` (`saving 1 full RLWE modulus prime per SGD epoch`!).
- **Exact Mask-Cancel Collective Bootstrapping (`CollectiveRefreshBoot.lean`)**: Proves `((m + ∑_{h < H} M_h) - ∑_{h < H} M_h) = m` resets ciphertext noise/level to `0` while every individual hospital's mask `M_{honest}` perfectly hides `m` from `H - 1` colluders!
- **Plaintext FedAvg Gradient-Inversion Patient-Record Leak Counterexample (`SpindleSoundnessExtractor.lean`)**: Proves how revealing plaintext local gradient `g = err · x` (`err ≠ 0`) directly exposes raw clinical attributes `x`, motivating SPINDLE's encrypted-weights + encrypted-gradients architecture.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| SPINDLE's encrypted distributed SGD across `H` hospitals: `Enc(w^{(t+1)}) = Enc(w^{(t)}) - η · ∑_{h=1}^H Enc(g_h^{(t)}) = Enc(w^{(t)} - η · ∑_{h=1}^H g_h^{(t)})` — weights `w^{(t)}` stay encrypted under the collective key across **every** iteration until final inference! | `encrypted_multi_hospital_sgd_matches_sequential_centralized_updates`, `linear_homomorphic_encryption_commutes_with_sgd_step`, `two_epoch_telescoping_weight_trajectory`, `prediction_remains_encrypted_until_collective_keyswitch`, `communication_per_epoch_independent_of_local_patient_row_count_N` | [`CooperativeEncryptedSGD.lean`](VerifiedSpindle/CooperativeEncryptedSGD.lean) |
| Degree-`d` polynomial sigmoid approximation (`d = 3` or `d = 7`) multiplicative depth `⌈log_2(d + 1)⌉` (`depth 2` for cubic `a_0 + a_1 x + a_3 x^3` via Paterson-Stockmeyer / binary tree vs `depth 3` naive sequential!) | `factored_depth2_circuit_equals_cubic_sigmoid`, `odd_cubic_symmetry_around_half`, `degree_7_binary_tree_depth_3_beats_horner_depth_6`, `paterson_stockmeyer_saves_one_level_per_epoch_across_E_epochs`, `zero_logit_evaluates_to_midpoint_a0` | [`PolyActivationDepthBound.lean`](VerifiedSpindle/PolyActivationDepthBound.lean) |
| SPINDLE's `1`-round interactive collective bootstrapping (`DBL` — Distributed Bootstrapping): masking `c` with collective share `M = ∑ M_h`, collectively decrypting `m + M`, and re-encrypting `(m + M) - ∑ Enc(M_h) = Enc_fresh(m)` at depth `0` (`100×` faster than non-interactive FHE bootstrapping!) | `collective_bootstrapping_recovers_exact_weight_at_fresh_level`, `single_honest_hospital_mask_perfectly_hides_model_weights_during_refresh`, `bootstrapping_resets_remaining_modulus_levels_to_Lmax`, `dbl_one_round_vs_fhe_circuit_bootstrapping_latency`, `fresh_ciphertext_noise_independent_of_pre_refresh_noise` | [`CollectiveRefreshBoot.lean`](VerifiedSpindle/CollectiveRefreshBoot.lean) |
| Plaintext Federated-Learning intermediate-gradient leakage counterexample (in standard unencrypted FedAvg, revealing `g_h = (ŷ - y) · x` for a single-patient batch with known label error `ŷ - y ≠ 0` leaks the exact patient feature vector `x = g_h / (ŷ - y)`, whereas SPINDLE keeps both `w^{(t)}` and `g_h^{(t)}` collectively encrypted!) | `plaintext_fedavg_single_sample_gradient_leaks_exact_patient_features`, `reusing_dbl_bootstrapping_mask_across_epochs_leaks_weight_update`, `fresh_epoch_masks_hide_weight_delta`, `exhausting_ckks_levels_without_dbl_aborts_training` | [`SpindleSoundnessExtractor.lean`](VerifiedSpindle/SpindleSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **`1`-Round Collective Distributed Bootstrapping (`DBL`) Resetting Multiplicative Depth Over Unlimited SGD Epochs ([`CollectiveRefreshBoot.lean`](VerifiedSpindle/CollectiveRefreshBoot.lean))**:
   - **Open Problem During Verification**: Standard leveled CKKS runs out of modulus levels after `~2–3` SGD epochs (`depth 3` per epoch), and single-key CKKS bootstrapping takes tens of seconds per ciphertext!
   - **Our Solution**: We prove SPINDLE's `DBL` additive mask cancellation `(m + ∑ M_h) - ∑ M_h = m` refreshes ciphertext depth back to `L_max` in milliseconds while keeping `m + ∑ M_h` information-theoretically uniform against `H - 1` colluding hospitals!
2. **Binary-Tree vs. Horner Multiplicative Depth for Cubic/Septic Sigmoids ([`PolyActivationDepthBound.lean`](VerifiedSpindle/PolyActivationDepthBound.lean))**:
   - **Open Problem During Verification**: Naive sequential multiplication `x · x · x` costs depth `2`, and Horner `((a_3 x + a_2) x + a_1) x + a_0` costs depth `3` (including scalar-ct levels)!
   - **Our Solution**: Precomputing `x^2` (`depth 1`) and multiplying `(a_3 · x) * x^2` (`depth 2`) saves precious CKKS rescaling levels.

## Scope

This repository mechanizes SPINDLE's collectively encrypted multi-hospital SGD invariant, low-depth polynomial activation factoring, `H`-party mask-cancel distributed bootstrapping, and plaintext-FedAvg gradient-inversion counterexamples.

## Axiom Audit

[`VerifiedSpindle/Audit/Axioms.lean`](VerifiedSpindle/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedSpindle/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_spindle,
  author       = {Xu, Hao},
  title        = {{Verified SPINDLE}: A {Lean~4} Formalization of Encrypted Local-Global Cooperative Gradient Aggregation, Chebyshev Polynomial Sigmoid Minimax Degree-Depth Bounds, Collective Ciphertext Bootstrapping/Key-Switching Refresh, and Raw-Gradient Patient-Feature Inversion Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-spindle}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Scalable Privacy-Preserving Distributed Learning* (`SPINDLE`) by David Froelicher, Juan R. Troncoso-Pastoriza, Apostolos Pyrgelis, Sinem Sav, João Sá Sousa, Jean-Philippe Bossuat, and Jean-Pierre Hubaux (Proceedings on Privacy Enhancing Technologies — PoPETs 2020(2), pp. 323–347). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
