import PointDimensions

/-! Numerical criteria for degree and triviality in a family of lines. -/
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
open KPoints.PLine
attribute [local instance] jo_geo jo_smooth

variable (L : PLine (CObj c))

theorem hZero_bounds :
    (curveIndex c L.cl).2 - 1 ≤ (hZero c L : ℤ) ∧
      (3 ≤ (curveIndex c L.cl).2 → (hZero c L : ℤ) = (curveIndex c L.cl).2 - 1) := by
  obtain ⟨p,q,r,e⟩ := normalized c (curveIndex c L.cl).1
  rw [hZero_formula c L p q r (curveIndex c L.cl).2 (Prod.ext e.symm rfl)]
  have h := weight_le c p q
  have b : 0 ≤ weight c p q := Int.natCast_nonneg _
  unfold bound
  omega

theorem hZero_zero (d : (curveIndex c L.cl).2 = 0) :
    1 ≤ hZero c L ↔ L.cl = 0 := by
  by_cases z : (curveIndex c L.cl).1 = 0
  · have f := hZero_formula c L none none (Or.inl rfl) 0 (Prod.ext (by simpa [abel] using z) d)
    have w : weight c none none = 0 := by simp [weight,u,base]
    have a : L.cl = 0 := (curveIndex c).injective (by rw [map_zero]; exact Prod.ext z d)
    rw [f,w]
    exact iff_of_true (by decide) a
  obtain ⟨p,q,r,e⟩ := normalized c (curveIndex c L.cl).1
  rw [hZero_formula c L p q r 0 (Prod.ext e.symm d)]
  have h := weight_le c p q
  have b : 0 < weight c p q := by
    unfold weight u
    rw [Polynomial.natDegree_mul (base_ne c p) (base_ne c q)]
    cases p <;> cases q
    · exact (z (by rw [← e]; simp [abel])).elim
    all_goals simp [base]
  refine iff_of_false ?_ (fun j => z (by rw [j,map_zero]; rfl))
  unfold bound
  omega

theorem constant_on_curve (v : FieldPoint (CObj c) → K) (h : ∀ q, ScalarAt v q)
    (x y : FieldPoint (CObj c)) : v x = v y := by
  obtain ⟨r,e⟩ := scalar_section v (U := ⊤) fun q _ => h q
  obtain ⟨a,j⟩ := constants_only c r
  have t (q : FieldPoint (CObj c)) : v q = a := by
    have d : openValue (CObj c).hom (toPoint (CObj c) q) True.intro r = a :=
      (DFunLike.congr_fun (openValue_top _ _ _) _).trans
        ((congrArg (value (CObj c).hom (toPoint _ q)) j.symm).trans (value_scalar _ _ _))
    exact (e q True.intro).symm.trans d
  exact (t x).trans (t y).symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.hZero_bounds
#print axioms ThetaSquare.Quintic.hZero_zero
#print axioms ThetaSquare.Quintic.constant_on_curve
