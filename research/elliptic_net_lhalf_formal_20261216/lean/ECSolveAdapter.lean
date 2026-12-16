import ECSolve.Specification
import ExplicitSpec
import SphereBridge
import LocalTape
import RateSqrtTwelve

/-!
# Optional adapter to the archived `ECSolve.Specification`

This file is intended for a full `ec-dlog-lean-v1` checkout with the pinned
Lean 4.30.0-rc2 / Mathlib `5450b53...` object tree (i.e. the 508-module
project).  It is **not** compiled by the lightweight supplement check,
because the local Mathlib cache is 4.31.0 and `ECSolve.Specification` has a
50-module local import closure.

It records the definitional equality of the standalone interface in
`ExplicitSpec.lean` with the archived specification and transports the
assembly theorem of `SphereBridge.lean` back to `ECSolve.Specification`.
-/

namespace ECSolveAdapter

open ECSolve.Specification
open ExplicitSphere
open ECIdentity.Rate SqrtTwelveRate

/-- The pure search predicate is definitionally the archived one, once the
archived `CurveInput` functions are supplied. -/
theorem searchAt_iff (c : ℝ) :
    ECSolve.Specification.SearchAt c ↔
      ExplicitSphere.SearchAt (fun D : CurveInput => D.q) input correct c :=
  Iff.rfl

/-- The joint predicate is equivalent after pairing the two existentials. -/
theorem orderAndSearchAt_iff (c : ℝ) :
    ECSolve.Specification.OrderAndSearchAt c ↔
      ExplicitSphere.OrderAndSearchAt (fun D : CurveInput => D.q) input correctPair c := by
  constructor
  · intro h
    obtain ⟨a, s, M, t, ht, hM⟩ := h
    refine ⟨a, s, M, t, ht, ?_⟩
    intro D
    obtain ⟨r, z, hcorr, hrun⟩ := hM D
    exact ⟨(r, z), hcorr, hrun⟩
  · intro h
    obtain ⟨a, s, M, t, ht, hM⟩ := h
    refine ⟨a, s, M, t, ht, ?_⟩
    intro D
    obtain ⟨p, hcorr, hrun⟩ := hM D
    exact ⟨p.1, p.2, hcorr, hrun⟩

/-- The explicit-constant conditional theorem in archived notation. -/
theorem searchAt_sqrt12_of_charged
    {a s : ℕ} (M : TM0.Machine (Fin (a + 3)) (Fin (s + 1)))
    (time : ℕ → ℕ) {C : ℝ}
    (hcorrect : ∀ D : CurveInput, ∃ z,
      correct D z ∧ halts M (input D) (output z) (time D.q))
    (hcost : ∀ᶠ q in Filter.atTop, ∃ G S N L A,
      Schedule (bits q) C (time q) G S N L A) :
    ECSolve.Specification.SearchAt (Real.sqrt 12) := by
  rw [searchAt_iff]
  exact SphereBridge.charged_searchAt M time hcorrect hcost

end ECSolveAdapter
