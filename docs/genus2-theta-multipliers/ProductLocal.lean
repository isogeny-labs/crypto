import ProductAtlas

/-! Local rational expressions on a fixed source chart. -/
namespace ThetaSections.Atlas
open Lean.Grind
variable {k X I : Type} [Field k] {c : Patch k X I} {z : X}
  {U V : X → Prop} {u v : X → k}

def Near (c : Patch k X I) (z : X) (U : X → Prop) :=
  ∃ w, Poly c w ∧ Basic c w z ∧ ∀ y, Basic c w y → U y

def Frac (c : Patch k X I) (z : X) (u : X → k) :=
  ∃ r s, Poly c r ∧ Poly c s ∧ Near c z (fun y => s y ≠ 0 ∧ u y * s y = r y)

theorem Near.mono (p : Near c z U) (h : ∀ y, U y → V y) : Near c z V := by
  obtain ⟨w,q,a,b⟩ := p
  exact ⟨w,q,a,fun y hy => h y (b y hy)⟩

theorem Near.here (p : Near c z U) : U z := by
  obtain ⟨_,_,a,b⟩ := p
  exact b _ a

theorem nonzeroMul {x y : k} : x*y ≠ 0 ↔ x ≠ 0 ∧ y ≠ 0 := by
  constructor
  · intro e
    exact ⟨fun h => e (by rw [h,Semiring.zero_mul]),fun h => e (by rw [h,Semiring.mul_zero])⟩
  rintro ⟨h,_⟩ eq
  have := Field.inv_mul_cancel h
  grind

theorem Near.both (p : Near c z U) (q : Near c z V) :
    Near c z (fun y => U y ∧ V y) := by
  obtain ⟨w,r,⟨a,b⟩,s⟩ := p
  obtain ⟨t,e,⟨_,d⟩,l⟩ := q
  refine ⟨_,r.mul e,⟨a,nonzeroMul.mpr ⟨b,d⟩⟩,fun y hy => ?_⟩
  have f := nonzeroMul.mp hy.2
  exact ⟨s _ ⟨hy.1,f.1⟩,l _ ⟨hy.1,f.2⟩⟩

theorem neighborhood (d : c.dom z) : Near c z c.dom :=
  ⟨_,.const 1,⟨d,Ne.symm Field.zero_ne_one⟩,fun _ h => h.1⟩

theorem Poly.frac (p : Poly c u) (d : c.dom z) : Frac c z u :=
  ⟨_,_,p,.const 1,(neighborhood d).mono fun _ _ =>
    ⟨Ne.symm Field.zero_ne_one,Semiring.mul_one _⟩⟩

theorem Frac.agree (p : Frac c z u) (e : Near c z (fun y => u y = v y)) : Frac c z v := by
  obtain ⟨r,s,a,b,t⟩ := p
  exact ⟨r,s,a,b,(t.both e).mono fun _ h => ⟨h.1.1,h.2 ▸ h.1.2⟩⟩

theorem Frac.mul (p : Frac c z u) (q : Frac c z v) : Frac c z (fun y => u y * v y) := by
  obtain ⟨r,s,a,b,t⟩ := p
  obtain ⟨m,n,d,e,f⟩ := q
  refine ⟨_,_,a.mul d,b.mul e,(t.both f).mono fun y h => ?_⟩
  exact ⟨nonzeroMul.mpr ⟨h.1.1,h.2.1⟩,by obtain ⟨⟨_,l⟩,_,g⟩ := h; grind⟩

theorem Frac.add (p : Frac c z u) (q : Frac c z v) : Frac c z (fun y => u y + v y) := by
  obtain ⟨r,s,a,b,t⟩ := p
  obtain ⟨m,n,d,e,f⟩ := q
  refine ⟨_,_,(a.mul e).add (d.mul b),b.mul e,(t.both f).mono fun y h => ?_⟩
  exact ⟨nonzeroMul.mpr ⟨h.1.1,h.2.1⟩,by obtain ⟨⟨_,l⟩,_,g⟩ := h; grind⟩

