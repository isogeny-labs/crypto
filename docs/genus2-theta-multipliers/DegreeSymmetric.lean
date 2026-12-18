import ModelGeometric

/-! On the quotient by negation the abscissas of a sum and a
    difference determine a binary quadratic up to nonzero scale. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {P Q : Point a b} {L M N D A B C : k}

def outer (a b X Z U W : k) :=
  (X*U-a*(Z*W))*(X*U-a*(Z*W))-4*b*(Z*W)*(X*W+U*Z)
def middle (a b X Z U W : k) :=
  2*(X*U+a*(Z*W))*(X*W+U*Z)+4*b*(Z*W)*(Z*W)

def SymPair (P Q : Point a b) (A B C : k) : Prop :=
  ∃ L M N D, At P L M ∧ At Q N D ∧ A = L*N ∧ B = L*D+M*N ∧ C = M*D

theorem SymPair.scale (e : SymPair P Q A B C) (nz : s ≠ 0) :
    SymPair P Q (s*A) (s*B) (s*C) := by
  obtain ⟨l,m,n,d,p,q,rfl,rfl,rfl⟩ := e
  exact ⟨_,_,_,_,p.scale nz,q,by grind,by grind,by grind⟩

theorem SymPair.swap (e : SymPair P Q A B C) : SymPair Q P A B C := by
  obtain ⟨l,m,n,d,p,q,rfl,rfl,rfl⟩ := e
  exact ⟨_,_,_,_,q,p,by grind,by grind,by grind⟩

theorem At.crossEq (p : At P X Z) (q : At P U W) : X*W = Z*U := by
  cases P <;> simp only [At] at p q <;> grind

theorem SymPair.compare (e : SymPair P Q A B C) (p : At P L M) (q : At Q N D) :
    A*(L*D+M*N) = B*(L*N) ∧ A*(M*D) = C*(L*N) ∧ B*(M*D) = C*(L*D+M*N) := by
  obtain ⟨l,m,n,d,h,g,rfl,rfl,rfl⟩ := e
  have := h.crossEq p
  have := g.crossEq q
  grind

theorem SymPair.valid (e : SymPair P Q A B C) : A ≠ 0 ∨ B ≠ 0 ∨ C ≠ 0 := by
  obtain ⟨l,m,n,d,h,g,rfl,rfl,rfl⟩ := e
  cases P <;> cases Q <;> simp only [At] at h g
  · exact .inl (nzMul h.2 g.2)
  · rw [h.1,Semiring.zero_mul,AddCommMonoid.add_zero]; exact .inr (.inl (nzMul h.2 g.1))
  · rw [g.1,Semiring.mul_zero,AddCommMonoid.zero_add]; exact .inr (.inl (nzMul h.1 g.2))
  · exact .inr (.inr (nzMul h.1 g.1))

theorem secantProduct {z w : k} (p : y*y = poly a b x) (q : v*v = poly a b u)
    (ne : x ≠ u)
    (f : (x+u+z)*((x-u)*(x-u)) = (y-v)*(y-v))
    (g : (x+u+w)*((x-u)*(x-u)) = (y-(-v))*(y-(-v))) :
    outer a b x 1 u 1 = z*jd x 1 u 1*w ∧
    middle a b x 1 u 1 = z*jd x 1 u 1*1 + jd x 1 u 1*w := by
  have nz : x-u ≠ 0 := by grind
  let d := (x-u)*(x-u)
  have l : z*d = (x*u+a)*(x+u)+2*b-2*y*v := by unfold d; unfold poly at p q; grind
  have r : w*d = (x*u+a)*(x+u)+2*b+2*y*v := by unfold d; unfold poly at p q; grind
  rw [show jd x 1 u 1 = d by unfold jd cross d; grind]
  constructor
  · have prod : (z*d)*(w*d) = outer a b x 1 u 1*d := by
      rw [l,r]
      clear l r f g ne nz
      calc
        _ = ((x*u+a)*(x+u)+2*b)*((x*u+a)*(x+u)+2*b)-4*(y*y)*(v*v) := by grind
        _ = _ := by rw [p,q]; unfold outer d poly; grind
    have c := (Field.of_mul_eq_zero
      (show (outer a b x 1 u 1-z*d*w)*d = 0 by grind)).resolve_right (nzMul nz nz)
    grind
  · unfold middle; grind

variable (h : CurveData a b)

