import ExplicitSpec
import RateSqrtTwelve
import LocalTape

/-!
# Assembling the conditional explicit-constant analysis into `SearchAt √12`

`SqrtTwelveRate.exact_clock` takes eventual `Schedule` cost bounds and returns
the explicit clock `SqrtTwelveRate.clock time` with `rate ... √12`.
`LocalTape` identifies the current TM0 run with the local window replay.

This file supplies the missing packaging step: if a fixed finite TM0 machine is
correct for every input of a problem and its raw step count satisfies the
eventual `Schedule` hypotheses, then the *same* machine with the explicit
clock satisfies the packaged `At` predicate with constant `√12`.  No machine,
correctness proof, or stage-cost proof is supplied here; those remain the
mathematical inputs of Theorem 1.2.
-/

open Turing Real Filter
open ExplicitSphere ECIdentity.Rate SqrtTwelveRate

namespace SphereBridge

/-- The halting predicate agrees with the `LocalTape.run` formulation. -/
theorem halts_iff_local {a s : ℕ} (M : TM0.Machine (Fin (a + 3)) (Fin (s + 1)))
    (w v : Bits) (t : ℕ) :
    halts M w v t ↔
      ∃ j ≤ t, ∃ q : Fin (s + 1),
        LocalTape.run M ⟨0, tape w⟩ j = some ⟨q, tape v⟩ ∧
        TM0.step M ⟨q, tape v⟩ = none :=
  Iff.rfl

/-- The packaged bridge: correctness plus eventual `Schedule` bounds gives
`MachineProblem.At √12` for the same machine and explicit clock. -/
theorem charged_machine_at
    (P : MachineProblem) {a s : ℕ}
    (M : TM0.Machine (Fin (a + 3)) (Fin (s + 1)))
    (time : ℕ → ℕ) {C : ℝ}
    (hcorrect : ∀ D : P.Input, ∃ y : P.Output,
      P.Correct D y ∧ halts M (P.encodeInput D) (P.encodeOutput y) (time (P.size D)))
    (hcost : ∀ᶠ q in atTop, ∃ G S N L A,
      Schedule (bits q) C (time q) G S N L A) :
    P.At (Real.sqrt 12) := by
  obtain ⟨hdom, hrate⟩ := exact_clock hcost
  refine ⟨a, s, M, clock time, hrate, ?_⟩
  intro D
  obtain ⟨y, hy, hrun⟩ := hcorrect D
  exact ⟨y, hy, halts_mono hrun (hdom (P.size D))⟩

/-- The search specialization matching `ECSolve.Specification.SearchAt`. -/
theorem charged_searchAt
    {Input : Type} {size : Input → ℕ} {encodeInput : Input → Bits}
    {correct : Input → Option ℕ → Prop} {a s : ℕ}
    (M : TM0.Machine (Fin (a + 3)) (Fin (s + 1)))
    (time : ℕ → ℕ) {C : ℝ}
    (hcorrect : ∀ D, ∃ z, correct D z ∧
      halts M (encodeInput D) (output z) (time (size D)))
    (hcost : ∀ᶠ q in atTop, ∃ G S N L A,
      Schedule (bits q) C (time q) G S N L A) :
    SearchAt size encodeInput correct (Real.sqrt 12) := by
  exact charged_machine_at
    ⟨Input, Option ℕ, size, encodeInput, output, correct⟩ M time hcorrect hcost

/-- The joint order-and-search specialization matching
`ECSolve.Specification.OrderAndSearchAt`. -/
theorem charged_orderAndSearchAt
    {Input : Type} {size : Input → ℕ} {encodeInput : Input → Bits}
    {correctPair : Input → ℕ → Option ℕ → Prop} {a s : ℕ}
    (M : TM0.Machine (Fin (a + 3)) (Fin (s + 1)))
    (time : ℕ → ℕ) {C : ℝ}
    (hcorrect : ∀ D, ∃ r z, correctPair D r z ∧
      halts M (encodeInput D) (pair (number r) (output z)) (time (size D)))
    (hcost : ∀ᶠ q in atTop, ∃ G S N L A,
      Schedule (bits q) C (time q) G S N L A) :
    OrderAndSearchAt size encodeInput correctPair (Real.sqrt 12) := by
  refine charged_machine_at
    ⟨Input, ℕ × Option ℕ, size, encodeInput, outputPair,
      fun D p => correctPair D p.1 p.2⟩ M time ?_ hcost
  intro D
  obtain ⟨r, z, h⟩ := hcorrect D
  exact ⟨(r, z), h⟩

/-- The explicit clock from `exact_clock` in the notation of `ExplicitSphere.rate`. -/
theorem rate_clock_of_schedule
    {time : ℕ → ℕ} {C : ℝ}
    (hcost : ∀ᶠ q in atTop, ∃ G S N L A,
      Schedule (bits q) C (time q) G S N L A) :
    (∀ q, time q ≤ clock time q) ∧ rate (clock time) (Real.sqrt 12) := by
  obtain ⟨hdom, hrate⟩ := exact_clock hcost
  exact ⟨hdom, hrate⟩

/-- The paper's displayed parameter optimization:
`max {10/α, 6/α + α/2}` at `α = √12` is `√12`, and the first branch is strict. -/
theorem sqrt12_parameter_optimum :
    10 / Real.sqrt 12 < Real.sqrt 12 ∧
    6 / Real.sqrt 12 + Real.sqrt 12 / 2 = Real.sqrt 12 := by
  have hpos : 0 < Real.sqrt (12 : ℝ) := Real.sqrt_pos.mpr (by norm_num)
  have hsq : (Real.sqrt (12 : ℝ)) ^ 2 = 12 := Real.sq_sqrt (by norm_num)
  constructor
  · rw [div_lt_iff₀ hpos]
    nlinarith
  · field_simp [hpos.ne']
    nlinarith

end SphereBridge

#print axioms SphereBridge.halts_iff_local
#print axioms SphereBridge.charged_machine_at
#print axioms SphereBridge.charged_searchAt
#print axioms SphereBridge.charged_orderAndSearchAt
#print axioms SphereBridge.rate_clock_of_schedule
#print axioms SphereBridge.sqrt12_parameter_optimum
