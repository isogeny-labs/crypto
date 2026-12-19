import FiberGlue

/-! Regular pointwise linear maps lift uniquely to maps of sheaves. -/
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
variable [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left]

theorem map_exists {a : FieldPoint S → K} (h : a ∈ (line n / line m).globals) :
    ∃ f : M ⟶ N, ∀ U (s : Sections.Sec M U) q, atPoint q ∈ U →
      read n (evalHom f U s) q = a q * read m s q := by
  choose F e using fun U (s : Sections.Sec M U) =>
    read_exists n (fun x => a x * read m s x) (U := U)
      fun q i => (h q).swap (read_regular m s i)
  have nat {V U : S.left.Opens} (j : V ≤ U) (s : Sections.Sec M U) :
      F V (res M j s) = res N j (F U s) := by
    apply read_ext n
    intro q t
    rw [e _ _ _ t,read_res m _ t j,read_res n _ t j,e _ _ _ (j t)]
  have ad {U : S.left.Opens} (s t : Sections.Sec M U) : F U (s+t) = F U s + F U t := by
    apply read_ext n
    intro q i
    rw [e _ _ _ i,read_add m _ _ i,read_add n _ _ i,e _ _ _ i,e _ _ _ i,mul_add]
  have sm {U : S.left.Opens} (r : Sections.Ring U) (s : Sections.Sec M U) : F U (r • s) = r • F U s := by
    apply read_ext n
    intro q i
    rw [e _ _ _ i,read_smul m _ _ i,read_smul n _ _ i,e _ _ _ i,mul_left_comm]
  refine ⟨⟨{
    app V := ModuleCat.ofHom {
      toFun := F V.unop
      map_add' := ad
      map_smul' := sm }
    naturality i := ?_ }⟩,e⟩
  apply ModuleCat.hom_ext
  apply LinearMap.ext
  exact nat i.unop.le

theorem iso_of_class (h : cls m = cls n) : Nonempty (M ≅ N) := by
  obtain ⟨a,r,o⟩ := PLine.class_equal.mp h.symm
  obtain ⟨f,v⟩ := map_exists m n r
  have b : (fun q => 1 / a q) ∈ (line m / line n).globals := by
    intro q
    simpa only [one_div,inv_div] using
      (PLine.regular_one.mpr (scalar_const (1 : K))).div (r q) (o q)
  obtain ⟨g,w⟩ := map_exists n m b
  refine ⟨⟨f,g,?_,?_⟩⟩
  · apply Sections.map_ext
    intro U s
    apply read_ext m
    intro q i
    change read m (evalHom g U (evalHom f U s)) q = read m s q
    rw [w _ _ _ i,v _ _ _ i,← mul_assoc,one_div,inv_mul_cancel₀ (o q),one_mul]
  · apply Sections.map_ext
    intro U s
    apply read_ext n
    intro q i
    change read n (evalHom f U (evalHom g U s)) q = read n s q
    rw [v _ _ _ i,w _ _ _ i,← mul_assoc,one_div,mul_inv_cancel₀ (o q),one_mul]

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.iso_of_class
