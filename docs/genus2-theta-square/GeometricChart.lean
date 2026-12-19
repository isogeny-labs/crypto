import SpecValues
import TensorDomain
import Mathlib.AlgebraicGeometry.Geometrically.Integral

/-! Geometric integrality of the spectrum of an integral K-algebra of functions. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
open scoped TensorProduct
open ThetaSquare.Affine

theorem integral_iso {S T : Scheme.{0}} (e : S ≅ T)
    [AlgebraicGeometry.IsIntegral T] : AlgebraicGeometry.IsIntegral S := by
  have : Nonempty S := Nonempty.map e.inv (inferInstance : Nonempty T)
  exact isIntegral_of_isOpenImmersion e.hom

theorem affine_integral {T : Type} (A : Coord K T) [IsDomain A] :
    GeometricallyIntegral (toField K A) := by
  constructor
  intro L _ y Z f g h
  let : Algebra K L := (Spec.preimage y).hom.toAlgebra
  have : IsDomain (A ⊗[K] L) := tensor_domain A L
  have a : toField K L = y := Spec.map_preimage y
  have u := isPullback_SpecMap_of_isPushout _ _ _ _ (CommRingCat.isPushout_tensorProduct K A L)
  rw [← a] at h
  let e : Z ≅ Spec (CommRingCat.of (A ⊗[K] L)) := h.isoIsPullback _ _ u
  exact integral_iso e

theorem integral_on_window {T L : Type} [Field L] (A : Coord K T) [IsDomain A]
    {y : Spec (CommRingCat.of L) ⟶ Spec (CommRingCat.of K)}
    {f : Z ⟶ X} {g : Z ⟶ Spec (CommRingCat.of L)} (h : IsPullback f g k y)
    (U : X.Opens) (e : Spec (CommRingCat.of A) ≅ U.toScheme)
    (a : (e.hom ≫ U.ι) ≫ k = toField K A) :
    AlgebraicGeometry.IsIntegral (f ⁻¹ᵁ U).toScheme := by
  have w := (isPullback_morphismRestrict f U).paste_vert h
  have m : (U.ι ≫ k) ≫ 𝟙 _ = e.inv ≫ toField K A := by
    rw [← a,Category.assoc e.hom,e.inv_hom_id_assoc,Category.comp_id]
  have b : IsPullback ((f ∣_ U) ≫ e.inv) ((f ⁻¹ᵁ U).ι ≫ g) (toField K A) y :=
    w.of_iso (Iso.refl _) e.symm (Iso.refl _) (Iso.refl _)
      (Category.id_comp _).symm (by simp) m (by simp)
  exact (affine_integral A).geometrically_isIntegral y _ _ b

end ThetaSquare.Geometric
#print axioms ThetaSquare.Geometric.affine_integral
