import PointDegree
import AffineSections
import BasicUnit

/-! The two regularity domains of X and its inverse. -/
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
open ThetaSquare.Functions

omit [CharZero K] [IsAlgClosed K] in
theorem domain_front (p : scheme c) :
    p ∈ firstOpen c ↔ xcoord c ∈ stalkRing c p := by
  cases p with
  | none =>
    exact iff_of_false (by rintro ⟨_,e⟩; cases e) (x_not_regular c)
  | some P => exact iff_of_true ⟨P,rfl⟩ (Chart.base_mem _ P _)

omit [CharZero K] [IsAlgClosed K] in
theorem domain_back (p : scheme c) :
    p ∈ secondOpen c ↔ recip c ∈ stalkRing c p := by
  change p ∈ Set.range (toCurve c) ↔ _
  rw [toCurve_range]
  rfl

omit [CharZero K] [IsAlgClosed K] in
theorem values_nonzero (U V : (scheme c).Opens) (f : FF c) (n : f ≠ 0)
    (s : Γ(scheme c, V)) (t : ∀ p, s.val p = f)
    (r : ∀ p, p ∈ U ↔ f⁻¹ ∈ stalkRing c p) (q : Point (baseMap c))
    (i : place (baseMap c) q ∈ V) :
    openValue (baseMap c) q i s ≠ 0 ↔ place (baseMap c) q ∈ U := by
  constructor
  · intro h
    have e := (openValue_ne _ _ i s).mpr h
    have a := unit_basic (X := curve c) (stalkRing c) (genericPoint c) (cover c) _ i s e
    exact (r _).mpr ((t _ ▸ a : Chart.UnitAt _ f).2)
  intro j
  let W := U ⊓ V
  let l : W ≤ V := inf_le_right
  let z : Γ(scheme c, W) := ⟨fun _ => f⁻¹,fun _ _ => rfl,fun p => (r _).mp p.property.1⟩
  have h : place (baseMap c) q ∈ W := ⟨j,i⟩
  let b := (scheme c).presheaf.map (homOfLE l).op s
  have e : b*z = 1 := by
    apply Subtype.ext
    funext p
    change s.val ⟨p.val,l p.property⟩ * f⁻¹ = 1
    rw [t,mul_inv_cancel₀ n]
  have d : openValue (baseMap c) q h b = openValue (baseMap c) q i s :=
    openValue_restrict _ _ _ _ _
  rw [← d]
  exact left_ne_zero_of_mul_eq_one
    ((map_mul (openValue (baseMap c) q h) b z).symm.trans
      ((congrArg _ e).trans (map_one _)))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.values_nonzero
