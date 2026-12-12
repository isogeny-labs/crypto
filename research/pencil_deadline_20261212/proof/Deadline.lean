import Std
namespace Deadline

-- At each node rename the two special outcomes and list all others.
-- S can carry the entire history. E indexes the ordinary outcomes.
variable {S E : Type}
structure Tree (S E : Type) where
  left : S → S
  right : S → S
  other : S → E → S
  ordinary : List E

def tally (es : List E) (f : E → Nat) := (es.map f).sum

theorem tallyBound (es : List E) (f : E → Nat) (a b : Nat)
    (h : ∀ e, a ≤ f e + b) :
    es.length * a ≤ tally es f + es.length * b := by
  induction es with
  | nil => simp [tally]
  | cons e es ih =>
    have he := h e
    simp only [tally, List.map_cons, List.sum_cons, List.length_cons,
      Nat.add_mul, Nat.one_mul] at *
    omega

-- Flags indicate endpoints still untouched. The terminal charge can
-- also count failures where both have been touched.
def bad (T : Tree S E) (loss : S → Bool → Bool → Nat) :
    Nat → S → Bool → Bool → Nat
  | 0, s, x, y => loss s x y
  | n+1, s, x, y =>
    bad T loss n (T.left s) false y + bad T loss n (T.right s) x false +
    tally T.ordinary (fun e => bad T loss n (T.other s e) x y)

theorem one (T : Tree S E) (loss : S → Bool → Bool → Nat)
    (valid : ∀ s x y, (x || y) = true → 1 ≤ loss s x y)
    (n : Nat) (s : S) (x y : Bool) (live : (x || y) = true) :
    (T.ordinary.length+1)^n ≤ bad T loss n s x y := by
  induction n generalizing s x y with
  | zero => simpa [bad] using valid s x y live
  | succ n ih =>
    let d := T.ordinary.length
    have many := tallyBound T.ordinary
      (fun e => bad T loss n (T.other s e) x y) ((d+1)^n) 0
      (fun e => by simpa using ih (T.other s e) x y live)
    simp only [Nat.mul_zero, Nat.add_zero] at many
    rw [bad, Nat.pow_succ', Nat.add_mul, Nat.one_mul]
    dsimp [d] at many
    cases x with
    | true =>
      have a := ih (T.right s) true false rfl
      omega
    | false =>
      have a := ih (T.left s) false y live
      omega

theorem both (T : Tree S E) (loss : S → Bool → Bool → Nat)
    (valid : ∀ s x y, (x || y) = true → 1 ≤ loss s x y)
    (n : Nat) (s : S) :
    2*(T.ordinary.length+1)^n ≤
      bad T loss n s true true + T.ordinary.length^n := by
  induction n generalizing s with
  | zero =>
    have h := valid s true true rfl
    simp only [bad, Nat.pow_zero]
    omega
  | succ n ih =>
    have a := one T loss valid n (T.left s) false true rfl
    have b := one T loss valid n (T.right s) true false rfl
    have many := tallyBound T.ordinary
      (fun e => bad T loss n (T.other s e) true true)
      (2*(T.ordinary.length+1)^n) (T.ordinary.length^n)
      (fun e => ih (T.other s e))
    rw [bad, Nat.pow_succ', Nat.pow_succ', Nat.add_mul, Nat.one_mul,
        Nat.mul_add, Nat.mul_left_comm 2 T.ordinary.length]
    omega

end Deadline
#print axioms Deadline.tallyBound
#print axioms Deadline.one
#print axioms Deadline.both
