import KernelVariation
import PointSections

/-! Coordinatewise regularity of vectors with values in fixed finite
spaces of sections implies joint regularity on the product. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
variable {E : Type} [AddCommGroup E] [Module K E]
namespace Varying
variable (W : FieldPoint S → Submodule K E) (p : FieldPoint S)
variable [Module.Finite K E] {u : FieldPoint S → E}

theorem RegularVector.near {p : FieldPoint S} (h : RegularVector u p) :
    ∀ᶠ q in 𝓝 p, RegularVector u q := by
  let b := Module.finBasis K E
  filter_upwards [eventually_all.mpr (fun i => (h (b.coord i)).near)] with q e f
  apply (scalar_sum Finset.univ
    (fun i t => b.coord i (u t) * f (b i))
    (fun i _ => (e i).mul (scalar_const _))).congr
  apply Eventually.of_forall
  intro t
  have a := congrArg f (b.sum_repr (u t))
  simp only [map_sum,map_smul,smul_eq_mul] at a
  exact a

end Varying

namespace PLine
variable {L : PLine S}

theorem regular_sum {I : Type} (s : Finset I) (u : I → FieldPoint S → K)
    (h : ∀ i ∈ s, L.RegularAt (u i) p) :
    L.RegularAt (fun q => ∑ i ∈ s, u i q) p := by
  simp only [RegularAt,div_eq_mul_inv,Finset.sum_mul] at h ⊢
  exact scalar_sum _ _ h

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Varying.RegularVector.near
