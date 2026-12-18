import PicardPlane

/-! Local regularity on the finite chart clears every finite
    denominator, including at ramified abscissas. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}

def RegularAffine (a b : k) (f : k → k → k) : Prop :=
  ∀ x y, y*y = poly a b x → ∃ P Q, PlanePoly P ∧ PlanePoly Q ∧ Q x y ≠ 0 ∧
    OnCurve (poly a b) (fun u v => f u v*Q u v = P u v)

def CubicFraction (a b : k) (f : k → k → k) (A B D : k → k) : Prop :=
  OnCurve (poly a b) (fun u v => f u v*D u = A u+v*B u)

theorem Top.equalDegree (H : Closed k) (p : Top n a A) (q : Top m b B)
    (na : a ≠ 0) (nb : b ≠ 0) (eq : ∀ t, A t = B t) : n = m := by
  have le {n m : Nat} {a b : k} {A B : k → k} (p : Top n a A) (q : Top m b B)
      (na : a ≠ 0) (eq : ∀ t, A t = B t) : n ≤ m := by
    by_cases lt : m < n
    · obtain ⟨t,h⟩ := H.witness ((p.minus q lt).nonzero na)
      exact (h (by rw [eq]; grind)).elim
    omega
  exact Nat.le_antisymm (le p q na eq) (le q p nb (fun t => (eq t).symm))

theorem normLive (H : Closed k) (p : Poly A) (q : Poly B) (a b : k)
    (nz : A x+y*B x ≠ 0) : ∃ t, A t*A t - poly a b t*B t*B t ≠ 0 := by
  by_cases u : ∃ t, A t*A t - poly a b t*B t*B t ≠ 0
  · exact u
  have e (t : k) : A t*A t = poly a b t*B t*B t := by
    have ne : A t*A t - poly a b t*B t*B t = 0 := by grind
    grind
  rcases q.exactTop with z|⟨m,c,g,d⟩
  · have eq := e x
    rw [z] at eq
    have ax := Field.of_mul_eq_zero (show A x*A x = 0 by grind)
    have := z x
    grind
  have v := (((cubicTop a b).times g).times g)
  have live := nzMul (nzMul (Ne.symm (Field.zero_ne_one (α:=k))) d) d
  rcases p.exactTop with z|⟨n,w,h,l⟩
  · obtain ⟨t,ne⟩ := H.witness (v.nonzero live)
    have := e t
    have := z t
    grind
  have := (h.times h).equalDegree H v (nzMul l l) live e
  omega

theorem RegularAffine.fraction (H : Closed k) (r : RegularAffine a b f) :
    ∃ A B D, Poly A ∧ Poly B ∧ Poly D ∧ (∃ t, D t ≠ 0) ∧ CubicFraction a b f A B D := by
  obtain ⟨y,e⟩ := H.square (poly a b 0)
  obtain ⟨P,Q,p,q,nz,eq⟩ := r _ _ e
  have l := (cubicTop a b).isPoly
  obtain ⟨A,B,i,j,s⟩ := p.reduce l
  obtain ⟨C,D,u,v,t⟩ := q.reduce l
  rw [t _ _ e] at nz
  refine ⟨_,_,_,(i.times u).sub ((l.times j).times v),(j.times u).sub (i.times v),
    (u.times u).sub ((l.times v).times v),normLive H u v a b nz,?_⟩
  refine Almost.mono eq fun x h y m => ?_
  have w := h y m
  dsimp only at w
  rw [s x y m,t x y m] at w
  grind

variable (H : Closed k) (h : CurveData a b)
include H h

