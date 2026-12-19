import AffineSections

/-! Produce a map from the family to a fixed line from the first factor.
The map is nonzero at a prescribed point of the total space. -/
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

def strip (S : OverK K) {T : OverK K} (V : T.left.Opens) : Set (FieldPoint (S ⊗ T)) :=
  {q | atPoint (q ≫ snd S T) ∈ V}

omit [IsAlgClosed K] [IsProper S.hom] [IsProper T.hom]
  [AlgebraicGeometry.IsReduced (S ⊗ T).left] in
theorem strip_open (S : OverK K) {T : OverK K} (V : T.left.Opens) :
    IsOpen (strip S (T := T) V) :=
  (pointSet_open V).preimage (continuous (snd S T))

theorem one_generator (aff : AffineSections S) (h : IsAffineOpen V)
    (z : FieldPoint (S ⊗ T)) (i : z ∈ strip S V) :
    ∃ D : PLine S, ∃ g : FieldPoint (S ⊗ T) → K, g z ≠ 0 ∧
      ∀ q ∈ strip S V, (pull (fst S T) D / L).RegularAt g q := by
  obtain ⟨U,u,M,v,r,n,f⟩ := aff (z ≫ fst S T)
  have a : atPoint z ∈ rectangle (S := S) (T := T) U V :=
    mem_rectangle.mpr ⟨f _ n,i⟩
  obtain ⟨w,b,e⟩ := affine_generate L⁻¹ (rectangle_affine u h) a
  have := point_noetherian (S ⊗ T)
  have t (q : FieldPoint (S ⊗ T)) (_ : q ∈ strip S V) := (r (q ≫ fst S T)).comp (fst S T)
  obtain ⟨k,y⟩ := clear_open (strip_open S V) (NoetherianSpace.isCompact _) t
    (fun q j m => e q (mem_rectangle.mpr ⟨f _ m,j⟩))
  refine ⟨M^k,fun q => v (q ≫ fst S T)^k * w q,mul_ne_zero (pow_ne_zero k n) b,?_⟩
  simp only [map_pow,div_eq_mul_inv]
  exact y

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.one_generator
