import DegreeFraction

/-! On a dense open set, a map either lands at infinity or has
    coordinates (A(x), y B(x)). Addition preserves this description. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

variable {F G : Point a b → Point a b} {A B C D R : k → k}

def AffineMap (F : Point a b → Point a b) (A B : k → k) : Prop :=
  Almost (fun t => ∀ y e, ∃ g, F (.aff t y e) = .aff (A t) (y*B t) g)

def RegularMap (F : Point a b → Point a b) : Prop :=
  Almost (fun t => ∀ y e, F (.aff t y e) = .origin) ∨
    ∃ A B, Fraction A ∧ Fraction B ∧ AffineMap F A B

theorem RegularMap.chart (H : Closed k) (f : RegularMap F) :
    ∃ n, Nonempty (Chart F n) := by
  rcases f with z|⟨A,B,⟨X,Z,p,q,r⟩,_,h⟩
  · have nz := Ne.symm (Field.zero_ne_one (α:=k))
    refine ⟨0,⟨⟨_,_,_,_,Top.constant 1,Top.constant 0,.inl nz,
      fun _ => .inl nz,z.mono fun t i y e => ?_⟩⟩⟩
    rw [i y e]; exact ⟨rfl,nz⟩
  obtain ⟨_,_,_,l,s⟩ := p.align q
  refine Chart.reduce H l s ((r.and h).mono fun t v y e => ?_)
  obtain ⟨g,w⟩ := v.2 y e
  rw [w]; exact v.1

theorem RegularMap.origin : RegularMap (fun _ : Point a b => .origin) :=
  .inl (.all fun _ _ _ => rfl)

theorem RegularMap.ident : RegularMap (fun P : Point a b => P) := by
  refine .inr ⟨_,_,Top.variableX.isPoly.fraction,.const 1,.all fun t y e => ?_⟩
  simp only [Semiring.mul_one]
  exact ⟨e,trivial⟩

theorem RegularMap.neg (f : RegularMap F) : RegularMap (fun P => opp (F P)) := by
  rcases f with z|⟨A,B,p,q,r⟩
  · exact .inl (z.mono fun t i y e => by dsimp only; rw [i y e]; rfl)
  refine .inr ⟨_,_,p,(Fraction.const 0).sub q,r.mono fun t i y e => ?_⟩
  obtain ⟨g,w⟩ := i y e
  dsimp only
  rw [w,opp,show y*(0-B t) = -(y*B t) by grind]
  exact ⟨_,rfl⟩

variable (h : CurveData a b)

theorem RegularMap.replace (f : RegularMap F)
    (e : Almost (fun t => ∀ y g, G (.aff t y g) = F (.aff t y g))) : RegularMap G := by
  rcases f with z|⟨A,B,p,q,r⟩
  · exact .inl ((z.and e).mono fun _ u y g => (u.2 y g).trans (u.1 y g))
  exact .inr ⟨_,_,p,q,(r.and e).mono fun _ u y g => by rw [u.2 y g]; exact u.1 y g⟩

def Slope (a b t x s u v r : k) : Prop :=
  (x ≠ u ∧ (x-u)*r = s-v) ∨
  (x = u ∧ poly a b t ≠ 0 ∧ s ≠ -v ∧ 2*poly a b t*s*r = 3*x*x+a)

include h in
theorem slopeLine {m c z r : k} (e : y*y = poly a b t)
    (p : (y*s)*(y*s) = poly a b x) (q : (y*v)*(y*v) = poly a b u)
    (d : Slope a b t x s u v r)
    (l : y*s = m*x+c) (j : y*v = m*u+c) (f : Slice a b m c x u z) :
    m = y*r := by
  rcases d with ⟨ne,g⟩|⟨rfl,nz,ne,g⟩
  · have := (Field.of_mul_eq_zero (show (x-u)*(m-y*r) = 0 by grind)).resolve_left (by grind)
    grind
  have ny : y ≠ 0 := by grind
  have nv : y*s ≠ -(y*v) := by
    intro w
    have := (Field.of_mul_eq_zero (show y*(s+v) = 0 by grind)).resolve_left ny
    grind
  have eq := (signs p q).resolve_right nv
  have ns : y*s ≠ 0 := by grind
  have dn := nzMul h.two ns
  have tan := tangent f l
  have := (Field.of_mul_eq_zero (show 2*(y*s)*(m-y*r) = 0 by grind)).resolve_left dn
  grind

