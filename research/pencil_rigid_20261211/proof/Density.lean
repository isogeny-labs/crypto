import Std
/-! Finite mass argument for the full shear × GL₂ distribution.
The layer root bound and geometric interpretation are separate obligations.
No arithmetic modulo p or asymptotic reasoning is hidden in the list model. -/
namespace RigidPencil

-- Entries are numbers of retained hits. A success retains at least half.
def winners (H : Nat) (xs : List Nat) :=
  (xs.filter fun x => decide (H ≤ 2*x)).length

-- No independence between lost layers is used.
theorem massCap (H : Nat) (xs : List Nat) (cap : ∀ v ∈ xs, v ≤ H) :
    2 * xs.sum ≤ (xs.length + winners H xs) * H := by
  induction xs with
  | nil => simp [winners]
  | cons x xs ih =>
    have one := cap x (by simp)
    have rest := ih (fun v hv => cap v (by simp [hv]))
    unfold winners at *
    simp only [List.sum_cons, List.length_cons, List.filter_cons]
    split <;> simp only [List.length_cons, decide_eq_true_eq] at * <;> grind

-- A row lists, for a single potential hit, survival among the good slopes.
-- Each entry is 0 or 1. Only the sum matters to the bound.
theorem layerSum (q losses : Nat) (survived : List Nat)
    (h : ∀ a ∈ survived, q ≤ a + losses) :
    q * survived.length ≤ survived.sum + losses * survived.length := by
  induction survived with
  | nil => simp
  | cons x xs ih =>
    have one := h x (by simp)
    have rest := ih (fun v hv => h v (by simp [hv]))
    simp only [List.length_cons, List.sum_cons, Nat.mul_add, Nat.mul_one]
    omega

theorem halfSlopes (q losses : Nat) (columns rows : List Nat)
    (small : 4 * losses ≤ q)
    (width : columns.length = q)
    (cap : ∀ v ∈ columns, v ≤ rows.length)
    (roots : ∀ a ∈ rows, q ≤ a + losses)
    (same : columns.sum = rows.sum)
    (nonempty : 0 < rows.length) :
    q ≤ 2 * winners rows.length columns := by
  have lo := layerSum q losses rows roots
  have hi := massCap rows.length columns cap
  rw [width, Nat.add_mul, same] at hi
  have scaled := Nat.mul_le_mul_right rows.length small
  have bound : q * rows.length ≤ (2 * winners rows.length columns) * rows.length := by
    rw [Nat.mul_assoc] at scaled ⊢
    omega
  exact Nat.le_of_mul_le_mul_right bound nonempty

def total (p : Nat) := p^2 * ((p+1)*(p-1)) * (p*(p-1))
def perSlope (p : Nat) := (p-1)^4 * (p-2)
def regular (p : Nat) := perSlope p * (p-2)

-- Clear the common positive factors and expand at the endpoint p=17.
theorem regularHalf (p : Nat) (hp : 17 ≤ p) :
    total p ≤ 2 * regular p := by
  obtain ⟨t, rfl⟩ := Nat.exists_eq_add_of_le hp
  unfold total regular perSlope
  rw [show 17 + t - 1 = 16+t by omega, show 17 + t - 2 = 15+t by omega]
  grind

-- Each pair of nonzero shears supplies its own list of slope counts.
-- The surviving rows are weighted by all GL₂ completions.
def rowsPerSlope (p : Nat) := (p-1)^2 * (p-2)

theorem acrossShears (p H : Nat) (fibers : List (List Nat))
    (half : ∀ xs ∈ fibers, p-2 ≤ 2 * winners H xs) :
    fibers.length * (p-2) ≤ 2 * (fibers.map (winners H)).sum := by
  induction fibers with
  | nil => simp
  | cons f fs ih =>
    have one := half f (by simp)
    have rest := ih (fun g hg => half g (by simp [hg]))
    simp only [List.length_cons, List.map_cons, List.sum_cons, Nat.add_mul, Nat.one_mul]
    omega