theorem Frac.pow (p : Frac c z u) (n : Nat) : Frac c z (fun y => (u y)^n) := by
  induction n with
  | zero =>
    obtain ⟨_,_,_,_,_,_,d,_⟩ := p
    exact ((Poly.const 1).frac d.1).agree ((neighborhood d.1).mono fun _ _ =>
      (Semiring.pow_zero _).symm)
  | succ n ih => simp only [Semiring.pow_succ]; exact ih.mul p

theorem Frac.nonzero (p : Frac c z u) (nz : u z ≠ 0) : Near c z (fun y => u y ≠ 0) := by
  obtain ⟨r,s,a,b,t⟩ := p
  obtain ⟨h,e⟩ := t.here
  have ne : r z ≠ 0 := e ▸ nonzeroMul.mpr ⟨nz,h⟩
  obtain ⟨w,q,l,m⟩ := t
  refine ⟨_,q.mul a,⟨l.1,nonzeroMul.mpr ⟨l.2,ne⟩⟩,fun y hy => ?_⟩
  obtain ⟨x,g⟩ := nonzeroMul.mp hy.2
  rw [← (m y ⟨hy.1,x⟩).2] at g
  exact (nonzeroMul.mp g).1

theorem Frac.inv (p : Frac c z u) (nz : u z ≠ 0) : Frac c z (fun y => (u y)⁻¹) := by
  have q := p.nonzero nz
  obtain ⟨r,s,a,b,t⟩ := p
  refine ⟨s,r,b,a,(t.both q).mono fun y h => ?_⟩
  rw [← h.1.2]
  exact ⟨nonzeroMul.mpr ⟨h.2,h.1.1⟩,by rw [← Semiring.mul_assoc,Field.inv_mul_cancel h.2,
    Semiring.one_mul]⟩


variable {Y T : Type} {d : Patch k Y T} {f : X → Y}

structure LocalMap (c : Patch k X I) (z : X) (d : Patch k Y T) (f : X → Y) : Prop where
  source : c.dom z
  dom : Near c z (pre f d.dom)
  coord : ∀ i, Frac c z (d.coord i ∘ f)

theorem LocalMap.poly (s : LocalMap c z d f) {g} (p : Poly d g) : Frac c z (g ∘ f) := by
  induction p with
  | const a => exact (Poly.const a).frac s.source
  | var i => exact s.coord i
  | add _ _ ih ik => exact ih.add ik
  | mul _ _ ih ik => exact ih.mul ik
  | pow _ n ih => exact ih.pow n
  | agree _ e ih => exact ih.agree (s.dom.mono fun y hy => e _ hy)

theorem LocalMap.near (s : LocalMap c z d f) {W} (p : Near d (f z) W) :
    Near c z (pre f W) := by
  obtain ⟨w,q,a,b⟩ := p
  exact (s.dom.both ((s.poly q).nonzero a.2)).mono fun _ h => b _ h

theorem LocalMap.frac (s : LocalMap c z d f) {g} (p : Frac d (f z) g) :
    Frac c z (g ∘ f) := by
  obtain ⟨r,t,a,b,h⟩ := p
  refine ((s.poly a).mul ((s.poly b).inv h.here.1)).agree ((s.near h).mono ?_)
  intro y hy
  change _ ∧ g (f y) * t (f y) = r (f y) at hy
  simp only [Function.comp_apply]
  rw [← hy.2,Semiring.mul_assoc,Field.mul_inv_cancel hy.1,Semiring.mul_one]

#print axioms Near.mono
#print axioms Near.here
#print axioms nonzeroMul
#print axioms Near.both
#print axioms neighborhood
#print axioms Poly.frac
#print axioms Frac.agree
#print axioms Frac.mul
#print axioms Frac.add
#print axioms Frac.pow
#print axioms Frac.nonzero
#print axioms Frac.inv
#print axioms LocalMap.poly
#print axioms LocalMap.near
#print axioms LocalMap.frac
end ThetaSections.Atlas
