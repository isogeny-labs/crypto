import Std

namespace Ceiling

-- Integer draw counts after startup, and dual crossings in the three colors.
def bill (i j l x y z : Nat) := i*x + j*y + l*z

-- Either a second timeout or a certified walk with k second-color steps.
def Exit (n y h : Nat) : Prop :=
  37*n ≤ 100*y ∨ ∃ k, 2*k ≤ h ∧ n ≤ k*y

theorem four {n y : Nat} (e : Exit n y 4) : 37*n ≤ 100*y := by
  rcases e with h | ⟨k, span, paid⟩
  · exact h
  · have le := Nat.mul_le_mul_right y span
    rw [Nat.mul_assoc] at le
    omega

theorem many {n y h : Nat} (e : Exit n y h) (big : 5 ≤ h) :
    165*n ≤ 100*(h*y) := by
  rcases e with cut | ⟨k, span, paid⟩
  · have le := Nat.mul_le_mul_right y big
    omega
  · have le := Nat.mul_le_mul_right y span
    rw [Nat.mul_assoc] at le
    omega

theorem nonvertical {j l n y z : Nat} (big : 5 ≤ j+l)
    (ex : Exit n y (j+l)) (cap : 33*n ≤ 100*z) :
    165*n ≤ 100*(j*y + l*z) := by
  by_cases cmp : y ≤ z
  · have a := many ex big
    rw [Nat.add_mul] at a
    have b := Nat.mul_le_mul_left l cmp
    omega
  · have a := Nat.mul_le_mul_right z big
    rw [Nat.add_mul] at a
    have b := Nat.mul_le_mul_left j (Nat.le_of_not_ge cmp)
    omega

theorem mixed {j l n y z : Nat} (small : j+l = 4) (pos : 1 ≤ j)
    (ex : Exit n y (j+l)) (cap : 33*n ≤ 100*z) :
    136*n ≤ 100*(j*y + l*z) := by
  rw [small] at ex
  have a := four ex
  have b := Nat.mul_le_mul_left j a
  have c := Nat.mul_le_mul_left l cap
  have d := Nat.mul_le_mul_right n pos
  have e := congrArg (fun t => t*n) small
  simp only [Nat.mul_left_comm j 37, Nat.mul_left_comm j 100] at b
  simp only [Nat.mul_left_comm l 33, Nat.mul_left_comm l 100] at c
  simp only [Nat.add_mul] at e
  omega

theorem pay {i j l x y z m : Nat} (a : m ≤ x) (b : m ≤ y) (c : m ≤ z) :
    (i+j+l)*m ≤ bill i j l x y z := by
  rw [Nat.add_mul, Nat.add_mul]
  exact Nat.add_le_add (Nat.add_le_add (Nat.mul_le_mul_left i a)
    (Nat.mul_le_mul_left j b)) (Nat.mul_le_mul_left l c)

-- m is the minimum suffix, f the first baseline, u the additive reserve.
theorem classify {i j l n x y z m f u : Nat}
    (span : 4 ≤ j+l) (axes : j = 0 → 0 < i)
    (parity : i % 2 = j % 2)
    (ex : Exit n y (j+l)) (cap : 33*n ≤ 100*z)
    (a : f ≤ x) (b : m ≤ y) (c : m ≤ z) (base : m ≤ f)
    (room : 100*m ≤ n) (fixed : 1000*u ≤ n)
    (quota : 4*n + 12*u ≤ 6*f + 12*z) :
    (i = 2 ∧ j = 0 ∧ l = 4 ∧ 4*n + 12*u ≤ 3*bill i j l x y z) ∨
    40*n + 120*u + 3*((i+j+l)*m) ≤ 30*bill i j l x y z := by
  have full := pay (i := i) (j := j) (l := l) (Nat.le_trans base a) b c
  by_cases big : 5 ≤ j+l
  · right
    have bound := nonvertical big ex cap
    unfold bill at *
    omega
  have small : j+l = 4 := by omega
  by_cases pos : 1 ≤ j
  · right
    have bound := mixed small pos ex cap
    have len : i+j+l = i+4 := by omega
    rw [len, Nat.add_mul]
    have first := Nat.mul_le_mul_left i (Nat.le_trans base a)
    unfold bill
    omega
  have zero : j = 0 := by omega
  have fourC : l = 4 := by omega
  subst j l
  have p := axes rfl
  by_cases eq : i = 2
  · subst i
    left
    refine ⟨rfl,rfl,rfl,?_⟩
    unfold bill
    omega
  right
  obtain ⟨d, hd⟩ : ∃ d, i = d+3 := ⟨i-3, by omega⟩
  subst i
  have first := Nat.mul_le_mul_left d (Nat.le_trans base a)
  unfold bill
  rw [Nat.add_mul, Nat.add_mul, Nat.add_mul, Nat.add_mul]
  omega

end Ceiling

#print axioms Ceiling.four
#print axioms Ceiling.many
#print axioms Ceiling.nonvertical
#print axioms Ceiling.mixed
#print axioms Ceiling.pay
#print axioms Ceiling.classify