theorem quarterPresentations (p H : Nat) (fibers : List (List Nat))
    (hp : 17 ≤ p) (size : fibers.length = (p-1)^2)
    (half : ∀ xs ∈ fibers, p-2 ≤ 2 * winners H xs) :
    total p ≤ 4 * (rowsPerSlope p * (fibers.map (winners H)).sum) := by
  have lo := acrossShears p H fibers half
  rw [size] at lo
  calc
    _ ≤ 2 * regular p := regularHalf p hp
    _ = 2 * (rowsPerSlope p * ((p-1)^2 * (p-2))) := by
      unfold regular perSlope rowsPerSlope
      rw [show (p-1)^4 = (p-1)^2 * (p-1)^2 by rw [← Nat.pow_add]]
      ac_rfl
    _ ≤ 2 * (rowsPerSlope p * (2 * (fibers.map (winners H)).sum)) :=
      Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ lo)
    _ = _ := by rw [show (4:Nat) = 2*2 by rfl]; ac_rfl

end RigidPencil

#print axioms RigidPencil.massCap
#print axioms RigidPencil.layerSum
#print axioms RigidPencil.halfSlopes
#print axioms RigidPencil.regularHalf
#print axioms RigidPencil.acrossShears
#print axioms RigidPencil.quarterPresentations

namespace RigidPencil

-- Rows and columns are integer margins of the same incidence matrix.
-- Per shearing, every possible hit can disappear in at most d-3 slopes.
theorem density (p d H : Nat) (fibers : List (List Nat))
    (hd : 4 ≤ d) (hp : 4*d < p) (positive : 0 < H)
    (size : fibers.length = (p-1)^2)
    (margins : ∀ xs ∈ fibers, xs.length = p-2 ∧ (∀ v ∈ xs, v ≤ H) ∧
      ∃ ys : List Nat, ys.length = H ∧ xs.sum = ys.sum ∧
        ∀ v ∈ ys, p-2 ≤ v + (d-3)) :
    total p ≤ 4 * (rowsPerSlope p * (fibers.map (winners H)).sum) := by
  apply quarterPresentations p H fibers (by omega) size
  intro xs hx
  obtain ⟨width, cap, ys, hlen, same, roots⟩ := margins xs hx
  rw [← hlen] at cap positive ⊢
  exact halfSlopes (p-2) (d-3) xs ys (by omega) width cap roots same positive

-- The inequalities in the manuscript are stated without asymptotic rounding.
theorem finiteCost (d B H hits center given : Nat)
    (hd : 4 ≤ d)
    (b : 2*B = d*(d-1))
    (h : 120*H = (d-1)*d*(d+1)*(d+2)*(d+3))
    (kept : H ≤ 2*hits)
    (expensive : 2*B*hits ≤ given)
    (cheap : 6*center ≤ 16*(d+2)*(d+1)*d + 36 + 20*(d+1)*d*(d-1)) :
    d^4 * center ≤ 9600 * given := by
  have hb : d^2 ≤ 4*B := by
    have a := Nat.mul_le_mul_left d (show d ≤ 2*(d-1) by omega)
    rw [Nat.mul_left_comm] at a
    rw [Nat.pow_two]
    omega
  have hh : d^5 ≤ 240*H := by
    obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le hd
    rw [show 4+k-1=3+k by omega] at h
    grind
  have hc : center ≤ 10*d^3 := by
    obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le hd
    rw [show 4+k-1=3+k by omega] at cheap
    grind
  calc
    _ ≤ d^4 * (10*d^3) := Nat.mul_le_mul_left _ hc
    _ = 10 * (d^2 * d^5) := by rw [Nat.mul_left_comm, ← Nat.pow_add, ← Nat.pow_add]
    _ ≤ 10 * ((4*B) * (240*H)) := Nat.mul_le_mul_left 10 (Nat.mul_le_mul hb hh)
    _ = 9600 * (B*H) := by grind
    _ ≤ 9600 * given := by
      apply Nat.mul_le_mul_left
      have := Nat.mul_le_mul_left B kept
      rw [Nat.mul_left_comm, ← Nat.mul_assoc] at this
      exact Nat.le_trans this expensive
end RigidPencil

#print axioms RigidPencil.density
#print axioms RigidPencil.finiteCost
