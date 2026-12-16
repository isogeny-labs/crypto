import Std

namespace FractionBound

-- Sum of (k+i)(3/4)^i for 0 <= i < n, multiplied by 4^n.
def lin (k : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => k * 4^(n+1) + 3 * lin (k+1) n

theorem linearTail (k n : Nat) :
    lin k n ≤ 4*(k+3)*4^n := by
  induction n generalizing k with
  | zero => simp [lin]
  | succ n ih =>
    rw [lin, Nat.pow_succ]
    have h := Nat.mul_le_mul_left 3 (ih (k+1))
    grind

-- Both endpoint patches, circuits that cross a third edge.
theorem third (n : Nat) :
    1000 * 4 * 3^6 * lin 6 n ≤ 69 * 375 * 4^6 * 4^n := by
  have h := Nat.mul_le_mul_left (1000*4*3^6) (linearTail 6 n)
  apply Nat.le_trans h
  rw [← Nat.mul_assoc]
  apply Nat.mul_le_mul_right
  decide

-- Sum of (k+i)^2 (81/400)^i, scaled by 400^n.
def quad (k : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => k^2 * 400^(n+1) + 81 * quad (k+1) n

theorem step (k : Nat) (hk : 6 ≤ k) :
    81*25*(k+1)^2 ≤ 7*400*k^2 := by
  have a : 6*(k+1) ≤ 7*k := by omega
  have b := Nat.mul_le_mul a a
  grind

theorem squareTail (k n : Nat) (hk : 6 ≤ k) :
    18*quad k n ≤ 25*k^2*400^n := by
  induction n generalizing k with
  | zero => simp [quad]
  | succ n ih =>
    have h := Nat.mul_le_mul_left 81 (ih (k+1) (by omega))
    have b := Nat.mul_le_mul_right (400^n) (step k hk)
    rw [quad, show 400^(n+1) = 400 * 400^n from Nat.pow_succ', Nat.mul_add, Nat.mul_left_comm (k^2) 400]
    simp only [Nat.mul_assoc, Nat.mul_left_comm (k^2) 400] at h b ⊢
    omega

-- Lengths 10,12,14,16 in the square grid, scaled by 20^18.
def small : Nat :=
  8*3^10*20^8 + 200*3^12*20^6 + 5120*3^14*20^4 + 163840*3^16*20^2

-- Sum for both endpoints with no third edge. For half-perimeter
-- 9+i, replace the denominator 9+i by 9.
theorem square (n : Nat) :
    10^8 * (9*small*400^n + 3^33 * quad 6 n) ≤
    23 * 9 * 20^18 * 400^n := by
  have h := Nat.mul_le_mul_left (10^8 * 3^33) (squareTail 6 n (by decide))
  have b : 10^8 * (18*9*small + 3^33*25*6^2) ≤ 18*23*9*20^18 := by decide
  have u := Nat.mul_le_mul_right (400^n) b
  apply Nat.le_of_mul_le_mul_left _ (show 0 < 18 by decide)
  apply Nat.le_trans _ (show _ ≤ 18 * (23 * 9 * 20^18 * 400^n) from
    Nat.le_trans u (Nat.le_of_eq (by ac_rfl)))
  rw [Nat.mul_add, Nat.mul_add, Nat.mul_add, Nat.add_mul]
  apply Nat.add_le_add
  · exact Nat.le_of_eq (by ac_rfl)
  · exact Nat.le_trans (Nat.le_of_eq (by ac_rfl)) (Nat.le_trans h (Nat.le_of_eq (by ac_rfl)))

end FractionBound
#print axioms FractionBound.linearTail
#print axioms FractionBound.third
#print axioms FractionBound.step
#print axioms FractionBound.squareTail
#print axioms FractionBound.square
