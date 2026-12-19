import FiberExt

/-! Recovery of sheaf sections on arbitrary opens from regular point values. -/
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

omit [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left] in
theorem read_local {a : FieldPoint S → K} (h : atPoint p ∈ U)
    (r : (line m).RegularAt a p) :
    ∃ V ≤ U, atPoint p ∈ V ∧ ∃ s : Sections.Sec M V,
      ∀ q, atPoint q ∈ V → read m s q = a q := by
  obtain ⟨W,j,b,e⟩ := r
  let C := center m p
  let V := (U ⊓ C.patch) ⊓ W
  let i : V ≤ W := inf_le_right
  let l : V ≤ C.patch := inf_le_left.trans inf_le_right
  refine ⟨V,inf_le_left.trans inf_le_left,⟨⟨h,C.mem⟩,j⟩,remap i b • res M l C.vec,
    fun q t => ?_⟩
  rw [read_smul m _ _ t,read_res m _ t l]
  have k : openValue S.hom (toPoint S q) t (remap i b) = a q / read m C.vec q := by
    refine (openValue_restrict S.hom (toPoint S q) t i b).trans ((e q _).trans ?_)
    exact congrArg (a q / ·) (vector_eq m p q (l t))
  rw [k,div_mul_cancel₀ _ (basis_ne m C.basis (l t))]

theorem read_exists (a : FieldPoint S → K)
    (h : ∀ q, atPoint q ∈ U → (line m).RegularAt a q) :
    ∃ s : Sections.Sec M U, ∀ q, atPoint q ∈ U → read m s q = a q := by
  let I := {q : FieldPoint S // atPoint q ∈ U}
  choose V i j s e using fun q : I => read_local m q.property (h _ q.property)
  have cover : U ≤ iSup V := by
    apply cover_classical
    intro q b
    exact (le_iSup V ⟨q,b⟩ : V _ ≤ _) (j ⟨q,b⟩)
  have ok : TopCat.Presheaf.IsCompatible (ust M).obj V s := by
    intro x y
    change res M (show V x ⊓ V y ≤ V x from inf_le_left) (s x) =
      res M (show V x ⊓ V y ≤ V y from inf_le_right) (s y)
    apply read_ext m
    intro q b
    rw [read_res m _ b inf_le_left,read_res m _ b inf_le_right,e x q b.1,e y q b.2]
  obtain ⟨t,r,_⟩ := (ust M).existsUnique_gluing' V U (fun q => homOfLE (i q)) cover s ok
  refine ⟨t,fun q b => ?_⟩
  let w : I := ⟨q,b⟩
  have d : res M (i w) t = s w := r w
  exact (read_res m t (j w) (i w)).symm.trans
    ((congrArg (fun z => read m z q) d).trans (e w q (j w)))

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.read_exists
