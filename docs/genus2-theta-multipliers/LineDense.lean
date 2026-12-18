import LineChart

/-! A neighborhood on either chart contains all but finitely many points. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

theorem clearChart (P : Point a b) (p : PlanePoly l) :
    ∃ A B, PlanePoly A ∧ PlanePoly B ∧ Live a b B ∧
      Generic a b (fun x y => localChart P l x y * B x y = A x y) := by
  cases P with
  | aff _ _ _ => exact ⟨_,_,p,.const 1,Generic.all fun _ _ _ => Ne.symm Field.zero_ne_one,
      .all fun _ _ _ => Semiring.mul_one _⟩
  | origin =>
    induction p with
    | const c => exact ⟨_,_,.const c,.const 1,Generic.all fun _ _ _ => Ne.symm Field.zero_ne_one,
        .all fun _ _ _ => Semiring.mul_one _⟩
    | left =>
      exact ⟨_,_,.left,.right,Generic.ordinate a b,(Generic.ordinate a b).mono fun x y _ h =>
        by rw [localChart,Semiring.mul_assoc,Field.inv_mul_cancel h,Semiring.mul_one]⟩
    | right =>
      exact ⟨_,_,.const 1,.right,Generic.ordinate a b,(Generic.ordinate a b).mono fun _ _ _ h =>
        Field.inv_mul_cancel h⟩
    | sum _ _ i j =>
      obtain ⟨_,_,u,v,m,e⟩ := i
      obtain ⟨_,_,w,z,n,h⟩ := j
      refine ⟨_,_,(u.times z).sum (w.times v),v.times z,
        Generic.mono (Generic.and m n) fun _ _ _ t => nzMul t.1 t.2,(e.and h).mono ?_⟩
      intro x y _ h
      rw [chartSum]; grind
    | times _ _ i j =>
      obtain ⟨_,_,u,v,m,e⟩ := i
      obtain ⟨_,_,w,z,n,h⟩ := j
      refine ⟨_,_,u.times w,v.times z,Generic.mono (Generic.and m n) fun _ _ _ t => nzMul t.1 t.2,
        (e.and h).mono ?_⟩
      intro x y _ h
      rw [chartMul]; grind

theorem planeLive (H : Closed k) (e : y*y = poly a b x) (p : PlanePoly f) (n : f x y ≠ 0) :
    Live a b f := by
  have l := (cubicTop a b).isPoly
  obtain ⟨A,B,u,v,h⟩ := p.reduce l
  rw [h x y e] at n
  obtain ⟨t,d⟩ := normLive H u v a b n
  rcases ((u.times u).sub ((l.times v).times v)).exactTop with g|⟨_,_,w,r⟩
  · exact False.elim (d (g t))
  apply (w.nonzero r).mono
  intro X i Y j
  rw [h _ _ j]
  intro bad
  apply i
  rw [← j]; grind

variable (H : Closed k) (h : CurveData a b)
include H h

theorem chartLive (p : PlanePoly l) (n : valueAt P l ≠ 0) : Live a b (localChart P l) := by
  obtain ⟨A,B,u,_,w,s⟩ := clearChart P p
  have t : ∃ x y, y*y = poly a b x ∧ A x y ≠ 0 := by
    apply Classical.byContradiction
    intro m
    have z : valueAt P l = valueAt P (fun _ _ => 0) := by
      apply chartEq H h p (.const 0)
      refine (s.and w).mono ?_
      intro x y e c
      have v : A x y = 0 := Classical.byContradiction fun r => m ⟨x,y,e,r⟩
      have j := (Field.of_mul_eq_zero (c.1.trans v)).resolve_right c.2
      exact j.trans (show 0 = localChart P (fun _ _ => 0) x y by cases P <;> rfl)
    exact n (z.trans (by cases P <;> rfl))
  obtain ⟨x,y,e,l⟩ := t
  exact (s.and (planeLive H e u l)).mono fun _ _ _ m =>
    (nonzeroMul.mp (m.1.symm ▸ m.2)).1

omit H h in
theorem fromChart {F : Point a b → k} (p : Atlas.Poly (curve P) F) :
    ∃ l, PlanePoly l ∧ ∀ Q, (curve P).dom Q → F Q = evalAt P l Q := by
  induction p with
  | const c => exact ⟨_,.const c,fun _ _ => rfl⟩
  | var j => cases j
             · exact ⟨_,.left,fun _ _ => rfl⟩
             exact ⟨_,.right,fun _ _ => rfl⟩
  | add _ _ i j =>
    obtain ⟨_,l,e⟩ := i
    obtain ⟨_,r,t⟩ := j
    exact ⟨_,l.sum r,fun Q d => by dsimp only; rw [e Q d,t Q d]; rfl⟩
  | mul _ _ i j =>
    obtain ⟨_,l,e⟩ := i
    obtain ⟨_,r,t⟩ := j
    exact ⟨_,l.times r,fun Q d => by dsimp only; rw [e Q d,t Q d]; rfl⟩
  | pow _ n i =>
    obtain ⟨_,l,e⟩ := i
    exact ⟨_,l.power n,fun Q d => by dsimp only; rw [e Q d]; rfl⟩
  | agree _ c i =>
    obtain ⟨_,l,e⟩ := i
    exact ⟨_,l,fun Q d => (c Q d).symm.trans (e Q d)⟩

omit H h in
theorem oftenDom (P : Point a b) : Often (curve P).dom := by
  apply Generic.mono (Generic.ordinate a b)
  intro x y e n
  rw [point_eq e]
  cases P
  · exact n
  exact True.intro

theorem dense (t : Atlas.Near (curve P) P U) : Often U := by
  obtain ⟨w,p,d,e⟩ := t
  obtain ⟨l,r,f⟩ := fromChart p
  have n := d.2
  rw [f P d.1,centerEval] at n
  apply Generic.mono (Generic.and (oftenDom P) (chartLive H h r n))
  intro x y eq m
  refine e _ ⟨m.1,?_⟩
  rw [f _ m.1,evalAff P l eq]
  exact m.2

#print axioms clearChart
#print axioms planeLive
#print axioms chartLive
#print axioms fromChart
#print axioms oftenDom
#print axioms dense
end
end ThetaSections.Line
