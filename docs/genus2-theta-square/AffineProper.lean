import ProperPoints
import Mathlib.AlgebraicGeometry.Morphisms.QuasiFinite

/-! A closed subset of a proper variety contained in an affine open
has only finitely many classical points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}

theorem proper_affine_finite (Y : OverK K) [IsProper Y.hom] [IsAffine Y.left] :
    (Set.univ : Set Y.left).Finite := by
  have : AlgebraicGeometry.IsFinite Y.hom :=
    IsFinite.iff_isProper_and_isAffineHom.mpr ⟨inferInstance,inferInstance⟩
  exact (Y.hom.finite_preimage_singleton (IsLocalRing.closedPoint K)).subset
    fun z _ => Subsingleton.elim _ _

theorem finite_inside [IsAlgClosed K] [IsProper S.hom] {U : S.left.Opens}
    (u : IsAffineOpen U) {E : Set (FieldPoint S)} (h : IsClosed E)
    (i : ∀ q ∈ E, atPoint q ∈ U) : E.Finite := by
  obtain ⟨Z,j,rfl⟩ := isClosed_induced_iff.mp h
  let I := Scheme.IdealSheafData.vanishingIdeal (X := S.left) ⟨Z,j⟩
  have e : Set.range I.subschemeι = Z :=
    I.range_subschemeι.trans (Scheme.IdealSheafData.coe_support_vanishingIdeal _)
  have m : Set.range I.subschemeι ⊆ Set.range U.ι := by
    rw [e]
    intro x b
    have l : x ∈ U := by
      by_contra n
      obtain ⟨q,r,w⟩ := exists_point (S := S)
        (j.inter U.isOpen.isClosed_compl).isLocallyClosed ⟨x,b,n⟩
      exact w (i q r)
    exact ⟨⟨x,l⟩,rfl⟩
  let g := IsOpenImmersion.lift U.ι I.subschemeι m
  have : IsClosedImmersion (g ≫ U.ι) := by rw [IsOpenImmersion.lift_fac]; infer_instance
  have := IsClosedImmersion.of_comp g U.ι
  have : IsAffine U.toScheme := u
  have := isAffine_of_isAffineHom g
  let Y := Over.mk (I.subschemeι ≫ S.hom)
  have : IsProper Y.hom := inferInstanceAs (IsProper (I.subschemeι ≫ S.hom))
  have : IsAffine Y.left := isAffine_of_isAffineHom g
  have a : Z.Finite := by
    rw [← e,← Set.image_univ]
    exact (proper_affine_finite Y).image I.subschemeι
  exact a.preimage (at_injective S).injOn

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.finite_inside
