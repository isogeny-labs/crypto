import FiberPull
import PullTensor

/-! Evaluation of the universal pairing and its class. -/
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
variable (D : TensorObject M N)

def common (q : FieldPoint S) := (center m q).patch ⊓ (center n q).patch

def tensorVec (q : FieldPoint S) : Sections.Sec D.obj (common m n q) :=
  D.pair.app _ (res M inf_le_left (center m q).vec) (res N inf_le_right (center n q).vec)

def tensorScale (q : FieldPoint S) :=
  read (tensor_rank m n D) (tensorVec m n D q) q

theorem tensor_ne (q : FieldPoint S) : tensorScale m n D q ≠ 0 :=
  basis_ne (tensor_rank m n D)
    (basis_tensor ((center m q).basis.restrict inf_le_left)
      ((center n q).basis.restrict inf_le_right) D) (show atPoint q ∈ common m n q from
        ⟨(center m q).mem,(center n q).mem⟩)

theorem res_pair (i : V ≤ U) (s : Sections.Sec M U) (t : Sections.Sec N U) :
    res D.obj i (D.pair.app U s t) = D.pair.app V (res M i s) (res N i t) :=
  D.pair.natural i s t

theorem read_tensor (s : Sections.Sec M U) (t : Sections.Sec N U) (i : atPoint p ∈ U) :
    read (tensor_rank m n D) (D.pair.app U s t) p =
      tensorScale m n D p * (read m s p * read n t p) := by
  obtain ⟨V,k,l,_,j,r,e,g⟩ := expand m s i i
  obtain ⟨W,b,a,h,o,v,y,x⟩ := expand n t i j
  let u : W ≤ common m n p := le_inf (h.trans l) a
  let d := tensor_rank m n D
  have z : res M b s = remap h r • res M (h.trans l) (center m p).vec := by
    rw [← res_res k h,e,res_smul,res_res]
  have w : res D.obj u (tensorVec m n D p) = D.pair.app W
      (res M (h.trans l) (center m p).vec) (res N a (center n p).vec) := by
    erw [tensorVec,res_pair,res_res,res_res]
  have c : openValue S.hom (toPoint S p) o (remap h r) = read m s p :=
    (openValue_restrict S.hom (toPoint S p) o h r).trans g
  erw [← read_res d _ o b,res_pair,z,y,D.pair.smulLeft,D.pair.smulRight,
    read_smul d _ _ o,read_smul d _ _ o,← w,read_res d _ o u,c,x,← mul_assoc,mul_comm]
  rfl

theorem class_tensor : cls (tensor_rank m n D) = cls m + cls n := by
  change (line _).cl = (line m * line n).cl
  apply by_factor (tensor_ne m n D)
  intro q
  obtain ⟨U,i,s,a,t,b⟩ := joint_basis m n (atPoint q)
  exact ⟨_,_,(read_regular m s i).mul (read_regular n t i),
    mul_ne_zero (basis_ne m a i) (basis_ne n b i),
    read_regular _ (D.pair.app U s t) i,(mem_near i).mono fun _ h => read_tensor m n D s t h⟩

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.class_tensor
