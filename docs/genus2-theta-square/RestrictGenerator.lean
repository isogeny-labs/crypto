import AbelEvaluation
import ReadPolynomial
import PointParameter
import IncidenceCut

/-! The restricted generator on the curve, at ordinary contacts and off the cut. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Opposite ThetaSquare.Functions Scheme.Modules
variable (a : Pic c)
open Polynomial

theorem generates_from_section {z : Points c} {x : Patch c} {V : (scheme c).Opens}
    (h : placeOf c z ∈ V) (s : Sections.Sec (restrictedIdeal c a) V)
    (b : Sections.Basis (restrictedIdeal c a) V s)
    (d : GivesBasis c x (placeOf c z) ((toRegular c (restrictionMap c a) V s).val ⟨_,h⟩)) :
    Generates c (restrictionMap c a) x (placeOf c z) :=
  ⟨V,h,s,b,Units.mk0 _ d.1,rfl,d.2.1,by
    rw [Units.val_inv_eq_inv_val,Units.val_mk0]; exact d.2.2⟩

theorem generates_away {p q z : Points c} (m : abel c z ∉ thetaAt c a)
    (n : ¬(z = p ∨ z = q)) :
    Generates c (restrictionMap c a) (-pairLine c p q) (placeOf c z) := by
  obtain ⟨e,k⟩ := equation_exists c a (abel c z)
  obtain ⟨V,h,s,b,d⟩ := restriction_value c a k
  let t := toRegular c (restrictionMap c a) V s
  have r : cEval c z h t ≠ 0 := (d z h).trans_ne ((k.at_center c).nonzero c m)
  have u := (away_pair c n).unit c (t.property.2 ⟨_,h⟩) (cEval_unit c z h t r)
  rw [one_mul] at u
  exact generates_from_section c a h s b u

theorem generates_contact {p q : Aff c} (n : p.val.1 ≠ q.val.1) (o : p.val.2 ≠ 0) :
    Generates c (restrictionMap c (-(pairSum c p q)))
      (-pairLine c (some p) (some q)) (placeOf c (some p)) := by
  have m : p ≠ q := fun h => n (by rw [h])
  let a := -(pairSum c p q)
  obtain ⟨V,h,s,b,d⟩ := restriction_value c a (z := some p) (incidence_equation c n o)
  let t := toRegular c (restrictionMap c a) V s
  let r := q.val.1 - p.val.1
  let u := i c (X - C p.val.1) * i c (C r)
  have g : t.val ⟨_,h⟩ = inc c u := by
    apply determines_near c h t u q m
    intro v j e
    refine (d (some v) j).trans ((incidence_value c p q v e).trans ?_)
    simp [u,r,atPoint,i]
  have w : Chart.UnitAt (stalkRing c (placeOf c (some p))) (ground c r) :=
    cEval_unit c (some p) h (regularConstant c V r)
      ((cEval_const c _ h r).trans_ne (sub_ne_zero.mpr n.symm))
  apply generates_from_section c a h s b
  change GivesBasis c _ _ (t.val ⟨_,h⟩)
  rw [g,show inc c u = (verticalUnit c p).val * ground c r from map_mul (inc c) _ _]
  exact (parameter_pair c o m).unit c (everywhere c r _) w

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.generates_contact
