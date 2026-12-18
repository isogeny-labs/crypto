import ModelShift

/-! The actual coordinate action. Keep the residual geometric
    hypotheses separate from the construction of the automorphism. -/
namespace ThetaWitness.OrdinaryModel.Example.Realized
open Lean.Grind ThetaCover.Diagram
noncomputable section

attribute [local instance] pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k)
  (roots : ∀ t : k, ∃ s, s^FrobField.primeSize = t)

theorem image {x y : k} (e : y*y = poly (h.read curve.A) (h.read curve.B) x) :
    ∃ f, phi h (.aff x y e) = .aff (x^size) (y^size) f :=
  ⟨_,Cubic.onCurve (geometry h).2.1 (geometry h).2.2.1 e⟩

include roots in
theorem action : Auto (phi h) := by
  have a := (geometry h).2.1
  have b := (geometry h).2.2.1
  refine ⟨Cubic.preserve a b (data h),Cubic.onto a b ?_,Cubic.injective a b⟩
  intro t
  obtain ⟨u,rfl⟩ := roots t
  obtain ⟨v,rfl⟩ := roots u
  exact ⟨v,by rw [show size = FrobField.primeSize*FrobField.primeSize by decide,
    FrobField.nested]⟩

variable {w : k} (square : w*w = h.read curve.D)

omit [IsCharP k FrobField.primeSize] in
include square in
theorem sevenPoint : ∃ P : Points h, P ≠ 0 ∧ (7:Int) • P = 0 ∧ phi h P = -P := by
  let g := (lines h).model
  let chart := g.axes (show phi h 0 = 0 from rfl)
  obtain ⟨nz,killed,_,anti⟩ := chart.evidence (signed h square) sevenX
  let P := g.pt (h.read sevenX.u.1) (w*h.read sevenX.u.2)
  refine ⟨P,fun eq => nz (Axes.ext eq rfl),congrArg Axes.x killed,congrArg Axes.x anti⟩

omit [IsCharP k FrobField.primeSize] in
include square in
theorem nontrivial : ∃ P : Points h, phi h P ≠ P := by
  obtain ⟨P,nz,killed,anti⟩ := sevenPoint h square
  refine ⟨P,fun eq => ?_⟩
  have two : (2:Int) • P = 0 := by
    rw [show (2:Int) = 1+1 by decide,IntModule.add_zsmul,IntModule.one_zsmul]
    rw [eq] at anti
    exact (congrArg (fun x => x + P) anti).trans (AddCommGroup.neg_add_cancel P)
  have bad : (7:Int) ∣ 2 := annihilator nz primes.1 killed two
  exact (show ¬ (7:Int) ∣ 2 by decide) bad

structure Inputs : Prop where
  first : (action h roots).Shift p
  second : (action h roots).Shift (1-p)
  seven : ∀ x : Points h, ∃ y, (7:Int) • y = x

namespace Inputs
variable (r : Inputs h roots)
include r square

def complete (square : w*w = h.read curve.D) (r : Inputs h roots) : Degrees (phi h) :=
  (action h roots).degrees r.first r.second r.seven
    (sevenPoint h square).choose_spec.1 (sevenPoint h square).choose_spec.2.1

theorem trace : ∀ x, phi h x + (action h roots).dual x = (3-2*p) • x :=
  Realized.trace h (complete h roots square r) square

theorem both (cap : ∃ f : {x : (Points h) // (7:Int) • x = 0} → Fin 49, Function.Injective f)
    (thirds : ∀ x : (Points h), ∃ y, y+y+y = x) :
    ∃ a : Conjugates (exchange (phi h)), a.P = Axes.proj ∧ a.t = 3 ∧ a.s = -6320350935 ∧
      ∃ u v : Jordan.Seed (exchange (phi h)), u.P = Axes.proj ∧ v.P = Axes.proj ∧ u.x = v.x ∧
        ∀ e w, u.read e w = v.read (-e) (w.2,w.1) :=
  Realized.both h (complete h roots square r) square cap thirds

theorem product (cap : ∃ f : {x : (Points h) // (7:Int) • x = 0} → Fin 49, Function.Injective f)
    {A : ThetaSections.Space k (Axes (Points h))} (S : ThetaSections.Square A)
    (L : ThetaIntersection.Adjoints (OrdinarySites (Axes (Points h))))
    (m : SevenFactor.ProductModel A L)
    {v : Axes (Points h) → Axes (Points h)}
    (frob : L.rel () () (exchange (phi h)) v) (norm : ∀ z, v (exchange (phi h) z) = p • z)
    (projection : L.rel () () Axes.proj Axes.proj) :
    ∃ r : SevenFactor (exchange (phi h)), ∃ yes : r.RationalSeven,
      r.P = Axes.proj ∧ r.V = v ∧ L.rel () () (r.U yes) (r.W yes) ∧
      L.rel () () (r.pair yes).lam (fun x => (3:Int) • x - (r.pair yes).lam x) ∧
      Function.Injective (SevenFactor.Image.a : SevenFactor.Image r → Axes (Points h)) ∧
      ThetaSections.Regular A (SevenFactor.Image.space r S)
        (SevenFactor.Image.sectionMap r yes) := by
  exact Realized.product h (complete h roots square r) square cap S L m frob norm projection

end Inputs
#print axioms image
#print axioms action
#print axioms sevenPoint
#print axioms nontrivial
#print axioms Inputs.complete
#print axioms Inputs.trace
#print axioms Inputs.both
#print axioms Inputs.product
end
end ThetaWitness.OrdinaryModel.Example.Realized
