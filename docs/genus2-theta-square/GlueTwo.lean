import Mathlib.AlgebraicGeometry.Gluing
import Mathlib.AlgebraicGeometry.Pullbacks
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Limits
namespace ThetaSquare.Projective
variable {S T : Scheme.{0}} {U V : S.Opens}

theorem onOverlap (f : U.toScheme ⟶ T) (g : V.toScheme ⟶ T)
    (w : S.homOfLE (show U ⊓ V ≤ U from inf_le_left) ≫ f =
      S.homOfLE (show U ⊓ V ≤ V from inf_le_right) ≫ g)
    {Z : Scheme.{0}} (a : Z ⟶ U.toScheme) (b : Z ⟶ V.toScheme) (h : a ≫ U.ι = b ≫ V.ι) :
    a ≫ f = b ≫ g := by
  let W := U ⊓ V
  have e : Set.range (a ≫ U.ι) ⊆ Set.range W.ι := by
    rw [Scheme.Opens.range_ι]
    rintro _ ⟨z,rfl⟩
    exact ⟨(a z).property,by rw [h]; exact (b z).property⟩
  let t := IsOpenImmersion.lift W.ι _ e
  have l : t ≫ S.homOfLE (show W ≤ U from inf_le_left) = a := by
    rw [← cancel_mono U.ι,Category.assoc,Scheme.homOfLE_ι]
    exact IsOpenImmersion.lift_fac _ _ _
  have r : t ≫ S.homOfLE (show W ≤ V from inf_le_right) = b := by
    rw [← cancel_mono V.ι,Category.assoc,Scheme.homOfLE_ι,← h]
    exact IsOpenImmersion.lift_fac _ _ _
  exact (congrArg (· ≫ f) l).symm.trans
    ((Category.assoc _ _ _).trans ((congrArg (t ≫ ·) w).trans
      ((Category.assoc _ _ _).symm.trans (congrArg (· ≫ g) r))))

theorem glueTwo (cov : U ⊔ V = ⊤) (f : U.toScheme ⟶ T) (g : V.toScheme ⟶ T)
    (w : S.homOfLE (show U ⊓ V ≤ U from inf_le_left) ≫ f =
      S.homOfLE (show U ⊓ V ≤ V from inf_le_right) ≫ g) :
    ∃ j : S ⟶ T, U.ι ≫ j = f ∧ V.ι ≫ j = g := by
  let W : Bool → S.Opens := fun b => if b then V else U
  have h : IsOpenCover W := by
    apply top_unique
    rw [← cov]
    exact sup_le (le_iSup W false) (le_iSup W true)
  let D := S.openCoverOfIsOpenCover W h
  let a : ∀ i, D.X i ⟶ T := fun (i : Bool) => by
    cases i
    · exact f
    · exact g
  have compat : ∀ i j, pullback.fst (D.f i) (D.f j) ≫ a i =
      pullback.snd (D.f i) (D.f j) ≫ a j := by
    rintro (i j : Bool)
    have e := pullback.condition (f := D.f i) (g := D.f j)
    cases i <;> cases j
    · exact congrArg (· ≫ f) ((cancel_mono U.ι).mp e)
    · exact onOverlap f g w _ _ e
    · exact (onOverlap f g w _ _ e.symm).symm
    · exact congrArg (· ≫ g) ((cancel_mono V.ι).mp e)
  exact ⟨D.glueMorphisms a compat,D.ι_glueMorphisms a compat false,
    D.ι_glueMorphisms a compat true⟩

theorem two_ext (cov : U ⊔ V = ⊤) {f g : S ⟶ T}
    (a : U.ι ≫ f = U.ι ≫ g) (b : V.ι ≫ f = V.ι ≫ g) : f = g := by
  let W : Bool → S.Opens := fun i => if i then V else U
  have h : IsOpenCover W := by
    apply top_unique
    rw [← cov]
    exact sup_le (le_iSup W false) (le_iSup W true)
  apply (S.openCoverOfIsOpenCover W h).hom_ext
  intro i
  cases (show Bool from i)
  · exact a
  · exact b

end ThetaSquare.Projective
