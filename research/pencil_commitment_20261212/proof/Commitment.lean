import Std
namespace Commitment

-- The entries count missing cross-pairs for equally likely prefixes.
-- Multiplicity matters. Zero witnesses do not enter the support.
def support : List Nat → Nat
  | [] => 0
  | x::xs => (if x = 0 then 0 else 1) + support xs

def squares (xs : List Nat) := (xs.map (fun x => x*x)).sum

theorem two (a b : Nat) : 2*a*b ≤ a*a + b*b := by
  rcases Nat.le_total a b with h | h
  · obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le h
    simp only [Nat.mul_add, Nat.add_mul, Nat.mul_comm k a]
    grind
  · obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le h
    simp only [Nat.mul_add, Nat.add_mul, Nat.mul_comm k b]
    grind

theorem cross (a : Nat) (xs : List Nat) :
    2*a*xs.sum ≤ support xs * (a*a) + squares xs := by
  induction xs with
  | nil => simp [support, squares]
  | cons x xs ih =>
    have h := two a x
    simp only [squares, support, List.map_cons, List.sum_cons, Nat.add_mul,
      Nat.mul_add] at *
    by_cases z : x = 0
    · subst x
      simp_all
    · simp only [ite_eq_right z, Nat.one_mul]
      omega

theorem gapSupport (xs : List Nat) :
    xs.sum * xs.sum ≤ support xs * squares xs := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have h := cross x xs
    by_cases z : x = 0
    · subst x
      simp [squares, support] at *
      exact ih
    · rw [List.sum_cons, support, ite_eq_right z,
        show squares (x::xs) = x*x + squares xs by simp [squares]]
      simp only [Nat.add_mul, Nat.mul_add, Nat.one_mul, Nat.mul_comm xs.sum x,
        Nat.two_mul] at *
      omega

-- Finite summation by parts for reciprocal extension costs.
def cost (C w : Nat → Nat) : Nat → Nat
  | 0 => 0
  | n+1 => cost C w n + (C (n+1) - C n) * w (n+1)

theorem partialCost (C w : Nat → Nat) (B S : Nat)
    (n : Nat) (mono : ∀ i, C i ≤ C (i+1))
    (tail : ∀ i, i < n → C (i+1) ≤ B * ((i+1)*(i+2)))
    (drop : ∀ i, i < n → ((i+1)*(i+2)) * (w (i+1) - w (i+2)) ≤ S)
    :
    cost C w n ≤ C n * w (n+1) + n*(B*S) := by
  induction n with
  | zero => simp [cost]
  | succ n ih =>
    have ih' := ih (fun i hi => tail i (by omega)) (fun i hi => drop i (by omega))
    have h := Nat.le_trans (Nat.mul_le_mul_right (w (n+1)-w (n+2)) (tail n (by omega)))
      (by rw [Nat.mul_assoc B]; exact Nat.mul_le_mul_left B (drop n (by omega)))
    have m := Nat.mul_le_mul_right (w (n+1)) (mono n)
    rw [Nat.mul_sub] at h
    rw [cost, Nat.sub_mul, Nat.add_mul, Nat.one_mul, show n+1+1 = n+2 by rfl]
    omega

-- Take S divisible by all indices and w i = S / i on the range.
-- Express the terminal contribution separately, including saturation.
theorem totalCost (C w : Nat → Nat) (B S T : Nat)
    (n : Nat) (mono : ∀ i, C i ≤ C (i+1))
    (tail : ∀ i, i < n → C (i+1) ≤ B * ((i+1)*(i+2)))
    (drop : ∀ i, i < n → ((i+1)*(i+2)) * (w (i+1) - w (i+2)) ≤ S)
    (mass : C (n+1) = T) :
    cost C w (n+1) ≤ T * w (n+1) + n*(B*S) := by
  have h := partialCost C w B S n mono tail drop
  have m := Nat.mul_le_mul_right (w (n+1)) (mono n)
  rw [cost, Nat.sub_mul, ← mass]
  omega

end Commitment
#print axioms Commitment.two
#print axioms Commitment.cross
#print axioms Commitment.gapSupport
#print axioms Commitment.partialCost
#print axioms Commitment.totalCost
