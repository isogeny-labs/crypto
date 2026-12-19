import ProjCoordinates
import Mathlib.AlgebraicGeometry.ProjectiveSpectrum.Proper

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite HomogeneousLocalization MvPolynomial
namespace ThetaSquare.Projective
attribute [local instance] MvPolynomial.gradedAlgebra
variable (ι K : Type) [CommRing K]

def embedBase : K →+* (homogeneousSubmodule ι K 0) where
  toFun x := ⟨C x,isHomogeneous_C _ _⟩
  map_add' x y := Subtype.ext (map_add C x y)
  map_mul' x y := Subtype.ext (map_mul C x y)
  map_one' := Subtype.ext (map_one C)
  map_zero' := Subtype.ext (map_zero C)

def equivBase : K ≃+* (homogeneousSubmodule ι K 0) :=
  RingEquiv.ofBijective (embedBase ι K) (by
    constructor
    · exact fun x y e => MvPolynomial.C_injective _ _ (congrArg Subtype.val e)
    · rintro ⟨p,hp⟩
      have h := (totalDegree_zero_iff_isHomogeneous ι).mpr (show p.IsHomogeneous 0 from hp)
      exact ⟨_,Subtype.ext (totalDegree_eq_zero_iff_eq_C.mp h).symm⟩)

def projectiveBase : projectiveSpace ι K ⟶ Spec (CommRingCat.of K) :=
  Proj.toSpecZero (homogeneousSubmodule ι K) ≫ Spec.map (CommRingCat.ofHom (embedBase ι K))

theorem generate : Algebra.adjoin (↥(homogeneousSubmodule ι K 0))
    (Set.range (X : ι → MvPolynomial ι K)) = ⊤ := by
  let S := Algebra.adjoin (↥(homogeneousSubmodule ι K 0))
    (Set.range (X : ι → MvPolynomial ι K))
  apply top_unique
  intro p hp
  clear hp
  change p ∈ S
  induction p using MvPolynomial.induction_on with
  | C a => exact S.algebraMap_mem ⟨C a,isHomogeneous_C _ a⟩
  | add p q a b => exact S.add_mem a b
  | mul_X p i a => exact S.mul_mem a (Algebra.subset_adjoin ⟨i,rfl⟩)

theorem proper [Finite ι] : IsProper (projectiveBase ι K) := by
  have : Algebra.FiniteType (↥(homogeneousSubmodule ι K 0)) (MvPolynomial ι K) :=
    ⟨Subalgebra.fg_def.mpr ⟨_,Set.finite_range X,generate ι K⟩⟩
  have : IsIso (CommRingCat.ofHom (embedBase ι K)) :=
    (equivBase ι K).toCommRingCatIso.isIso_hom
  unfold projectiveBase
  infer_instance

end ThetaSquare.Projective
