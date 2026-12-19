import FormCharts

/-! Sections from a chart ring, with denominators invertible on
a smaller neighbourhood of any specified point. -/
noncomputable section
open Polynomial AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
open ThetaSquare.Sections
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra
namespace FormChart
variable {U : (scheme c).Opens} (B : FormChart c U)

def regularSection (z : Plane.A B.f) : Γ(scheme c, U) :=
  ⟨fun _ => B.p z,fun _ _ => rfl,fun x => B.regular z x.val x.property⟩

theorem eq_regular (s t : Sections.Ring U)
    (h : ∀ y : U, (show Γ(scheme c, U) from s).val y = (show Γ(scheme c, U) from t).val y) :
    s = t := Subtype.ext (funext h)

def ringMap : Plane.A B.f →+* Sections.Ring U where
  toFun := B.regularSection c
  map_zero' := eq_regular c _ _ fun _ => map_zero B.p
  map_one' := eq_regular c _ _ fun _ => map_one B.p
  map_add' x y := eq_regular c _ _ fun _ => map_add B.p x y
  map_mul' x y := eq_regular c _ _ fun _ => map_mul B.p x y

theorem ring_constant (z : K) :
    B.ringMap c (Plane.base _ z) = remap le_top (scalars c z) :=
  eq_regular c _ _ fun _ => B.constant z

theorem denominator {W : (scheme c).Opens} (i : W ≤ U) (b : Plane.A B.f)
    (n : B.p b ≠ 0) (e : ∀ x ∈ W, (B.p b)⁻¹ ∈ stalkRing c x) :
    IsUnit (remap i (B.ringMap c b)) := by
  let v : Γ(scheme c, W) := ⟨fun _ => (B.p b)⁻¹,fun _ _ => rfl,fun x => e _ x.property⟩
  refine ⟨⟨remap i (B.ringMap c b),v,?_,?_⟩,rfl⟩
  · exact eq_regular c _ _ (fun _ => mul_inv_cancel₀ n)
  · exact eq_regular c _ _ (fun _ => inv_mul_cancel₀ n)

theorem fractions : LocalFractions (B.ringMap c) := by
  intro V i s x
  let t : Γ(scheme c, V) := s
  obtain ⟨a,b,u,k⟩ := B.fraction x.val (i x.property) _ (t.property.2 x)
  let D : (scheme c).Opens := ⟨_,regular_open c (B.p b)⁻¹⟩
  refine ⟨V ⊓ D,inf_le_left,⟨x.property,u.2⟩,a,b,
    B.denominator c _ b u.1 (fun _ e => e.2),eq_regular c _ _ ?_⟩
  intro y
  change B.p b * t.val ⟨y.val,y.property.1⟩ = B.p a
  rw [t.property.1 _ x]
  exact k

end FormChart
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.FormChart.fractions
