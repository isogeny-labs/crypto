import AddProduct

/-! Transport the section basis, including the ambient-open quantifier,
    by a commuting pair of translations. -/
namespace ThetaSections
open Lean.Grind
noncomputable section
variable {k X : Type} [Field k] [IntModule X] {A : Space k X} {q : X → X}
    (tr : ∀ t : X, Regular A A (fun x => x+t)) (rq : Regular A A q)
    (add : ∀ x t, q (x+t) = q x + q t)

omit [Field k] in
theorem unshift (x t : X) : x + -t + t = x ∧ x + t + -t = x := by grind

omit [Field k] in
include add in
theorem slide (t x : X) : q (x + -t) = q x + -(q t) := by
  have e := add (x + -t) t
  rw [(unshift x t).1] at e
  grind

def Frame.move {V : X → Prop} (b : Frame A q V) (hv : A.opened V)
    (tr : ∀ t : X, Regular A A (fun x => x+t)) (rq : Regular A A q)
    (add : ∀ x t, q (x+t) = q x + q t) (t : X) :
    Frame A q (pre (fun y => y + q t) V) where
  n := b.n
  tail x := b.tail (x+t)
  unique y d a a' u v e := by
    apply b.unique (y + q t) d
    intro x h
    have s := e (x + -t) (by rw [slide add,h,(unshift y (q t)).2])
    rwa [(unshift x t).1] at s
  expand U h inc g r := by
    have s : A.reg (pre q (pre (fun y => y + -(q t)) U)) (g ∘ (fun x => x + -t)) := by
      have e := (tr (-t)).pull _ (rq.cont U h) _ r
      have l : pre (fun x => x + -t) (pre q U) = pre q (pre (fun y => y + -(q t)) U) := by
        funext x
        exact congrArg U (slide add t x)
      rwa [l] at e
    have i : ∀ y, V y → U (y + -(q t)) := by
      intro y v
      apply inc
      change V (y + -(q t) + q t)
      rwa [(unshift y (q t)).1]
    obtain ⟨a,c,d,e,w⟩ := b.expand _ ((tr (-(q t))).cont U h) i _ s
    refine ⟨fun y => a (y + q t),fun y => c (y + q t),
      (tr (q t)).pull _ hv _ d,fun j => (tr (q t)).pull _ hv _ (e j),?_⟩
    intro x v
    have eq := w (x+t) (by rw [add]; exact v)
    simp only [Function.comp_apply,(unshift x t).2,add] at eq
    exact eq

/-- The test uses only saturated source opens and one fixed target point. -/
def BasisAt (A : Space k X) (q : X → X) (y : X) : Prop :=
  ∀ U, A.opened (pre q U) → U y → ∃ V, A.opened V ∧ V y ∧
    (∀ z, V z → U z) ∧ Nonempty (Frame A q V)

variable (onto : ∀ x, ∃ t, q t = x)
include tr rq add onto in
theorem moveBasis {y : X} (p : BasisAt A q y) (z : X) : BasisAt A q z := by
  intro U h d
  obtain ⟨t,s⟩ := onto (y + -z)
  have j : A.opened (pre q (pre (fun w => w + -(q t)) U)) := by
    have e := (tr (-t)).cont _ h
    have l : pre (fun x => x + -t) (pre q U) = pre q (pre (fun w => w + -(q t)) U) := by
      funext x
      exact congrArg U (slide add t x)
    rwa [l] at e
  obtain ⟨V,v,b,c,⟨a⟩⟩ := p _ j (show U (y + -(q t)) by rw [show y + -(q t) = z by grind]; exact d)
  refine ⟨_,(tr (q t)).cont V v,?_,?_,⟨a.move v tr rq add t⟩⟩
  · change V (z + q t)
    rwa [show z + q t = y by grind]
  intro w hw
  have f : U (w + q t + -(q t)) := c (w + q t) hw
  rwa [(unshift w (q t)).2] at f

omit [IntModule X] in
theorem coverFromBasis {I J : Type} {C : J → Atlas.Patch k X I}
    (rq : Regular (Atlas.space C) (Atlas.space C) q)
    (b : ∀ y, BasisAt (Atlas.space C) q y) :
    FiniteCover (Atlas.space C) q where
  quotient U h z hz := by
    obtain ⟨V,v,a,c,_⟩ := b z U h hz
    obtain ⟨j,u,p,d,l⟩ := v z a
    exact ⟨j,u,p,d,fun w hw => c _ (l w hw)⟩
  basis U h z hz := b z U (rq.cont U h) hz

omit [IntModule X] in
theorem FiniteCover.atPoint (h : FiniteCover A q) (z : X) : BasisAt A q z :=
  fun U p => h.basis U (h.quotient U p) z

#print axioms unshift
#print axioms slide
#print axioms Frame.move
#print axioms BasisAt
#print axioms moveBasis
#print axioms coverFromBasis
#print axioms FiniteCover.atPoint
end
end ThetaSections
