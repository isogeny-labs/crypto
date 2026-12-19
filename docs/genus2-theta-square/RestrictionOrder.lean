import LineFunctional
import PairSections
import RestrictionLaw

/-! The generator of the restricted ideal for every nonzero translate,
including pairs containing W, ramification points and double points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Scheme.Modules ThetaSquare.Sections Opposite ThetaSquare.Functions

theorem negative_pair_iso {a : Pic c} {p q : Points c}
    (e : abel c p + abel c q = -a) :
    Nonempty (lineModule c (-pairLine c p q) ≅ restrictedIdeal c a) := by
  apply (lineClass_eq _ _ (lineRank c _) (Sections.rank_pullback (abelMap c)
    (cartierRank c (thetaData c a)⁻¹))).mp
  apply (lineClasses c).injective
  refine Eq.trans (lineClasses_bundle c _) (Eq.trans ?_ (restrict_cartier c (abelMap c) _))
  change _ = abelPull c (divisorClass c (thetaData c a)⁻¹)
  rw [negative_class,map_neg,map_neg,pair_class,e]
  exact congrArg Neg.neg (restrict_theta c a).symm

theorem nonzero_restriction {a : Pic c} (n : a ≠ 0) :
    ∃ U : (scheme c).Opens, ∃ t : Sections.Sec (restrictedIdeal c a) U, ∃ u : U,
      (toRegular c (restrictionMap c a) U t).val u ≠ 0 := by
  have := infinite_affine c
  obtain ⟨p,h⟩ := (bad_finite c n).exists_notMem
  have r : abel c (some p) ∉ thetaAt c a := by
    have w : Outside c (a + addr c p) := not_not.mp h
    rw [add_comm] at w
    exact w
  obtain ⟨f,k⟩ := equation_exists c a (abel c (some p))
  obtain ⟨V,i,s,_,d⟩ := restriction_value c a k
  exact ⟨V,s,⟨_,i⟩,(cEval_unit c _ i _ ((d _ i).trans_ne
    ((k.at_center c).nonzero c r))).1⟩

theorem restriction_order {a : Pic c} (n : a ≠ 0) {p q : Points c}
    (e : abel c p + abel c q = -a)
    (d : lineModule c (-pairLine c p q) ≅ restrictedIdeal c a) :
    ∃ r : K, r ≠ 0 ∧ ∀ U : (scheme c).Opens,
      ∀ s : Sections.Sec (lineModule c (-pairLine c p q)) U, ∀ u : U,
      (toRegular c (restrictionMap c a) U (evalHom d.hom U s)).val u =
        ground c r * readLine c (-pairLine c p q) U s u := by
  obtain ⟨b,g,h⟩ := functional_section c _ (d.hom ≫ restrictionMap c a)
  rw [neg_neg] at g
  obtain ⟨r,rfl⟩ := pair_sections c p q (e.trans_ne (neg_ne_zero.mpr n)) b g
  refine ⟨r,?_,h⟩
  rintro rfl
  obtain ⟨U,t,u,v⟩ := nonzero_restriction c n
  have w := h U (evalHom d.inv U t) u
  change (toRegular c (restrictionMap c a) U
    (evalHom d.hom U (evalHom d.inv U t))).val u = _ at w
  have k : evalHom d.hom U (evalHom d.inv U t) = t := eval_inv d.symm U t
  rw [k,map_zero,zero_mul] at w
  exact v w

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.restriction_order
