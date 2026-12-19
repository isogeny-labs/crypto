import BranchAction

/-! Affine representatives for all homogeneous ratios on the four opens. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable (B : BranchPair c) (i j : Fin 4)

def multiplier4 : K := (four_action c B i (shift4 i j)).choose

theorem multiplier4_ne : multiplier4 c B i j ≠ 0 :=
  (four_action c B i (shift4 i j)).choose_spec.1

def ratio4 : datumRing c :=
  algebraMap K (datumRing c) (multiplier4 c B i j)⁻¹ * fourCoord c B (shift4 i j)

theorem recover_coord :
    algebraMap K (datumRing c) (multiplier4 c B i (shift4 i j)) *
      ratio4 c B i (shift4 i j) = fourCoord c B j := by
  rw [ratio4,← mul_assoc,← map_mul,mul_inv_cancel₀ (multiplier4_ne c B _ _),map_one,
    one_mul,shift4_twice]

theorem ratio_embed :
    embedAt c (center4 c B i) (ratio4 c B i j) = fourMer c B j / fourMer c B i := by
  have e := (four_action c B i (shift4 i j)).choose_spec.2
  change _ = constantJ c (multiplier4 c B i j) * fourMer c B (shift4 i (shift4 i j)) at e
  rw [shift4_twice,show fourMer c B (shift4 i j) = embedAt c 0 (fourCoord c B (shift4 i j)) from rfl,
    embed_slide] at e
  apply (eq_div_iff (fourMer_ne c B i)).mpr
  rw [ratio4,map_mul,AlgHom.commutes]
  change constantJ c _ * _ * _ = _
  rw [mul_assoc,mul_comm _ (fourMer c B i),e,← mul_assoc,← map_mul,
    inv_mul_cancel₀ (multiplier4_ne c B _ _),map_one,one_mul]

theorem ratio_open (d : Datum c) :
    (ratio4 c B i j).val d ≠ 0 ↔ Outside c (chart c (center4 c B i) d + center4 c B j) := by
  change (multiplier4 c B i j)⁻¹ * (fourCoord c B (shift4 i j)).val d ≠ 0 ↔ _
  rw [mul_ne_zero_iff,and_iff_right (inv_ne_zero (multiplier4_ne c B i j)),
    coord_open,← center4_shift,chart,sub_eq_add_neg,
    neg_eq_of_add_eq_zero_left (center4_double c B i),add_assoc]

theorem ratio_self : ratio4 c B i i = 1 := by
  apply embed_injective c (center4 c B i)
  rw [ratio_embed,div_self (fourMer_ne c B _),map_one]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.ratio_embed
#print axioms ThetaSquare.Quintic.ratio_open
