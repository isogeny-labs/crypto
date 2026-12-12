import Std
namespace Window
variable {V I : Type}

inductive Path (A : V → V → Prop) : V → V → Prop
  | stay (x) : Path A x x
  | edge {x y} : A x y → Path A x y
  | rev {x y} : Path A x y → Path A y x
  | join {x y z} : Path A x y → Path A y z → Path A x z

def combine (A B : V → V → Prop) (x y : V) := A x y ∨ B x y
def bridge (b : V → I) (B : V → V → Prop) (i j : I) :=
  ∃ u v, b u = i ∧ b v = j ∧ B u v

theorem includeOld (A B : V → V → Prop) {s t : V} (w : Path A s t) :
    Path (combine A B) s t := by
  induction w with
  | stay => exact .stay _
  | edge h => exact .edge (.inl h)
  | rev _ ih => exact .rev ih
  | join _ _ ih ij => exact .join ih ij

theorem projectPath (A B : V → V → Prop) (b : V → I)
    (old : ∀ x y, Path A x y ↔ b x = b y)
    {s t : V} (w : Path (combine A B) s t) :
    Path (bridge b B) (b s) (b t) := by
  induction w with
  | stay => exact .stay _
  | @edge x y h =>
    rcases h with h | h
    · rw [(old x y).mp (.edge h)]
      exact .stay _
    · exact .edge ⟨x,y,rfl,rfl,h⟩
  | rev _ ih => exact .rev ih
  | join _ _ ih ij => exact .join ih ij

theorem liftPath (A B : V → V → Prop) (b : V → I)
    (old : ∀ x y, Path A x y ↔ b x = b y)
    (onto : ∀ i, ∃ x, b x = i)
    {i j : I} (w : Path (bridge b B) i j) :
    ∀ x y, b x = i → b y = j → Path (combine A B) x y := by
  induction w with
  | stay =>
    intro x y hx hy
    exact includeOld A B ((old x y).mpr (hx.trans hy.symm))
  | edge h =>
    intro x y hx hy
    obtain ⟨u,v,hu,hv,e⟩ := h
    exact .join (includeOld A B ((old x u).mpr (hx.trans hu.symm)))
      (.join (.edge (.inr e)) (includeOld A B ((old v y).mpr (hv.trans hy.symm))))
  | rev _ ih =>
    intro x y hx hy
    exact .rev (ih y x hy hx)
  | @join i j k _ _ ih ij =>
    intro x y hx hy
    obtain ⟨z,hz⟩ := onto j
    exact .join (ih x z hx hz) (ij z y hz hy)

-- A compatible cut is constant on each old piece and every new edge.
theorem cutTest (A B : V → V → Prop) (b : V → I)
    (old : ∀ x y, Path A x y ↔ b x = b y)
    (onto : ∀ i, ∃ x, b x = i) (s t : V) :
    Path (combine A B) s t ↔
    ∀ P : I → Prop, (∀ x y, B x y → (P (b x) ↔ P (b y))) → (P (b s) ↔ P (b t)) := by
  constructor
  · intro w P h
    have aux : ∀ i j, Path (bridge b B) i j → (P i ↔ P j) := by
      intro i j v
      induction v with
      | stay => exact Iff.rfl
      | edge e =>
        obtain ⟨x,y,rfl,rfl,hxy⟩ := e
        exact h x y hxy
      | rev _ ih => exact ih.symm
      | join _ _ ih ij => exact ih.trans ij
    exact aux _ _ (projectPath A B b old w)
  · intro h
    let P := Path (bridge b B) (b s)
    have stable : ∀ x y, B x y → (P (b x) ↔ P (b y)) := by
      intro x y e
      have a : Path (bridge b B) (b x) (b y) := .edge ⟨x,y,rfl,rfl,e⟩
      exact ⟨fun p => p.join a, fun p => p.join a.rev⟩
    exact liftPath A B b old onto ((h P stable).mp (.stay _)) s t rfl rfl
-- n counts near-periods of defect ≤ d for a cut with smaller side m.
-- growth is iterated sumset growth combined with the overlap count.
theorem nearPeriods (p m d n : Nat)
    (pos : 0 < m) (small : 2*m ≤ p) (defect : 4*d ≤ m)
    (growth : ∀ k : Nat, 0 < k → 4*k*d ≤ m →
      3 * min p (k*(n-1)+1) ≤ 4*m) :
    n ≤ 16*d+1 := by
  have bound : ∀ k : Nat, 0 < k → 4*k*d ≤ m → k*(n-1) ≤ 2*m := by
    intro k hk hd
    have g := growth k hk hd
    omega
  by_cases hd : d = 0
  · subst d
    have h := bound (2*m+1) (by omega) (by simp)
    apply Classical.byContradiction
    intro bad
    have q := Nat.mul_le_mul_left (2*m+1) (show 1 ≤ n-1 by omega)
    omega
  · let k := m / (4*d)
    have hk : k > 0 := Nat.div_pos defect (by omega)
    have lo : k*(4*d) ≤ m := Nat.div_mul_le_self m (4*d)
    have hi : m < (k+1)*(4*d) := by
      have h := Nat.mod_add_div m (4*d)
      have r := Nat.mod_lt m (show 0 < 4*d by omega)
      rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm k]
      unfold k
      omega
    have le := bound k hk (by rw [Nat.mul_comm 4 k, Nat.mul_assoc]; exact lo)
    have q := Nat.mul_le_mul_right (4*d) (show k+1 ≤ k+k by omega)
    rw [Nat.add_mul, Nat.add_mul, Nat.one_mul] at q
    rw [Nat.add_mul, Nat.one_mul] at hi
    have z : k*(n-1) ≤ k*(16*d) := by
      rw [show 16*d = 4*(4*d) by omega, ← Nat.mul_assoc, Nat.mul_comm k 4, Nat.mul_assoc]
      omega
    have zz := Nat.le_of_mul_le_mul_left z hk
    omega
end Window
#print axioms Window.nearPeriods
#print axioms Window.cutTest
