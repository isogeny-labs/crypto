import ClosedModel
import ProjectiveBase

/-! The two systems of homogeneous coordinates are over the given base. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite HomogeneousLocalization MvPolynomial
namespace ThetaSquare.Projective
attribute [local instance] MvPolynomial.gradedAlgebra

variable {ι K B : Type} [CommRing K] [CommRing B]

theorem on_scalars (u : MvPolynomial ι K →+* B) {f : MvPolynomial ι K}
    (h : IsUnit (u f)) (x : K) :
    degreeZero (homogeneousSubmodule ι K) u h
      (fromZeroRingHom (homogeneousSubmodule ι K) (Submonoid.powers f) (embedBase ι K x)) =
      u (C x) := by
  change Localization.awayLift u f h (Localization.mk (C x) (1 : Submonoid.powers f)) = _
  rw [Localization.mk_one_eq_algebraMap]
  exact IsLocalization.Away.lift_eq (S := Localization.Away f) f h _

theorem over (u : MvPolynomial ι K →+* B) (i : ι) (h : IsUnit (u (X i)))
    (s : K →+* B) (e : ∀ x, u (C x) = s x) :
    toProj (homogeneousSubmodule ι K) u (variable_deg K i) (by decide) h ≫
      projectiveBase ι K = Spec.map (CommRingCat.ofHom s) := by
  unfold toProj projectiveBase
  rw [Category.assoc,← Category.assoc (Proj.awayι _ _ _ _),Proj.awayι_toSpecZero,
    ← Spec.map_comp,← Spec.map_comp]
  apply congrArg Spec.map
  apply ConcreteCategory.hom_ext
  intro x
  exact (on_scalars u h x).trans (e x)

theorem entered_ext {S T A B : Scheme.{0}} {U V : S.Opens} (cov : U ⊔ V = ⊤)
    (a : A ≅ U.toScheme) (b : B ≅ V.toScheme) {f g : S ⟶ T}
    (l : (a.hom ≫ U.ι) ≫ f = (a.hom ≫ U.ι) ≫ g)
    (r : (b.hom ≫ V.ι) ≫ f = (b.hom ≫ V.ι) ≫ g) : f = g := by
  apply two_ext cov
  · rw [← cancel_epi a.hom,← Category.assoc,← Category.assoc,l]
  · rw [← cancel_epi b.hom,← Category.assoc,← Category.assoc,r]

end ThetaSquare.Projective

open ThetaSquare.Functions ThetaSquare.Projective
namespace ThetaSquare.Quintic
attribute [local instance] placeTopology
variable {K : Type} [Field K] (c : Model K)

theorem charts_ext {T : Scheme.{0}} {f g : scheme c ⟶ T}
    (l : enterFirst c ≫ f = enterFirst c ≫ g)
    (r : enterSecond c ≫ f = enterSecond c ≫ g) : f = g :=
  entered_ext (chart_union c)
    (window (stalkRing c) (genericPoint c) (cover c) (firstOpen c)
      (affineOpen c).isEmbedding.toHomeomorph (fun _ => rfl))
    (window (stalkRing c) (genericPoint c) (cover c) (secondOpen c)
      (second_embedding c).isEmbedding.toHomeomorph (toCurve_ring c)) l r

theorem projective_over :
    toProjective c ≫ projectiveBase (Fin 5) K = baseMap c := by
  apply charts_ext
  · rw [← Category.assoc,finiteChart_map,overFirst]
    exact over (front c) 0 _ _ (fun x => eval₂Hom_C _ _ x)
  · rw [← Category.assoc,infinityChart_map,overSecond]
    exact over (back c) 3 _ _ (fun x => eval₂Hom_C _ _ x)

theorem schemeProper : IsProper (baseMap c) := by
  rw [← projective_over]
  have := projectiveEmbedding c
  have := proper (Fin 5) K
  infer_instance

theorem smoothProjective [CharZero K] [IsAlgClosed K] :
    Smooth (baseMap c) ∧ IsProper (baseMap c) ∧
    ∃ j : scheme c ⟶ P4 K, IsClosedImmersion j ∧
      j ≫ projectiveBase (Fin 5) K = baseMap c :=
  ⟨schemeSmooth c,schemeProper c,toProjective c,projectiveEmbedding c,projective_over c⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.smoothProjective
