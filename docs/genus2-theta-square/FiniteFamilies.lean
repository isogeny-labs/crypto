import AffineFraction
import PairCover

/-! Two elements of a coordinate ring satisfying the plane equation
give a morphism from its spectrum into the completed curve. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
attribute [local instance] jo_proper jo_integral
attribute [local instance] co_smooth co_proper co_integral co_geo smooth_product
  integral_product proper_prod
open Polynomial
variable {D : Type} (A : Coord K D) (p : D → Aff c)

theorem lift_finite (hx : (fun z => (p z).val.1) ∈ A)
    (hy : (fun z => (p z).val.2) ∈ A) :
    ∃ m : KPoints.space A ⟶ CObj c, ∀ z, evalPoint A z ≫ m = nameC c (some (p z)) := by
  let x : A := ⟨_,hx⟩
  let y : A := ⟨_,hy⟩
  have h : y^2 = aeval x c.f := by
    apply Subtype.ext
    funext z
    change (Affine.atPoint A z) (y^2) = (Affine.atPoint A z) (aeval x c.f)
    rw [map_pow,← aeval_algHom_apply]
    exact (p z).property
  let φ := Plane.evaluate c.f x y h
  let φ₀ := CommRingCat.ofHom φ.toRingHom
  have i : Spec.map φ₀ ≫ enterFirst c ≫ baseMap c = toField K A := by
    have u : CommRingCat.ofHom (algebraMap K (R c)) ≫ φ₀ =
        CommRingCat.ofHom (algebraMap K A) :=
      CommRingCat.hom_ext (RingHom.ext φ.commutes)
    rw [overFirst,toField,← Spec.map_comp,u]
  refine ⟨Over.homMk (Spec.map φ₀ ≫ enterFirst c) ((Category.assoc _ _ _).trans i),fun z => ?_⟩
  have b : (Affine.atPoint A z).comp φ = frontEval c (p z) := by
    apply Plane.eval_ext c.f
    · rw [AlgHom.comp_apply,show φ (Plane.px _) = x from Plane.eval_x _ _ _ _]
      exact (Plane.eval_x _ _ _ _).symm
    · rw [AlgHom.comp_apply,show φ (Plane.py _) = y from Plane.eval_y _ _ _ _]
      exact (Plane.eval_y _ _ _ _).symm
  have j : φ₀ ≫ CommRingCat.ofHom (Affine.atPoint A z).toRingHom =
      CommRingCat.ofHom (frontEval c (p z)).toRingHom :=
    CommRingCat.hom_ext (congrArg AlgHom.toRingHom b)
  apply Over.OverMorphism.ext
  change Spec.map (CommRingCat.ofHom (Affine.atPoint A z).toRingHom) ≫
    Spec.map φ₀ ≫ enterFirst c = (curvePoint c (some (p z))).val
  rw [← Category.assoc,← Spec.map_comp,j]
  exact congrArg Subtype.val (point_of_place c (at_front c (p z))).symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.lift_finite
