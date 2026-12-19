import PairCover
import AffineValues
import PairSections
import SectionResidue

/-! Constancy on the completed curve with image in an affine open.
This proof uses the dimension of the space of sections of P+W. -/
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

theorem constants_only (s : Γ(scheme c, ⊤)) :
    ∃ t : K, scalar (baseMap c) t = s := by
  obtain ⟨p,_⟩ := affine_at c 0
  let x := (⟨none,True.intro⟩ : (⊤ : (scheme c).Opens))
  have m (P : Place c) : germ c 0 P (s.val x) := by
    rw [s.property.1 x ⟨P,True.intro⟩]
    exact (structure_test c _ _).mp (s.property.2 ⟨P,True.intro⟩)
  have w : abel c (some p) + abel c none ≠ 0 := by
    rw [show abel c none = 0 from rfl,add_zero]
    exact finite_ne c p
  obtain ⟨t,e⟩ := pair_sections c _ _ w (s.val x) (fun P => by
    have u := product c _ _ P (m P) (regularOne c (some p) none P)
    rwa [zero_add,mul_one] at u)
  have j : scalar (baseMap c) = scalars c := scalar_pull (X := scheme c) (scalars c)
  exact ⟨t,by rw [j]; exact Subtype.ext (funext fun y => e.trans (s.property.1 x y))⟩

theorem affine_constant {T : OverK K} (f : CObj c ⟶ T)
    {U : T.left.Opens} (h : IsAffineOpen U)
    (i : ∀ q : FieldPoint (CObj c), KPoints.atPoint (q ≫ f) ∈ U)
    (p q : FieldPoint (CObj c)) : p ≫ f = q ≫ f := by
  have m : ⊤ ≤ f.left ⁻¹ᵁ U :=
    (cover_points (CObj c).hom _ (fun x => i ((toPoint _).symm x))).ge
  apply same_on_affine h (i p) (i q)
  intro s
  obtain ⟨t,e⟩ := constants_only c (f.left.appLE U ⊤ m s)
  have a (z : FieldPoint (CObj c)) :
      openValue T.hom (toPoint T (z ≫ f)) (i z) s = t := by
    have b := openValue_app_top _ _ f.left (Over.w f) m (toPoint _ z) s
    exact b.symm.trans ((congrArg (value _ (toPoint _ z)) e.symm).trans
      (value_scalar _ (toPoint _ z) t))
  exact (a p).trans (a q).symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.affine_constant
