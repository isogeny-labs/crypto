import Std
namespace Directions

-- Dual triangular lattice. The two directions crossing third-color
-- edges have integer weight a. The other four have weight one.
inductive Dir where
  | up | down | east | west | ne | sw

open Dir

def allowed : Dir → List Dir
  | up   => [up, east, west, ne, sw]
  | down => [down, east, west, ne, sw]
  | east => [up, down, east, ne, sw]
  | west => [up, down, west, ne, sw]
  | ne   => [up, down, east, west, ne]
  | sw   => [up, down, east, west, sw]

def all : List Dir := [up, down, east, west, ne, sw]

def weight (a : Nat) : Dir → Nat
  | up | down => a
  | _ => 1

def factor (c : Nat) : Dir → Nat
  | up | down => 1
  | _ => c

def total (ds : List Dir) (a : Nat) (f : Dir → Nat) :=
  (ds.map (fun d => weight a d * f d)).sum

-- Each word contributes the product of the weights of its steps.
def paths (a : Nat) : Nat → Dir → Nat
  | 0, _ => 1
  | n+1, d => total (allowed d) a (paths a n)

theorem scale (ds : List Dir) (a c m : Nat) (f : Dir → Nat)
    (h : ∀ d, f d ≤ factor c d * m) :
    total ds a f ≤ total ds a (factor c) * m := by
  induction ds with
  | nil => simp [total]
  | cons d ds ih =>
    have t := Nat.mul_le_mul_left (weight a d) (h d)
    simp only [total, List.map_cons, List.sum_cons, Nat.add_mul] at *
    rw [Nat.mul_assoc (weight a d)]
    exact Nat.add_le_add t ih

theorem row (a c : Nat) (h : 4 ≤ c) (d : Dir) :
    total (allowed d) a (factor c) ≤ factor c d * (a + 4*c) := by
  have h1 := Nat.mul_le_mul_right a h
  have h2 := Nat.mul_le_mul_right (4*c) h
  cases d <;> simp only [total, allowed, List.map_cons, List.map_nil,
    List.sum_cons, List.sum_nil, weight, factor, Nat.one_mul, Nat.mul_one,
    Nat.mul_add] <;> omega

theorem suffix (a c : Nat) (h : 4 ≤ c) (n : Nat) (d : Dir) :
    paths a n d ≤ factor c d * (a + 4*c)^n := by
  induction n generalizing d with
  | zero => cases d <;> simp [paths, factor] <;> omega
  | succ n ih =>
    rw [paths, Nat.pow_succ, Nat.mul_comm ((a + 4*c)^n), ← Nat.mul_assoc]
    exact Nat.le_trans (scale _ _ _ _ _ ih) (Nat.mul_le_mul_right _ (row a c h d))

theorem freeStart (a c : Nat) (h : 4 ≤ c) (n : Nat) :
    total all a (paths a n) ≤ 2 * (a + 4*c)^(n+1) := by
  have r : total all a (factor c) ≤ 2 * (a + 4*c) := by
    simp only [total, all, List.map_cons, List.map_nil, List.sum_cons,
      List.sum_nil, weight, factor, Nat.one_mul, Nat.mul_one]
    omega
  rw [Nat.pow_succ, Nat.mul_comm ((a + 4*c)^n), ← Nat.mul_assoc]
  exact Nat.le_trans (scale _ _ _ _ _ (suffix a c h n)) (Nat.mul_le_mul_right _ r)

-- Exact specialization used for the vanishing third prefix.
theorem thirdPrefix (J n : Nat) (h : 1 ≤ J) :
    total all (128*J*J) (paths (128*J*J) n) ≤ 2 * (128*J*J + 16*J)^(n+1) := by
  have t := freeStart (128*J*J) (4*J) (by omega) n
  rw [← Nat.mul_assoc 4 4 J] at t
  exact t

end Directions
#print axioms Directions.freeStart
#print axioms Directions.thirdPrefix
