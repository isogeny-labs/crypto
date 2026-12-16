import Mathlib.Computability.TuringMachine.PostTuringMachine
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Real.Sqrt

/-!
# A standalone copy of the pure `ECSolve.Specification` interface

The definitions `rate`, `halts`, the bit codes `digits`, `number`, `pair`,
`output`, and the packaged predicates `SearchAt` / `OrderAndSearchAt` below
are the parts of `ECSolve.Specification` that do not depend on the large
finite-field presentation development.  They are stated for an arbitrary
input type so that they can be used with the lightweight Mathlib-only
`LocalTape` and `RateSqrtTwelve` modules.

For `Input = ECSolve.CurveInput`, `size D = D.q`, `encodeInput = input`,
`correct = ECSolve.Specification.correct` and
`correctPair = ECSolve.Specification.correctPair`, these predicates are
definitionally the archived specification predicates.  The optional
`ECSolveAdapter.lean` file records that identification for a full checkout.
-/

open Turing Real Filter

namespace ExplicitSphere

abbrev Bits := List Bool

/-- In a numeric leaf store the low digit first and terminate by 00. -/
def digits : Bits → Bits
  | [] => [false, false]
  | b :: bs => true :: b :: digits bs

def number (n : ℕ) := digits n.bits

/-- A pair is 01 followed by the two codes in order. -/
def pair (x y : Bits) : Bits := false :: true :: (x ++ y)

def output : Option ℕ → Bits
  | none => number 0
  | some n => pair (number n) (number 0)

def outputPair : ℕ × Option ℕ → Bits
  | (r, z) => pair (number r) (output z)

/-- Blank 0, input symbols 1 and 2, an arbitrary fixed finite work alphabet. -/
def tape {a : ℕ} (w : Bits) : Tape (Fin (a + 3)) :=
  Tape.mk₁ (w.map fun b => if b then (2 : Fin (a + 3)) else 1)

/-- Start in state 0. Halt with just the answer on the tape and the
head over its first symbol. -/
def halts {a s : ℕ} (M : TM0.Machine (Fin (a + 3)) (Fin (s + 1)))
    (w v : Bits) (t : ℕ) : Prop :=
  ∃ j ≤ t, ∃ q : Fin (s + 1),
    (fun u : Option (TM0.Cfg (Fin (a + 3)) (Fin (s + 1))) => u.bind (TM0.step M))^[j]
      (some ⟨0, tape w⟩) = some ⟨q, tape v⟩ ∧
    TM0.step M ⟨q, tape v⟩ = none

/-- Increasing the step allowance preserves halting. -/
theorem halts_mono {a s : ℕ} {M : TM0.Machine (Fin (a + 3)) (Fin (s + 1))}
    {w v : Bits} {t T : ℕ} (h : halts M w v t) (hle : t ≤ T) : halts M w v T := by
  obtain ⟨j, hj, q, hrun, hstop⟩ := h
  exact ⟨j, hj.trans hle, q, hrun, hstop⟩

/-- The time predicate of `ECSolve.Specification.rate`. -/
def rate (t : ℕ → ℕ) (c : ℝ) : Prop :=
  Tendsto (fun q => log (t q) / √(log q * log (log q))) atTop (nhds c) ∧
  ∀ ε : ℝ, 0 < ε → ∀ᶠ q in atTop,
    (t q : ℝ) ≤ exp ((c + ε) * √(log q * log (log q)))

/-- A deterministic machine problem: input/output encodings and correctness. -/
structure MachineProblem where
  Input : Type
  Output : Type
  size : Input → ℕ
  encodeInput : Input → Bits
  encodeOutput : Output → Bits
  Correct : Input → Output → Prop

namespace MachineProblem

def At (P : MachineProblem) (c : ℝ) : Prop :=
  ∃ a s : ℕ, ∃ M : TM0.Machine (Fin (a + 3)) (Fin (s + 1)), ∃ t : ℕ → ℕ,
    rate t c ∧ ∀ D : P.Input, ∃ y : P.Output,
      P.Correct D y ∧ halts M (P.encodeInput D) (P.encodeOutput y) (t (P.size D))

end MachineProblem

/-- The search predicate matching `ECSolve.Specification.SearchAt`. -/
def SearchAt {Input : Type} (size : Input → ℕ) (encodeInput : Input → Bits)
    (correct : Input → Option ℕ → Prop) (c : ℝ) : Prop :=
  (MachineProblem.mk Input (Option ℕ) size encodeInput output correct).At c

/-- The order-and-search predicate matching `ECSolve.Specification.OrderAndSearchAt`. -/
def OrderAndSearchAt {Input : Type} (size : Input → ℕ) (encodeInput : Input → Bits)
    (correctPair : Input → ℕ → Option ℕ → Prop) (c : ℝ) : Prop :=
  (MachineProblem.mk Input (ℕ × Option ℕ) size encodeInput outputPair
    (fun D p => correctPair D p.1 p.2)).At c

end ExplicitSphere

#print axioms ExplicitSphere.halts_mono
