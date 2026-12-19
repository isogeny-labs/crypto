import BranchZeros

/-! The four coordinates and the permutations induced by the branch translations. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

def atBranch (p : Aff c) : datumRing c := ⟨_,root_mem c p.val.1⟩
def atCross (p q : Aff c) : datumRing c := ⟨_,cross_mem c p q⟩
variable (B : BranchPair c)

def fourCoord : Fin 4 → datumRing c :=
  ![1,atBranch c B.p,atBranch c B.q,atCross c B.p B.q]

def fourMer (i : Fin 4) := embedAt c 0 (fourCoord c B i)

def shift4 : Fin 4 → Fin 4 → Fin 4 :=
  ![![0,1,2,3],![1,0,3,2],![2,3,0,1],![3,2,1,0]]

theorem shift4_twice : ∀ i j, shift4 i (shift4 i j) = j := by decide

omit [IsAlgClosed K] in
theorem center4_shift (i j : Fin 4) :
    center4 c B i + center4 c B j = center4 c B (shift4 i j) := by
  have a := branch_double c B.yp
  have b := branch_double c B.yq
  let x := addr c B.p
  let y := addr c B.q
  have xx : x + (x + y) = y := (add_assoc _ _ _).symm.trans ((congrArg (· + y) a).trans (zero_add y))
  have yy : y + (x + y) = x := (add_left_comm _ _ _).trans ((congrArg (x + ·) b).trans (add_zero x))
  fin_cases i <;> fin_cases j
  · exact zero_add _
  · exact zero_add _
  · exact zero_add _
  · exact zero_add _
  · exact add_zero _
  · exact a
  · rfl
  · exact xx
  · exact add_zero _
  · exact add_comm y x
  · exact b
  · exact yy
  · exact add_zero _
  · exact (add_comm (x + y) x).trans xx
  · exact (add_comm (x + y) y).trans yy
  · exact center4_double c B 3

theorem coord_open (i : Fin 4) (d : Datum c) :
    (fourCoord c B i).val d ≠ 0 ↔ Outside c (datumClass c d + center4 c B i) := by
  fin_cases i
  · change (1 : K) ≠ 0 ↔ Outside c (datumClass c d + 0)
    rw [add_zero]
    exact iff_of_true one_ne_zero (outside_datum c d)
  · exact branch_open c B.yp
  · exact branch_open c B.yq
  · exact cross_open c B.yp B.yq B.ne

theorem fourMer_ne (i : Fin 4) : fourMer c B i ≠ 0 := by
  obtain ⟨z,h,j⟩ := ((gen_base c).and (gen_out c (center4 c B i))).exists
  have n := (coord_open c B i (readChart c z)).mpr (by rwa [read_value c h])
  exact ((unit_embed c 0 _ _).mpr n).1

theorem fourMer_zero : fourMer c B 0 = 1 := map_one (embedAt c 0)

theorem fourMer_cross :
    rootMer c B.p * slide c (addr c B.p) (rootMer c B.q) = fourMer c B 3 :=
  cross_mer c B.yp B.ne

theorem fourMer_flip :
    rootMer c B.q * slide c (addr c B.q) (rootMer c B.p) = -fourMer c B 3 := by
  have e : atCross c B.q B.p = -atCross c B.p B.q :=
    Subtype.ext (funext (cross_flip c B.p B.q))
  rw [cross_mer c B.yq B.ne.symm]
  change embedAt c 0 (atCross c B.q B.p) = -embedAt c 0 (atCross c B.p B.q)
  rw [e,map_neg]

theorem embed_slide (b : Pic c) (a : datumRing c) :
    slide c b (embedAt c 0 a) = embedAt c b a := by
  apply Subtype.ext
  change jGerm c (fun z => inCoords c 0 a.val (z+b)) = jGerm c (inCoords c b a.val)
  simp only [inCoords,add_zero]
  rfl

end ThetaSquare.Quintic
