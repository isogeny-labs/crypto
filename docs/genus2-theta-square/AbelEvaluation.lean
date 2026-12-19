import CurveResidue
import EquationBasis
import ImageComparison

/-! Pull a local equation on the surface back along the closed Abel immersion. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Opposite ThetaSquare.Functions Scheme.Modules
variable (a : Pic c)

omit [CharZero K] [IsAlgClosed K] in
theorem eval_congr_point {X : Scheme.{0}} {l : X ⟶ Spec (CommRingCat.of K)} {W : X.Opens}
    {p q : Point l} (e : p = q) (h : place l p ∈ W) (k : place l q ∈ W) :
    openValue l p h = openValue l q k := by
  subst q
  rfl

theorem abel_eval {U : (jacScheme c).Opens}
    (s : Γ(jacScheme c, U)) (p : Points c) (h : placeOf c p ∈ abelMap c ⁻¹ᵁ U)
    (k : classicalPoint c (abel c p) ∈ U) :
    cEval c p h ((abelMap c).app U s) = jEval c _ k s := by
  have m : place (baseMap c) (curvePoint c p) ∈ abelMap c ⁻¹ᵁ U := by rw [curve_place]; exact h
  have w := openValue_app _ _ _ (abel_over c) (V := abelMap c ⁻¹ᵁ U) le_rfl
    (curvePoint c p) m s
  have t : post _ _ _ (abel_over c) (curvePoint c p) = rationalPoint c (abel c p) :=
    Subtype.ext (abel_point c p)
  rw [Scheme.Hom.appLE_eq_app] at w
  exact w.trans (DFunLike.congr_fun (eval_congr_point t _ (show
    place (jacBase c) (rationalPoint c (abel c p)) ∈ U by
      rw [show place (jacBase c) (rationalPoint c (abel c p)) = _ from rational_apply c _]
      exact k)) s)

theorem restriction_value {z : Points c} {e : Pic c → K}
    (k : Equation c a (abel c z) e) :
    ∃ V : (scheme c).Opens, placeOf c z ∈ V ∧
      ∃ s : Sections.Sec (restrictedIdeal c a) V, Sections.Basis (restrictedIdeal c a) V s ∧
        ∀ p (h : placeOf c p ∈ V),
          cEval c p h (toRegular c (restrictionMap c a) V s) = e (abel c p) := by
  obtain ⟨U,hz,t,b,w⟩ := equation_basis c a k
  have u (p : Points c) : placeOf c p ∈ abelMap c ⁻¹ᵁ U ↔ classicalPoint c (abel c p) ∈ U := by
    change abelMap c (placeOf c p) ∈ U ↔ _
    rw [abel_apply]
    exact Iff.rfl
  refine ⟨_,(u z).mpr hz,_,Sections.pull_basis (abelMap c) b,fun p h => ?_⟩
  have d := Sections.pulled_value (abelMap c) (idealInclusion c a) U t
  exact (congrArg (cEval c p h) d).trans
    ((abel_eval c _ p h ((u p).mp h)).trans (w _ _))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.restriction_value
