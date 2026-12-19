import FiberLinear

/-! Each rank-one sheaf gives a line in pointwise coordinates. -/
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

open scoped Classical in
def vector (q t : FieldPoint S) : Kˣ :=
  if h : read m (center m q).vec t ≠ 0 then Units.mk0 _ h else 1

theorem vector_eq (q t : FieldPoint S) (h : atPoint t ∈ (center m q).patch) :
    (vector m q t : K) = read m (center m q).vec t := by
  simp only [vector,dite_eq_left (basis_ne m (center m q).basis h),Units.val_mk0]

theorem read_ratio (s : Sections.Sec M U) (h : atPoint p ∈ U) :
    ScalarAt (fun q => read m s q / vector m p q) p := by
  let W := U ⊓ (center m p).patch
  let k : W ≤ U := inf_le_left
  let j : W ≤ (center m p).patch := inf_le_right
  have i : atPoint p ∈ W := ⟨h,(center m p).mem⟩
  obtain ⟨r,d⟩ := ((center m p).basis W j).surjective (res M k s)
  refine ⟨W,i,r,fun q l => ?_⟩
  have v : read m (r • res M j (center m p).vec) q = read m (res M k s) q :=
    congrArg (fun t => read m t q) d
  rw [read_smul m _ _ l,read_res m _ l k,read_res m _ l j] at v
  change _ = read m s q / (vector m p q : K)
  erw [vector_eq m p _ (j l),← v,mul_div_cancel_right₀ _ (basis_ne m (center m p).basis (j l))]

def line : PLine S :=
  ⟨vector m,fun p => by
    filter_upwards [mem_near (center m p).mem] with q h
    apply (read_ratio m (center m p).vec h).congr
    filter_upwards [mem_near h] with z i
    rw [vector_eq m _ _ i]⟩

theorem read_regular (s : Sections.Sec M U) (h : atPoint p ∈ U) :
    (line m).RegularAt (read m s) p := read_ratio m s h

def cls := (line m).cl

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.read_regular
