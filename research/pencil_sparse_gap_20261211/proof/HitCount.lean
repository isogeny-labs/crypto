import Std

/-! Discrete sums for #7834. A prefix accounts for one free nonnegative
exponent with the remaining total degree passed to the next factor.
The connection with pivot events is proved separately on paper. -/
namespace PencilGap

def partialSum (f : Nat → Nat) : Nat → Nat
  | 0 => f 0
  | n + 1 => partialSum f n + f (n+1)

def triangle := partialSum (fun j => j+1)
def triples := partialSum triangle
def hits := partialSum triples
def through := partialSum hits

theorem triangleCount (n : Nat) :
    2 * triangle n = (n+1)*(n+2) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 2 * (triangle n + (n+1+1)) = _
    rw [Nat.mul_add, ih]
    grind

theorem triplesCount (n : Nat) :
    6 * triples n = (n+1)*(n+2)*(n+3) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 6 * (triples n + triangle (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := triangleCount (n+1)
    grind

theorem hitsCount (n : Nat) :
    24 * hits n = (n+1)*(n+2)*(n+3)*(n+4) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 24 * (hits n + triples (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := triplesCount (n+1)
    grind

theorem throughCount (n : Nat) :
    120 * through n = (n+1)*(n+2)*(n+3)*(n+4)*(n+5) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 120 * (through n + hits (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := hitsCount (n+1)
    grind

-- Field work of the priced first-block visits plus any later work.
-- At d = n+2 the support bound is triangle n.
theorem workLower (n support later : Nat) (h : triangle n ≤ support) :
    ((n+1)*(n+2)) * ((n+1)*(n+2)*(n+3)*(n+4)*(n+5)) ≤
      120 * (2 * support * through n + later) := by
  rw [← throughCount, ← triangleCount]
  calc
    _ = 120 * (2 * triangle n * through n) := by ac_rfl
    _ ≤ _ := Nat.mul_le_mul_left _ (Nat.le_trans
      (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left 2 h)) (Nat.le_add_right _ _))

end PencilGap

#print axioms PencilGap.triangleCount
#print axioms PencilGap.triplesCount
#print axioms PencilGap.hitsCount
#print axioms PencilGap.throughCount
#print axioms PencilGap.workLower
