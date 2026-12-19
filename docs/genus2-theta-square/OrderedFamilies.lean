import FiniteFamilies
import ScaledCoordinates

/-! Realize the ordered pair with its two ordinates on the spectrum
of the quadratic chart algebra with one root adjoined. -/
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

abbrev presentation := Ordered c (id : Datum c → Datum c)
abbrev presentationRing := orderedRing c (datumRing c) (id : Datum c → Datum c)

omit [CharZero K] [IsAlgClosed K] in
theorem ordered_coeff (i : Fin 7) :
    (fun s : presentation c => encode c s.base i) ∈ presentationRing c :=
  coord_mem (rootCoords (datumRing c) Ordered.base (firstRoot c)) (some (generator c i))

omit [CharZero K] [IsAlgClosed K] in
theorem ordered_ordinate (p : presentation c → Aff c)
    (h : (fun s => (p s).val.1) ∈ presentationRing c)
    (e : ∀ s, s.base.v.eval (p s).val.1 = -(p s).val.2) :
    (fun s => (p s).val.2) ∈ presentationRing c := by
  have a : (fun s : presentation c => s.base.v.coeff 0) ∈ presentationRing c :=
    ordered_coeff c 2
  have b : (fun s : presentation c => s.base.v.coeff 1) ∈ presentationRing c :=
    ordered_coeff c 3
  have j := (presentationRing c).neg_mem
    ((presentationRing c).add_mem a ((presentationRing c).mul_mem b h))
  convert j using 1
  funext s
  have w := e s
  rw [decode_eval] at w
  exact (neg_eq_iff_eq_neg.mp w.symm)

theorem ordered_map :
    ∃ m : KPoints.space (presentationRing c) ⟶ pairSpace c, ∀ s : presentation c,
      evalPoint (presentationRing c) s ≫ m = pairPoint c (some s.p) (some s.q) := by
  have a : (fun s : presentation c => s.p.val.1) ∈ presentationRing c :=
    coord_mem (rootCoords (datumRing c) Ordered.base (firstRoot c)) none
  have b : (fun s : presentation c => s.q.val.1) ∈ presentationRing c := by
    have i : (fun s : presentation c => s.base.a.coeff 1) ∈ presentationRing c := ordered_coeff c 1
    have t := (presentationRing c).sub_mem ((presentationRing c).neg_mem i) a
    convert t using 1
    funext s
    change s.q.val.1 = -(s.base.a.coeff 1) - s.p.val.1
    have w : s.base.a.coeff 1 = _ := (s.showPair.coeffs c).1
    rw [w]
    ring
  obtain ⟨l,j⟩ := lift_finite c _ Ordered.p a
    (ordered_ordinate c _ a (fun s => s.showPair.eval c))
  obtain ⟨r,k⟩ := lift_finite c _ Ordered.q b
    (ordered_ordinate c _ b (fun s => (s.showPair.swap c).eval c))
  exact ⟨lift l r,fun s => by rw [comp_lift,j,k,pairPoint]⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.ordered_map
