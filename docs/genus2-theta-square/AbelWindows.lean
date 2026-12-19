import CurveGenerators
import AbelScheme
import SurfaceValues

/-! Recovering the plane coordinates in the local ring of the target suffices. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
attribute [local instance] schemeSmooth integral_curve jac_proper surface_finiteType

theorem abel_proper : IsProper (abelMap c) := by
  have : IsProper (abelMap c ≫ jacBase c) := by rw [abel_over]; exact schemeProper c
  exact IsProper.of_comp _ (jacBase c)

theorem abel_post (p : Points c) :
    post _ _ (abelMap c) (abel_over c) (curvePoint c p) = rationalPoint c (abel c p) :=
  Subtype.ext (abel_point c p)

def ClosedAbove (z : Pic c) : Prop :=
  ∃ U : (jacScheme c).Opens, classicalPoint c z ∈ U ∧ IsClosedImmersion (abelMap c ∣_ U)

theorem closed_recovery {z : Pic c} {A : Type} [CommRing A] [Algebra K A]
    (i : Spec (CommRingCat.of A) ⟶ scheme c) [IsOpenImmersion i]
    (a : i ≫ baseMap c = toField K A)
    {x y : A} (gen : PlaneGenerators K x y)
    {s t : Pic c → K} (r : JLoc c z s) (u : JLoc c z t)
    (h : ∀ᶠ w in 𝓝 z, ∀ p : Points c, abel c p = w →
      ∃ q : Point (toField K A),
        i (place _ q) = placeOf c p ∧ s w = asHom q x ∧ t w = asHom q y) :
    ClosedAbove c z := by
  obtain ⟨U,m,g⟩ := surface_neighborhood c
    (h.and (((r.rep c).near c).and ((u.rep c).near c)))
  let S := surfaceFunction c (U := U) (r.rat c) (fun w b => (g w b).2.1.good c)
  let T := surfaceFunction c (U := U) (u.rat c) (fun w b => (g w b).2.2.good c)
  have := abel_proper c
  refine ⟨U,m,closed_window _ _ _ (abel_over c) U i a gen S T ?_⟩
  intro p b
  obtain ⟨p,rfl⟩ := curve_surj c p
  have n : classicalPoint c (abel c p) ∈ U := (abel_apply c p) ▸
    (show abelMap c (placeOf c p) ∈ U by rw [← curve_place]; exact b)
  obtain ⟨j,l,v⟩ := g _ n
  obtain ⟨q,e,eq1,eq2⟩ := j p rfl
  have k : curvePoint c p = post _ _ i a q := point_of_place c e
  refine ⟨q,congrArg Subtype.val k.symm,?_,?_⟩
  · exact (same_value _ (b := show place _ (rationalPoint c (abel c p)) ∈ U from
        (show place _ (rationalPoint c (abel c p)) = _ from rational_apply c _).symm ▸ n)
        (abel_point c p) S).trans ((jEval_rep c n S l).trans eq1)
  · exact (same_value _ (b := show place _ (rationalPoint c (abel c p)) ∈ U from
        (show place _ (rationalPoint c (abel c p)) = _ from rational_apply c _).symm ▸ n)
        (abel_point c p) T).trans ((jEval_rep c n T v).trans eq2)

end ThetaSquare.Quintic
