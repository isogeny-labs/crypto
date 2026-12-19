import FiberValue

/-! Evaluation in a frame is linear over the residue map. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open ThetaSquare.Sections Opposite
namespace Fiber
variable {M N : S.left.Modules} {U V W : S.left.Opens}
variable (m : RankOne M) (n : RankOne N)

theorem read_add (s t : Sections.Sec M U) (h : atPoint p ∈ U) :
    read m (s+t) p = read m s p + read m t p := by
  let W := U ⊓ (center m p).patch
  have i : atPoint p ∈ W := ⟨h,(center m p).mem⟩
  rw [read_on m _ i inf_le_left inf_le_right,read_on m s i inf_le_left inf_le_right,
    read_on m t i inf_le_left inf_le_right,res_add]
  simp only [coeff,map_add]
  exact map_add _ _ _

theorem read_smul (r : Sections.Ring U) (s : Sections.Sec M U) (h : atPoint p ∈ U) :
    read m (r • s) p = openValue S.hom (toPoint S p) h r * read m s p := by
  let W := U ⊓ (center m p).patch
  let k : W ≤ U := inf_le_left
  let j : W ≤ (center m p).patch := inf_le_right
  have i : atPoint p ∈ W := ⟨h,(center m p).mem⟩
  rw [read_on m _ i k j,read_on m s i k j,res_smul]
  have d : coeff m p j (remap k r • res M k s) = remap k r * coeff m p j (res M k s) :=
    map_smul _ _ _
  erw [d,map_mul]
  exact congrArg (· * _) (openValue_restrict _ _ i k r)

theorem center_read (q : FieldPoint S) : read m (center m q).vec q = 1 := by
  let C := center m q
  rw [read_on m _ C.mem le_rfl le_rfl]
  have e : C.basis.iso.app C.patch le_rfl (1 : Sections.Ring C.patch) =
      res M le_rfl C.vec := one_smul _ _
  have b : coeff m q le_rfl (res M le_rfl C.vec) = 1 := by
    rw [← e]
    exact (C.basis.iso.app C.patch le_rfl).symm_apply_apply _
  erw [b,map_one]

theorem basis_ne {s : Sections.Sec M U} (b : Basis M U s) (h : atPoint p ∈ U) :
    read m s p ≠ 0 := by
  let W := U ⊓ (center m p).patch
  let k : W ≤ U := inf_le_left
  let j : W ≤ (center m p).patch := inf_le_right
  have i : atPoint p ∈ W := ⟨h,(center m p).mem⟩
  obtain ⟨r,d⟩ := (b W k).surjective (res M j (center m p).vec)
  have v := congrArg (fun t => read m t p) d
  change read m (r • res M k s) p = _ at v
  rw [read_smul m _ _ i,read_res m _ i k,read_res m _ i j,center_read] at v
  exact fun n => one_ne_zero (v.symm.trans (by rw [n,mul_zero]))

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.basis_ne