theorem RegularAffine.cancelAt (r : RegularAffine a b f)
    (p : Poly A) (q : Poly B) (d : Poly D) (rep : CubicFraction a b f A B D) (z : D x = 0)
    (e : y*y = poly a b x) :
    A x+y*B x = 0 ∧ (y = 0 → B x = 0) := by
  obtain ⟨P,Q,u,v,nz,eq⟩ := r _ _ e
  have l := (cubicTop a b).isPoly
  obtain ⟨U,V,i,j,s⟩ := u.reduce l
  obtain ⟨M,N,w,t,g⟩ := v.reduce l
  have c := coefficientEq H h.two ((cubicTop a b).nonzero (Ne.symm Field.zero_ne_one))
    ((p.times w).sum ((l.times q).times t)) ((p.times t).sum (q.times w)) (d.times i) (d.times j)
    (Almost.mono (Almost.and rep eq) fun X o Y m => by
      have left := o.1 Y m
      have right := o.2 Y m
      dsimp only at right
      rw [s X Y m,g X Y m] at right
      grind)
  have L := c.1 x
  have R := c.2 x
  rw [g _ _ e] at nz
  constructor
  · exact (Field.of_mul_eq_zero (show (A x+y*B x)*(M x+y*N x) = 0 by grind)).resolve_right nz
  intro zero
  have m : M x ≠ 0 := by grind
  have ax := (Field.of_mul_eq_zero (show A x*M x = 0 by grind)).resolve_right m
  exact (Field.of_mul_eq_zero (show B x*M x = 0 by grind)).resolve_right m

omit H h in
theorem Poly.factor (p : Poly A) (e : A x = 0) :
    ∃ G, Poly G ∧ ∀ t, A t = (t-x)*G t := by
  obtain ⟨n,c,s⟩ := p
  obtain ⟨G,g,q⟩ := s.pad.divide x
  exact ⟨G,g.isPoly,fun t => by have := q t; grind⟩

theorem RegularAffine.clear (r : RegularAffine a b f) (p : Poly A) (q : Poly B)
    (d : Top n u D) (live : ∃ t, D t ≠ 0) (rep : CubicFraction a b f A B D) :
    ∃ C E, Poly C ∧ Poly E ∧ OnCurve (poly a b) (fun x y => f x y = C x+y*E x) := by
  induction n generalizing A B D u with
  | zero =>
    cases d
    obtain ⟨t,ne⟩ := live
    refine ⟨_,_,p.times (.const u⁻¹),q.times (.const u⁻¹),Almost.mono rep fun x c y e => ?_⟩
    have := Field.mul_inv_cancel ne
    have := c y e
    grind
  | succ n ih =>
    by_cases zero : u = 0
    · subst u
      obtain ⟨_,s⟩ := d.drop
      exact ih p q s live rep
    obtain ⟨x,z⟩ := H.root d (by omega) zero
    obtain ⟨y,e⟩ := H.square (poly a b x)
    have l := r.cancelAt H h p q d.isPoly rep z e
    have j := (r.cancelAt H h p q d.isPoly rep z (y:=-y) (by grind)).1
    have bx : B x = 0 := by
      by_cases c : y = 0
      · exact l.2 c
      exact (Field.of_mul_eq_zero (show 2*y*B x = 0 by grind)).resolve_left (nzMul h.two c)
    obtain ⟨C,L,m⟩ := p.factor (x:=x) (by grind)
    obtain ⟨E,J,w⟩ := q.factor bx
    obtain ⟨G,g,s⟩ := d.divide x
    obtain ⟨t,ne⟩ := live
    refine ih L J g ⟨t,by have := s t; grind⟩ ?_
    refine Almost.mono (Almost.and rep (.away x)) fun a i b c => ?_
    have := m a
    have := w a
    have := s a
    have := i.1 b c
    have := (Field.of_mul_eq_zero
      (show (a-x)*(f a b*G a-(C a+b*E a)) = 0 by grind)).resolve_left (by grind)
    grind

theorem RegularAffine.polynomial (r : RegularAffine a b f) :
    ∃ A B, Poly A ∧ Poly B ∧ OnCurve (poly a b) (fun x y => f x y = A x+y*B x) := by
  obtain ⟨A,B,D,p,q,⟨_,_,d⟩,l,rep⟩ := r.fraction H
  exact r.clear H h p q d l rep

#print axioms Top.equalDegree
#print axioms normLive
#print axioms RegularAffine.fraction
#print axioms RegularAffine.cancelAt
#print axioms Poly.factor
#print axioms RegularAffine.clear
#print axioms RegularAffine.polynomial
end
end ThetaWitness.OrdinaryModel.Cubic
