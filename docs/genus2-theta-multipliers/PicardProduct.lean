import ProductGroup

/-! A comparison interface for the source product. The existence of
    section frames and the comparison with product duality
    remain geometric obligations. Neither an adjoint value nor a norm
    is prescribed by the interface. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k)
    (H : Closed k)

structure FactorComparison
    (L : ThetaIntersection.Adjoints (OrdinarySites (Axes (Points h)))) : Prop where
  swap : ∀ v, L.rel () () (exchange (phi h)) v →
    ∀ z, swapPull h H (paired h z) = paired h (v z)
  proj : ∀ v, L.rel () () Axes.proj v → ∀ z, projPull h (paired h z) = paired h (v z)

variable (L : ThetaIntersection.Adjoints (OrdinarySites (Axes (Points h))))
  (m : SevenFactor.ProductModel (productSpace h) L) (c : FactorComparison h H L)
include m c

theorem compareSwap : L.rel () () (exchange (phi h)) (backExchange h H) := by
  have add (x y : Axes (Points h)) :
      exchange (phi h) (x+y) = exchange (phi h) x + exchange (phi h) y :=
    Axes.ext ((action h H.perfect).add _ _) rfl
  obtain ⟨v,g⟩ := m.adjoint _ add (swapReg h)
  rw [← swapUnique h H v (c.swap v g)]
  exact g

theorem compareProj : L.rel () () Axes.proj Axes.proj := by
  have add (x y : Axes (Points h)) : Axes.proj (x+y) = Axes.proj x + Axes.proj y :=
    Axes.ext rfl (AddCommMonoid.add_zero _).symm
  obtain ⟨v,g⟩ := m.adjoint _ add (projReg h)
  have eq := projUnique h H v (c.proj v g)
  rw [eq] at g
  exact g

theorem factorProduct (sum : ThetaSections.Regular (four h) (productSpace h)
    (fun z => z.1 + z.2)) :
    ∃ r : SevenFactor (exchange (phi h)), ∃ yes : r.RationalSeven,
      r.P = Axes.proj ∧ r.V = backExchange h H ∧ L.rel () () (r.U yes) (r.W yes) ∧
      L.rel () () (r.pair yes).lam (fun x => (3:Int) • x - (r.pair yes).lam x) ∧
      Function.Injective (SevenFactor.Image.a : SevenFactor.Image r → Axes (Points h)) ∧
      ThetaSections.Regular (productSpace h) (SevenFactor.Image.space r (chartSquare h sum))
        (SevenFactor.Image.sectionMap r yes) := by
  exact curveProduct h H (chartSquare h sum) L m (compareSwap h H L m c) (backNorm h H) (compareProj h H L m c)

#print axioms compareSwap
#print axioms compareProj
#print axioms factorProduct
end
end ThetaWitness.OrdinaryModel.Example.Geometric
