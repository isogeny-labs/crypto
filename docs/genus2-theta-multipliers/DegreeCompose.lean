import DegreeZero

/-! Homogeneous substitution. Positive degree on the inside ensures
    that a finite exceptional set still has finite inverse image. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

variable {n m : Nat} {f g : k → k} {F G : Point a b → Point a b}

theorem Top.power (p : Top m a f) (n : Nat) :
    Top (m*n) (a^n) (fun t => (f t)^n) := by
  induction n with
  | zero => simp only [Nat.mul_zero,Semiring.pow_zero]; exact Top.constant _
  | succ n ih =>
    simp only [Nat.mul_succ,Semiring.pow_succ]
    exact ih.times p

def Homogeneous (n : Nat) (c : k) (f : k → k) (u : k → k → k) : Prop :=
  (∀ x, u x 0 = c*x^n) ∧ ∀ x z t, x = t*z → u x z = f t*z^n

theorem Top.homogeneous (p : Top n a f) :
    ∃ u, Homogeneous n a f u ∧
      ∀ {m : Nat} {x z : k} {X Z : k → k}, Top m x X → Top m z Z →
        Top (m*n) (u x z) (fun t => u (X t) (Z t)) := by
  induction p with
  | constant c =>
    refine ⟨fun _ _ => c,⟨?_,?_⟩,?_⟩
    · intro x; rw [Semiring.pow_zero,Semiring.mul_one]
    · intro x z t _; rw [Semiring.pow_zero,Semiring.mul_one]
    · intro m x z X Z _ _; rw [Nat.mul_zero]; exact Top.constant _
  | @step n c f p d ih =>
    obtain ⟨u,⟨l,r⟩,h⟩ := ih
    refine ⟨fun x z => u x z*x+d*z^(n+1),⟨?_,?_⟩,?_⟩
    · intro x; dsimp only; rw [l,Semiring.pow_succ,Semiring.pow_succ]; grind
    · intro x z t e; dsimp only; rw [r x z t e,e,Semiring.pow_succ]; grind
    · intro m x z X Z P Q
      exact (((h P Q).times P).adjust (Nat.mul_succ m n).symm rfl).sum ((Q.power _).scale d)

theorem powerNonzero (nz : x ≠ 0) (n : Nat) : x^n ≠ 0 := by
  induction n with
  | zero => rw [Semiring.pow_zero]; exact Ne.symm Field.zero_ne_one
  | succ n ih => rw [Semiring.pow_succ]; exact nzMul ih nz

theorem Chart.subValid (p : Chart F n) {u v : k → k → k}
    (l : Homogeneous n p.x p.num u) (r : Homogeneous n p.z p.den v)
    (ok : X ≠ 0 ∨ Z ≠ 0) : u X Z ≠ 0 ∨ v X Z ≠ 0 := by
  by_cases e : Z = 0
  · have nz := powerNonzero (ok.resolve_right (by grind)) n
    rw [e,l.1,r.1]
    exact p.lead.imp (fun h => nzMul h nz) (fun h => nzMul h nz)
  have eq : X = Z⁻¹*X*Z := by have := Field.mul_inv_cancel e; grind
  rw [l.2 _ _ _ eq,r.2 _ _ _ eq]
  have nz := powerNonzero e n
  exact (p.valid _).imp (fun h => nzMul h nz) (fun h => nzMul h nz)

theorem Chart.avoid (H : Closed k) (p : Chart F n) (pos : 0 < n)
    (ok : X ≠ 0 ∨ Z ≠ 0) : Almost (fun t => p.num t*Z ≠ p.den t*X) := by
  rcases ((p.left.scale Z).sub (p.right.scale X)).either with z|nz
  · have c (t : k) : p.num t*Z = p.den t*X := by have := z t; grind
    have q := tripleReduced (Top.constant X) (Top.constant Z) (Top.constant 0)
      (by grind) (fun _ => by grind)
    have e := compareTriple H p.reduced q (.all fun t => ⟨c t,by grind,by grind⟩)
    omega
  exact nz.mono fun t h e => h (by grind)

theorem Chart.avoids (H : Closed k) (p : Chart F n) (pos : 0 < n) (l : List k) :
    Almost (fun t => p.den t ≠ 0 ∧ ∀ x ∈ l, p.num t ≠ x*p.den t) := by
  induction l with
  | nil =>
    have h := p.avoid H pos (X:=1) (Z:=0) (.inl (Ne.symm Field.zero_ne_one))
    exact h.mono fun t e => ⟨by grind,by simp⟩
  | cons x l ih =>
    have h := p.avoid H pos (X:=x) (Z:=1) (.inr (Ne.symm Field.zero_ne_one))
    refine (ih.and h).mono fun t e => ⟨e.1.1,fun u h => ?_⟩
    rcases List.mem_cons.mp h with rfl|v
    · grind
    exact e.1.2 u v

theorem Chart.compose (H : Closed k) (p : Chart F n) (q : Chart G m) (pos : 0 < m) :
    Nonempty (Chart (fun P => F (G P)) (m*n)) := by
  obtain ⟨u,l,s⟩ := p.left.homogeneous
  obtain ⟨v,r,t⟩ := p.right.homogeneous
  refine ⟨⟨_,_,_,_,s q.left q.right,t q.left q.right,p.subValid l r q.lead,
    fun x => p.subValid l r (q.valid x),?_⟩⟩
  obtain ⟨bad,f⟩ := p.agrees
  refine (q.agrees.and (q.avoids H pos bad)).mono fun x e y g => ?_
  have i := e.1 y g
  cases eq : G (.aff x y g) with
  | origin => exact (e.2.1 (i.zero.mpr eq)).elim
  | aff w z h =>
    rw [eq] at i
    have val : q.num x = w * q.den x := i.2
    have good : w ∉ bad := fun b => e.2.2 w b val
    rw [l.2 _ _ _ val,r.2 _ _ _ val,CommSemiring.mul_comm (p.num w),CommSemiring.mul_comm (p.den w)]
    exact (f w good z h).scale (powerNonzero e.2.1 n)

#print axioms Top.power
#print axioms Top.homogeneous
#print axioms powerNonzero
#print axioms Chart.subValid
#print axioms Chart.avoid
#print axioms Chart.avoids
#print axioms Chart.compose
end
end ThetaWitness.OrdinaryModel.Cubic