theorem sumAffine (l : AffineMap F A B) (j : AffineMap G C D)
    (p : Fraction A) (q : Fraction B) (s : Fraction C) (r : Fraction R)
    (sl : Almost (fun t => Slope a b t (A t) (B t) (C t) (D t) (R t))) :
    RegularMap (fun P => plus h (F P) (G P)) := by
  have w := ((((cubicTop a b).isPoly.fraction.times r).times r).sub p).sub s
  refine .inr ⟨_,_,w,(r.times (p.sub w)).sub q,
    ((l.and j).and sl).mono fun t i y e => ?_⟩
  obtain ⟨f,fl⟩ := i.1.1 y e
  obtain ⟨g,gl⟩ := i.1.2 y e
  have nv : ¬ (A t = C t ∧ y*B t = -(y*D t)) := by
    rintro ⟨a1,a2⟩
    rcases i.2 with ⟨ne,_⟩|⟨_,nz,ne,_⟩
    · exact ne a1
    have ny : y ≠ 0 := by grind
    have := (Field.of_mul_eq_zero (show y*(B t+D t) = 0 by grind)).resolve_left ny
    grind
  obtain ⟨m,c,z,u,v,o⟩ := existsSlice h f g nv
  have me := slopeLine h e f g i.2 u v o
  have zz := o.1
  dsimp only
  rw [fl,gl,slant h f g o u v,point_eq o.third]
  have ze : poly a b t*R t*R t-A t-C t = z := by grind
  rw [ze,show y*(R t*(A t-z)-B t) = -(m*z+c) by grind]
  exact ⟨_,rfl⟩

theorem RegularMap.add (H : Closed k) (f : RegularMap F) (g : RegularMap G) :
    RegularMap (fun P => plus h (F P) (G P)) := by
  have f' := f
  rcases f with z|⟨A,B,p,q,l⟩
  · exact g.replace (z.mono fun t i y e => by rw [i y e]; rfl)
  rcases g with z|⟨C,D,s,v,j⟩
  · exact f'.replace (z.mono fun t i y e => by rw [i y e,right])
  rcases p.compare s with eq|ne
  · rcases q.compare ((Fraction.const 0).sub v) with vertical|nv
    · refine .inl (((l.and j).and (eq.and vertical)).mono fun t i y e => ?_)
      obtain ⟨a1,fl⟩ := i.1.1 y e
      obtain ⟨a2,gl⟩ := i.1.2 y e
      dsimp only
      rw [fl,gl]
      exact (result h a1 a2).choose_spec.1 ⟨i.2.1,by grind⟩
    have nz := (cubicTop a b).nonzero (Ne.symm Field.zero_ne_one)
    have both := ((eq.and nv).and nz).and (l.and j)
    have den : Almost (fun t => 2*poly a b t*B t ≠ 0) := by
      refine both.mono fun t i => nzMul (nzMul h.two i.1.2) ?_
      obtain ⟨y,e⟩ := H.square (poly a b t)
      obtain ⟨u,_⟩ := i.2.1 y e
      obtain ⟨w,_⟩ := i.2.2 y e
      rw [← i.1.1.1] at w
      have ny : y ≠ 0 := by grind
      intro bad
      have c : y*D t = 0 := by rcases signs u w with d|d <;> grind
      have := (Field.of_mul_eq_zero c).resolve_left ny
      grind
    have r := (((Fraction.const 3).times p).times p).sub (.const (-a))
    have d := ((Fraction.const 2).times (cubicTop a b).isPoly.fraction).times q
    refine sumAffine h l j p q s ((d.inv den).times r) ((both.and den).mono fun t i => ?_)
    have := Field.mul_inv_cancel i.2
    exact .inr ⟨i.1.1.1.1,i.1.1.2,by grind,by grind⟩
  have den : Almost (fun t => A t-C t ≠ 0) := ne.mono fun _ _ => by grind
  refine sumAffine h l j p q s (((p.sub s).inv den).times (q.sub v))
    ((ne.and den).mono fun t i => ?_)
  have := Field.mul_inv_cancel i.2
  exact .inl ⟨i.1,by grind⟩

#print axioms RegularMap.chart
#print axioms RegularMap.origin
#print axioms RegularMap.ident
#print axioms RegularMap.neg
#print axioms RegularMap.replace
#print axioms slopeLine
#print axioms sumAffine
#print axioms RegularMap.add
end
end ThetaWitness.OrdinaryModel.Cubic
