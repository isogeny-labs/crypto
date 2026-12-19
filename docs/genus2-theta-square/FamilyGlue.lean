import GlueTwo

/-! Gluing maps and testing equality on an indexed family of affine windows. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Limits
namespace ThetaSquare.Projective
variable {S T : Scheme.{0}} {α : Type} (U : α → S.Opens)

theorem glueFamily (cov : iSup U = ⊤) (f : ∀ i, (U i).toScheme ⟶ T)
    (w : ∀ i j, S.homOfLE (show U i ⊓ U j ≤ U i from inf_le_left) ≫ f i =
      S.homOfLE (show U i ⊓ U j ≤ U j from inf_le_right) ≫ f j) :
    ∃ g : S ⟶ T, ∀ i, (U i).ι ≫ g = f i := by
  let D := S.openCoverOfIsOpenCover U cov
  have compat : ∀ i j, pullback.fst (D.f i) (D.f j) ≫ f i =
      pullback.snd (D.f i) (D.f j) ≫ f j :=
    fun i j => onOverlap (f i) (f j) (w i j) _ _ pullback.condition
  exact ⟨D.glueMorphisms f compat,fun i => D.ι_glueMorphisms f compat i⟩

theorem family_ext (cov : iSup U = ⊤) {A : α → Scheme.{0}} (e : ∀ i, A i ≅ (U i).toScheme)
    {f g : S ⟶ T} (h : ∀ i, ((e i).hom ≫ (U i).ι) ≫ f = ((e i).hom ≫ (U i).ι) ≫ g) :
    f = g := by
  apply (S.openCoverOfIsOpenCover U cov).hom_ext
  intro i
  exact (cancel_epi (e i).hom).mp
    ((Category.assoc _ _ _).symm.trans ((h i).trans (Category.assoc _ _ _)))

end ThetaSquare.Projective
