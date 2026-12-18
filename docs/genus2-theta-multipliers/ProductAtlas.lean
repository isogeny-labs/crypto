import ImageSpace

/-! A chart description of opens and regular functions. -/
namespace ThetaSections.Atlas
open Lean.Grind
variable {k X I J : Type} [Field k]

structure Patch (k X I : Type) where
  dom : X → Prop
  coord : I → X → k

inductive Poly (c : Patch k X I) : (X → k) → Prop
  | const (a : k) : Poly c (fun _ => a)
  | var (i : I) : Poly c (c.coord i)
  | add {u v} : Poly c u → Poly c v → Poly c (fun z => u z + v z)
  | mul {u v} : Poly c u → Poly c v → Poly c (fun z => u z * v z)
  | pow {u} : Poly c u → (n : Nat) → Poly c (fun z => (u z)^n)
  | agree {u v} : Poly c u → (∀ z, c.dom z → u z = v z) → Poly c v

def Basic (c : Patch k X I) (u : X → k) (z : X) := c.dom z ∧ u z ≠ 0

def space (C : J → Patch k X I) : Space k X where
  opened U := ∀ z, U z → ∃ j u, Poly (C j) u ∧ Basic (C j) u z ∧
    ∀ w, Basic (C j) u w → U w
  reg U f := ∀ z, U z → ∃ j u v t, Poly (C j) u ∧ Poly (C j) v ∧ Poly (C j) t ∧
    Basic (C j) u z ∧ ∀ w, Basic (C j) u w → U w ∧ t w ≠ 0 ∧ f w = v w * (t w)⁻¹
  glue := by
    intro U f _ loc z hz
    obtain ⟨W,g,_,wz,inc,r,e⟩ := loc z hz
    obtain ⟨j,u,v,t,hu,hv,ht,hz',all⟩ := r z wz
    refine ⟨j,u,v,t,hu,hv,ht,hz',fun w hw => ?_⟩
    obtain ⟨a,b,c⟩ := all w hw
    exact ⟨inc w a,b,(e w a).trans c⟩

structure Sub (c d : Patch k X I) (f : X → X) : Prop where
  dom : ∀ z, c.dom z → d.dom (f z)
  coord : ∀ i, Poly c (d.coord i ∘ f)

variable {c d : Patch k X I} {f : X → X}
theorem Sub.poly (s : Sub c d f) {u} (p : Poly d u) : Poly c (u ∘ f) := by
  induction p with
  | const a => exact .const a
  | var i => exact s.coord i
  | add _ _ ih ik => exact ih.add ik
  | mul _ _ ih ik => exact ih.mul ik
  | pow _ n ih => exact ih.pow n
  | agree _ e ih => exact ih.agree (fun z hz => e _ (s.dom z hz))

theorem regular (C : J → Patch k X I)
    (h : ∀ z j, (C j).dom (f z) → ∃ i, (C i).dom z ∧ Sub (C i) (C j) f) :
    Regular (space C) (space C) f where
  cont U o z hz := by
    obtain ⟨j,u,p,⟨d,n⟩,inc⟩ := o (f z) hz
    obtain ⟨i,b,s⟩ := h z j d
    exact ⟨i,_,s.poly p,⟨b,n⟩,fun w hw => inc _ ⟨s.dom w hw.1,hw.2⟩⟩
  pull U _ g r z hz := by
    obtain ⟨j,u,v,t,p,q,l,⟨d,n⟩,inc⟩ := r (f z) hz
    obtain ⟨i,b,s⟩ := h z j d
    exact ⟨i,_,_,_,s.poly p,s.poly q,s.poly l,⟨b,n⟩,
      fun w hw => inc _ ⟨s.dom w hw.1,hw.2⟩⟩

#print axioms Sub.poly
#print axioms regular
end ThetaSections.Atlas
