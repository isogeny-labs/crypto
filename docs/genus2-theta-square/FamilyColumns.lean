import FamilyGenerator

/-! Finitely many generators over an affine neighborhood in the base. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open PLine
variable [IsAlgClosed K] [IsProper S.hom] [IsProper T.hom]
  [AlgebraicGeometry.IsReduced (S ⊗ T).left]
attribute [local instance] proper_prod
variable (L : PLine (S ⊗ T)) {V : T.left.Opens}

structure Columns (L : PLine (S ⊗ T)) (V : T.left.Opens) where
  I : Type
  finite : Fintype I
  target : I → PLine S
  coeff : I → FieldPoint (S ⊗ T) → K
  reg : ∀ i q, q ∈ strip S V → (pull (fst S T) (target i) / L).RegularAt (coeff i) q
  cover : ∀ q ∈ strip S V, ∃ i, coeff i q ≠ 0

theorem columns (aff : AffineSections S) (h : IsAffineOpen V) : Nonempty (Columns L V) := by
  classical
  have := point_noetherian (S ⊗ T)
  let E := strip S (T := T) V
  choose D f n e using fun q : E => one_generator L aff h q.val q.property
  let B (q : E) := {y | y ∈ E ∧ f q y ≠ 0}
  have o (q : E) : IsOpen (B q) := isOpen_iff_mem_nhds.mpr fun y i =>
    ((strip_open S V).eventually_mem i.1).and ((e q y i.1).ne i.2)
  have u : E ⊆ ⋃ q, B q := fun y i => Set.mem_iUnion.mpr ⟨⟨y,i⟩,i,n _⟩
  obtain ⟨F,b⟩ := (NoetherianSpace.isCompact E).elim_finite_subcover B o u
  refine ⟨⟨↥F,inferInstance,fun i => D i,fun i => f i,fun i => e i,?_⟩⟩
  intro y j
  obtain ⟨q,i,r⟩ := Set.mem_iUnion₂.mp (b j)
  exact ⟨⟨q,i⟩,r.2⟩

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.columns
