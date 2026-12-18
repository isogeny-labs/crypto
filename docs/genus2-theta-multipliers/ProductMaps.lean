import ProductLocal

/-! Testing regularity on chosen source and target charts. -/
namespace ThetaSections.Atlas
open Lean.Grind
variable {k X Y I J T R : Type} [Field k] {C : J → Patch k X I}
  {D : R → Patch k Y T} {f : X → Y}

structure Compatible (C : J → Patch k X I) : Prop where
  cover : ∀ z, ∃ j, (C j).dom z
  change : ∀ z i j, (C i).dom z → (C j).dom z → LocalMap (C i) z (C j) id

theorem domOpen (C : J → Patch k X I) (i : J) : (space C).opened (C i).dom :=
  fun _ hz => ⟨i,neighborhood hz⟩

theorem asSection {z : X} {U : X → Prop} {g : X → k} {i : J}
    (p : Near (C i) z U) (r : Frac (C i) z g) :
    ∃ j u v t, Poly (C j) u ∧ Poly (C j) v ∧ Poly (C j) t ∧
      Basic (C j) u z ∧ ∀ w, Basic (C j) u w → U w ∧ t w ≠ 0 ∧ g w = v w * (t w)⁻¹ := by
  obtain ⟨v,t,a,b,q⟩ := r
  obtain ⟨w,d,e,l⟩ := p.both q
  refine ⟨i,w,v,t,d,a,b,e,fun y hy => ?_⟩
  obtain ⟨m,n,h⟩ := l y hy
  exact ⟨m,n,by rw [← h,Semiring.mul_assoc,Field.mul_inv_cancel n,Semiring.mul_one]⟩

theorem coordReg (C : J → Patch k X I) (j : J) (i : I) :
    (space C).reg (C j).dom ((C j).coord i) :=
  fun _ h => asSection (neighborhood h) ((Poly.var i).frac h)

theorem fromSection {z : X} {U : X → Prop} {g : X → k}
    (p : (space C).reg U g) (h : U z) :
    ∃ i, Near (C i) z U ∧ Frac (C i) z g := by
  obtain ⟨j,u,v,t,a,b,d,r,w⟩ := p z h
  refine ⟨j,⟨u,a,r,fun y hy => (w y hy).1⟩,v,t,b,d,u,a,r,fun y hy => ?_⟩
  obtain ⟨_,n,l⟩ := w y hy
  exact ⟨n,by rw [l,Semiring.mul_assoc,Field.inv_mul_cancel n,Semiring.mul_one]⟩

theorem locate (a : Compatible C) (r : Regular (space C) (space D) f)
    (z : X) (i : J) (j : R) (s : (C i).dom z) (t : (D j).dom (f z)) :
    LocalMap (C i) z (D j) f := by
  obtain ⟨l,w,q,b,u⟩ := r.cont _ (domOpen D j) z t
  refine ⟨s,(a.change z i l s b.1).near ⟨w,q,b,u⟩,fun e => ?_⟩
  obtain ⟨m,⟨_,_,h,_⟩,p⟩ := fromSection (r.pull _ (domOpen D j) _ (coordReg D j e)) (z:=z) t
  exact (a.change z i m s h.1).frac p

theorem certify (h : ∀ z j, (D j).dom (f z) → ∃ i, LocalMap (C i) z (D j) f) :
    Regular (space C) (space D) f where
  cont U p z hz := by
    obtain ⟨j,w,q,b,u⟩ := p (f z) hz
    obtain ⟨i,s⟩ := h z j b.1
    exact ⟨i,s.near ⟨w,q,b,u⟩⟩
  pull U _ g p z hz := by
    obtain ⟨j,⟨w,q,b,u⟩,v⟩ := fromSection p (z:=f z) hz
    obtain ⟨i,s⟩ := h z j b.1
    exact asSection (s.near ⟨w,q,b,u⟩) (s.frac v)

theorem identity {c : Patch k X I} {z : X} (h : c.dom z) : LocalMap c z c id :=
  ⟨h,neighborhood h,fun i => (Poly.var i).frac h⟩

#print axioms domOpen
#print axioms asSection
#print axioms coordReg
#print axioms fromSection
#print axioms locate
#print axioms certify
#print axioms identity
end ThetaSections.Atlas