theorem diagonal (p : y*y = poly a b x) :
    SymPair (plus h (.aff x y p) (.aff x y p)) .origin
      (outer a b x 1 x 1) (middle a b x 1 x 1) (jd x 1 x 1) := by
  refine ⟨_,_,1,0,doubleOne h p,⟨rfl,Ne.symm Field.zero_ne_one⟩,?_,?_,?_⟩
  · unfold outer dn; grind
  · unfold middle dd; grind
  · unfold jd cross; grind

theorem symmetricOne (p : y*y = poly a b x) (q : v*v = poly a b u) :
    SymPair (plus h (.aff x y p) (.aff u v q)) (plus h (.aff x y p) (opp (.aff u v q)))
      (outer a b x 1 u 1) (middle a b x 1 u 1) (jd x 1 u 1) := by
  by_cases eq : x = u
  · subst u
    rcases signs q p with l|l
    · subst v; rw [inverse]; exact diagonal h p
    · subst v
      change SymPair (plus h (.aff x y p) (opp (.aff x y p)))
        (plus h (.aff x y p) (opp (opp (.aff x y p)))) _ _ _
      rw [inverse,twice]
      exact (diagonal h p).swap
  obtain ⟨m,c,z,l,r,f⟩ := existsSlice h p q (by grind)
  have neg : (-v)*(-v) = poly a b u := by grind
  obtain ⟨n,d,w,i,j,g⟩ := existsSlice h p neg (by grind)
  rw [opp,slant h p neg g i j,point_eq g.third,slant h p q f l r,point_eq f.third]
  have nz : x*1-u*1 ≠ 0 := by grind
  have e := secantProduct p q eq (secant l r f) (secant i j g)
  exact ⟨z*jd x 1 u 1,jd x 1 u 1,w,1,⟨nzMul nz nz,rfl⟩,
    ⟨Ne.symm Field.zero_ne_one,(Semiring.mul_one _).symm⟩,e.1,e.2,(Semiring.mul_one _).symm⟩

theorem symmetric (p : At P X Z) (q : At Q U W) :
    SymPair (plus h P Q) (plus h P (opp Q))
      (outer a b X Z U W) (middle a b X Z U W) (jd X Z U W) := by
  cases P <;> cases Q <;> simp only [At] at p q
  · refine ⟨X*X,0,U*U,0,⟨rfl,nzMul p.2 p.2⟩,⟨rfl,nzMul q.2 q.2⟩,?_,?_,?_⟩
    all_goals rw [p.1,q.1]
    · unfold outer; grind
    · unfold middle; grind
    · unfold jd cross; grind
  case origin.aff u v g =>
    change SymPair (.aff u v g) (opp (.aff u v g)) _ _ _
    rw [opp,p.1,q.2]
    have nz := nzMul p.2 q.1
    refine ⟨u*(X*W),X*W,u*(X*W),X*W,⟨nz,rfl⟩,⟨nz,rfl⟩,?_,?_,?_⟩
    · unfold outer; grind
    · unfold middle; grind
    · unfold jd cross; grind
  case aff.origin x y f =>
    rw [opp,right,p.2,q.1]
    have nz := nzMul p.1 q.2
    refine ⟨x*(Z*U),Z*U,x*(Z*U),Z*U,⟨nz,rfl⟩,⟨nz,rfl⟩,?_,?_,?_⟩
    · unfold outer; grind
    · unfold middle; grind
    · unfold jd cross; grind
  case aff.aff x y f u v g =>
    have nz := nzMul p.1 q.1
    rw [p.2,q.2,
      show outer a b (x*Z) Z (u*W) W = Z*W*(Z*W)*outer a b x 1 u 1 by unfold outer; grind,
      show middle a b (x*Z) Z (u*W) W = Z*W*(Z*W)*middle a b x 1 u 1 by unfold middle; grind,
      show jd (x*Z) Z (u*W) W = Z*W*(Z*W)*jd x 1 u 1 by unfold jd cross; grind]
    exact (symmetricOne h f g).scale (nzMul nz nz)

#print axioms SymPair.scale
#print axioms SymPair.swap
#print axioms At.crossEq
#print axioms SymPair.compare
#print axioms SymPair.valid
#print axioms secantProduct
#print axioms diagonal
#print axioms symmetricOne
#print axioms symmetric
end
end ThetaWitness.OrdinaryModel.Cubic
