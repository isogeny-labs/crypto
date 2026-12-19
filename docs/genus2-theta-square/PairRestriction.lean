import RestrictGenerator

/-! Scheme restriction of the negative theta line at two ordinary contacts. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Scheme.Modules

omit [IsAlgClosed K] in
theorem pairLine_comm (p q : Points c) : pairLine c p q = pairLine c q p := by
  simp only [pairLine,weight,u,mul_comm]

theorem ordinary_ideal {p q : Aff c} (n : p.val.1 ≠ q.val.1)
    (o : p.val.2 ≠ 0) (v : q.val.2 ≠ 0) :
    Nonempty (restrictedIdeal c (-(pairSum c p q)) ≅
      lineModule c (-pairLine c (some p) (some q))) := by
  apply image_iso c (restrictionMap c (-(pairSum c p q)))
  intro z
  by_cases h : z = some p ∨ z = some q
  · rcases h with rfl|rfl
    · exact generates_contact c n o
    · have e : pairSum c p q = pairSum c q p := add_comm _ _
      rw [e,pairLine_comm]
      exact generates_contact c n.symm v
  have m : pairSum c p q ≠ 0 :=
    ((out_pair c p q).mpr (fun e => n
      (show (conjugate c p).val.1 = q.val.1 by rw [e]))).ne_zero c
  apply generates_away c _ _ h
  rintro ⟨s,t⟩
  exact h (((incidence c _ (neg_ne_zero.mpr m) (some p) (some q)
    (neg_neg _).symm).1 z).mpr ⟨s,t.symm⟩)

theorem negative_class (D : Cartier c) : divisorClass c D⁻¹ = -divisorClass c D := by
  simpa only [one_div,class_one,zero_sub] using class_div c 1 D

theorem ordinary_restriction {p q : Aff c} (n : p.val.1 ≠ q.val.1)
    (o : p.val.2 ≠ 0) (v : q.val.2 ≠ 0) :
    abelPull c (thetaClass c (-(pairSum c p q))) = (pairSum c p q,2) := by
  let a := -(pairSum c p q)
  have d : lineClass _ (Sections.rank_pullback (abelMap c)
      (cartierRank c (thetaData c a)⁻¹)) = bundle c (-pairLine c (some p) (some q)) :=
    (lineClass_eq _ _ _ _).mpr (ordinary_ideal c n o v)
  have k : abelPull c (divisorClass c (thetaData c a)⁻¹) =
      classify c (-pairLine c (some p) (some q)) :=
    (restrict_cartier c (abelMap c) _).trans
      ((congrArg (lineClasses c) d).trans (lineClasses_bundle c _))
  rw [negative_class,map_neg,map_neg,neg_inj,pair_class] at k
  exact k

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.ordinary_ideal
#print axioms ThetaSquare.Quintic.ordinary_restriction
