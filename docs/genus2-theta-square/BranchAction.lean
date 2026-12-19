import BranchTable

/-! Projective action in the common function field, without canceling at a zero. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

variable (B : BranchPair c)

def FourAction (i j : Fin 4) : Prop :=
  ∃ k : K, k ≠ 0 ∧ fourMer c B i * slide c (center4 c B i) (fourMer c B j) =
    constantJ c k * fourMer c B (shift4 i j)

theorem fourActionP (j : Fin 4) : FourAction c B 1 j := by
  fin_cases j
  · refine ⟨1,one_ne_zero,?_⟩
    change rootMer c B.p * slide c (addr c B.p) (fourMer c B 0) =
      constantJ c 1 * rootMer c B.p
    rw [fourMer_zero,map_one,map_one,one_mul,mul_one]
  · refine ⟨_,tangentValue_ne c B.yp,?_⟩
    change rootMer c B.p * slide c (addr c B.p) (rootMer c B.p) =
      constantJ c _ * fourMer c B 0
    rw [fourMer_zero,mul_one,reciprocal_mer c B.yp]
  · refine ⟨1,one_ne_zero,?_⟩
    rw [map_one,one_mul]
    exact fourMer_cross c B
  · refine ⟨_,tangentValue_ne c B.yp,?_⟩
    change rootMer c B.p * slide c (addr c B.p) (fourMer c B 3) =
      constantJ c _ * rootMer c B.q
    rw [← fourMer_cross,map_mul,slide_add,branch_double c B.yp,slide_zero,← mul_assoc,
      reciprocal_mer c B.yp]

theorem fourActionQ (j : Fin 4) : FourAction c B 2 j := by
  fin_cases j
  · refine ⟨1,one_ne_zero,?_⟩
    change rootMer c B.q * slide c (addr c B.q) (fourMer c B 0) =
      constantJ c 1 * rootMer c B.q
    rw [fourMer_zero,map_one,map_one,one_mul,mul_one]
  · refine ⟨-1,neg_ne_zero.mpr one_ne_zero,?_⟩
    rw [map_neg,map_one,neg_mul,one_mul]
    exact fourMer_flip c B
  · refine ⟨_,tangentValue_ne c B.yq,?_⟩
    change rootMer c B.q * slide c (addr c B.q) (rootMer c B.q) =
      constantJ c _ * fourMer c B 0
    rw [fourMer_zero,mul_one,reciprocal_mer c B.yq]
  · refine ⟨_,neg_ne_zero.mpr (tangentValue_ne c B.yq),?_⟩
    change rootMer c B.q * slide c (addr c B.q) (fourMer c B 3) =
      constantJ c _ * rootMer c B.p
    rw [← neg_eq_iff_eq_neg.mpr (fourMer_flip c B),map_neg,map_mul,slide_add,
      branch_double c B.yq,slide_zero,mul_neg,← mul_assoc,reciprocal_mer c B.yq,
      map_neg,neg_mul]

theorem four_action (i j : Fin 4) : FourAction c B i j := by
  fin_cases i
  · refine ⟨1,one_ne_zero,?_⟩
    change fourMer c B 0 * slide c 0 (fourMer c B j) =
      constantJ c 1 * fourMer c B (shift4 0 j)
    rw [fourMer_zero,slide_zero,map_one,show shift4 0 j = j from (by decide : ∀ k, shift4 0 k = k) j]
  · exact fourActionP c B j
  · exact fourActionQ c B j
  · obtain ⟨x,hx,e⟩ := fourActionQ c B j
    obtain ⟨y,hy,t⟩ := fourActionP c B (shift4 2 j)
    refine ⟨x * y,mul_ne_zero hx hy,?_⟩
    change fourMer c B 3 * slide c (addr c B.p + addr c B.q) (fourMer c B j) =
      constantJ c _ * fourMer c B (shift4 3 j)
    change rootMer c B.q * slide c (addr c B.q) (fourMer c B j) = _ at e
    change rootMer c B.p * slide c (addr c B.p) _ = _ at t
    rw [← fourMer_cross,← slide_add,mul_assoc,← map_mul,e,map_mul,slide_const,
      mul_left_comm,t,map_mul,mul_assoc,show shift4 1 (shift4 2 j) = shift4 3 j from
        (by decide : ∀ k, shift4 1 (shift4 2 k) = shift4 3 k) j]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.four_action
