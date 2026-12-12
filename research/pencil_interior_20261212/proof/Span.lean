import Std
namespace Span

-- Twice the horizontal coordinate. A step crossing a first-color
-- edge is vertical. Each other step moves three units either way.
inductive Step where
  | vertical | left | right

def dx : List Step → Int
  | [] => 0
  | .vertical :: xs => dx xs
  | .left :: xs => dx xs - 3
  | .right :: xs => dx xs + 3

def paid : List Step → Nat
  | [] => 0
  | .vertical :: xs => paid xs
  | .left :: xs => paid xs + 1
  | .right :: xs => paid xs + 1

theorem movement (xs : List Step) :
    -3 * (paid xs : Int) ≤ dx xs ∧ dx xs ≤ 3 * (paid xs : Int) := by
  induction xs with
  | nil => simp [dx, paid]
  | cons s xs ih => cases s <;> simp only [dx, paid] <;> omega

-- Split a closed circuit into the two arcs between horizontal extrema.
-- All face centers lie on the same residue class relative to black.
structure Box where
  lo : Int
  hi : Int
  lowGrid : ∃ i : Int, lo = 3*i - 2
  highGrid : ∃ j : Int, hi = 3*j - 2
  forward : List Step
  back : List Step
  go : dx forward = hi - lo
  ret : dx back = lo - hi

def crossings (P : Box) := paid P.forward + paid P.back

theorem twice (P : Box) (k : Nat) (h : 3*(k : Int) ≤ P.hi - P.lo) :
    2*k ≤ crossings P := by
  have f := (movement P.forward).2
  have b := (movement P.back).1
  rw [P.go] at f
  rw [P.ret] at b
  unfold crossings
  omega

-- The first opening covers coordinates 0 and 2. The grid forces
-- extremes at most -2 and at least 4, respectively.
theorem firstHit (P : Box) (l : P.lo < 0) (r : 2 < P.hi) :
    4 ≤ crossings P := by
  obtain ⟨i,hi⟩ := P.lowGrid
  obtain ⟨j,hj⟩ := P.highGrid
  exact twice P 2 (by omega)

def walk (P : Box) (k : Nat) : Prop :=
  (P.lo < 2 - 3*(k : Int) ∧ 0 < P.hi) ∨
  (P.lo < 0 ∧ 3*(k : Int) < P.hi)

theorem eitherWalk (P : Box) (k : Nat) (h : walk P k) :
    2*k ≤ crossings P := by
  rcases h with h | h <;> exact twice P k (by omega)

-- n is the complete draw horizon and y the second length, in draws.
-- Taking the floor of half the remaining horizon loses at most one.
theorem exposure (P : Box) (n y k : Nat)
    (base : P.lo < 0 ∧ 2 < P.hi)
    (stop : 3*n ≤ 8*y+8 ∨ (walk P k ∧ n ≤ k*y)) :
    3*n ≤ 2*(crossings P*y)+8 := by
  rcases stop with h | ⟨h,hk⟩
  · have t := Nat.mul_le_mul_right y (firstHit P base.1 base.2)
    omega
  · have t := Nat.mul_le_mul_right y (eitherWalk P k h)
    rw [Nat.mul_assoc] at t
    omega

theorem boundary (P : Box) (n x y z k i j r : Nat)
    (base : P.lo < 0 ∧ 2 < P.hi)
    (stop : 3*n ≤ 8*y+8 ∨ (walk P k ∧ n ≤ k*y))
    (order : y ≤ z) (split : crossings P = j+r) :
    3*n ≤ 2*(i*x + j*y + r*z)+8 := by
  have t := exposure P n y k base stop
  rw [split, Nat.add_mul] at t
  have u := Nat.mul_le_mul_left r order
  omega

end Span
#print axioms Span.firstHit
#print axioms Span.eitherWalk
#print axioms Span.boundary
