import DegreeActual

/-! Remove both scalar hypotheses from the geometric point results.
    The polarized product still has its own geometric inputs. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k)
    (H : Cubic.Closed k)

include H

theorem shift (n : Int) : (action h H.perfect).Shift n :=
  Cubic.allShifts H (data h) (F:=phi h) (fun e => Realized.image h e) (action h H.perfect) n

theorem shifts : Shifts h H := ⟨shift h H p,shift h H (1-p)⟩

theorem curveTrace : ∀ x, phi h x + (action h H.perfect).dual x = (3-2*p) • x :=
  trace h H (shifts h H)

theorem curveBoth :
    ∃ a : Conjugates (exchange (phi h)), a.P = Axes.proj ∧ a.t = 3 ∧ a.s = -6320350935 ∧
      ∃ u v : Jordan.Seed (exchange (phi h)), u.P = Axes.proj ∧ v.P = Axes.proj ∧ u.x = v.x ∧
        ∀ e w, u.read e w = v.read (-e) (w.2,w.1) :=
  both h H (shifts h H)

theorem curveProduct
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
  exact product h H (shifts h H) S L m frob norm projection

#print axioms shift
#print axioms shifts
#print axioms curveTrace
#print axioms curveBoth
#print axioms curveProduct
end
end ThetaWitness.OrdinaryModel.Example.Geometric
