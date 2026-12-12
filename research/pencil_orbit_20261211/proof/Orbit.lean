import Std
open Lean.Grind
namespace Orbit
variable {K : Type} [Field K]

def diff (r : K) (f : Nat → K) : Nat → K := fun k => f (k+1) - r*f k
def iterate (r : K) : Nat → (Nat → K) → (Nat → K)
  | 0, f => f
  | n+1, f => iterate r n (diff r f)
def remove (xs : List K) (f : Nat → K) : Nat → K :=
  xs.foldl (fun g r => diff r g) f
def nilSeq (f : Nat → K) := ∀ i, f i = 0

theorem commute (s r : K) (f : Nat → K) :
    diff s (diff r f) = diff r (diff s f) := by
  funext i
  unfold diff
  grind

theorem commuteMany (s r : K) (n : Nat) (f : Nat → K) :
    iterate r n (diff s f) = diff s (iterate r n f) := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih =>
    rw [iterate, iterate, commute r s, ih]

theorem preserve (r s : K) (n : Nat) (f : Nat → K)
    (away : s ≠ r) (jet : nilSeq (iterate r n f))
    (live : ¬ nilSeq f) : ¬ nilSeq (diff s f) := by
  intro lost
  induction n generalizing f with
  | zero => exact live jet
  | succ n ih =>
    have h : nilSeq (diff r f) := by
      apply Classical.byContradiction
      intro hs
      apply ih (diff r f) jet hs
      rw [commute]
      intro i
      change diff s f (i+1) - r * diff s f i = 0
      rw [lost i, lost (i+1)]
      grind
    apply live
    intro i
    have a := h i
    have b := lost i
    unfold diff at a b
    have inv := Field.mul_inv_cancel (show s-r ≠ 0 by grind)
    grind

theorem isolate (xs : List K) (r : K) (n : Nat) (f : Nat → K)
    (away : ∀ s ∈ xs, s ≠ r) (jet : nilSeq (iterate r n f))
    (live : ¬ nilSeq f) :
    nilSeq (iterate r n (remove xs f)) ∧ ¬ nilSeq (remove xs f) := by
  induction xs generalizing f with
  | nil => exact ⟨jet,live⟩
  | cons s xs ih =>
    apply ih (diff s f) (fun t ht => away t (by simp [ht]))
    · rw [commuteMany]
      intro i
      unfold diff
      rw [jet i, jet (i+1)]
      grind
    · exact preserve r s n f (away s (by simp)) jet live

theorem propagate (r : K) (n : Nat) (f : Nat → K)
    (jet : nilSeq (iterate r n f)) (zero : ∀ i < n, f i = 0) : nilSeq f := by
  induction n generalizing f with
  | zero => exact jet
  | succ n ih =>
    have step : nilSeq (diff r f) := by
      apply ih (diff r f) jet
      intro i hi
      unfold diff
      rw [zero i (by omega), zero (i+1) (by omega)]
      grind
    intro i
    induction i with
    | zero => exact zero 0 (by omega)
    | succ i h =>
      have a := step i
      unfold diff at a
      grind

theorem shorten (xs : List K) (n : Nat) (f : Nat → K)
    (zero : ∀ i < n+xs.length, f i = 0) :
    ∀ i < n, remove xs f i = 0 := by
  induction xs generalizing f with
  | nil => simpa [remove] using zero
  | cons s xs ih =>
    apply ih (diff s f)
    intro i hi
    simp only [List.length_cons] at zero
    unfold diff
    rw [zero i (by omega), zero (i+1) (by omega)]
    grind

-- f is one shifted nonzero exponential-polynomial summand of the
-- normalized coefficient sequence g. The other frequencies are removed.
theorem noGap (xs : List K) (r : K) (n : Nat) (f g : Nat → K)
    (away : ∀ s ∈ xs, s ≠ r) (jet : nilSeq (iterate r n f))
    (live : ¬ nilSeq f) (separated : remove xs g = remove xs f) :
    ∃ i < n + xs.length, g i ≠ 0 := by
  have pair := isolate xs r n f away jet live
  apply Classical.byContradiction
  intro h
  have zero : ∀ i < n + xs.length, g i = 0 := by
    intro i hi
    exact Classical.byContradiction fun hz => h ⟨i,hi,hz⟩
  have z := shorten xs n g zero
  rw [separated] at z
  exact pair.2 (propagate r n _ pair.1 z)
end Orbit
#print axioms Orbit.isolate
#print axioms Orbit.propagate
#print axioms Orbit.noGap
