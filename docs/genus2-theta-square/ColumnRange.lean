import ColumnEmbedding

/-! The image is exactly the family of linear equations given by all
two-row minors, even at zeros of some of the generators. -/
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
variable {L : PLine (S ⊗ T)} {V : T.left.Opens}
namespace Columns
variable (C : Columns L V) {t : FieldPoint T} (h : atPoint t ∈ V)

theorem solve (a : C.Ambient) (e : C.Fits t a) (h : atPoint t ∈ V) :
    ∃ v : FieldPoint S → K, ∀ x i, (a i).val x = C.coeff i (lift x t) * v x := by
  choose j n using C.some_col h
  refine ⟨fun x => (a (j x)).val x / C.coeff (j x) (lift x t),fun x i => ?_⟩
  rw [← mul_div_assoc]
  exact (eq_div_iff (n x)).mpr ((mul_comm _ _).trans (e x (j x) i))

theorem range_iff (a : C.Ambient) :
    a ∈ LinearMap.range (C.includeSection h) ↔ C.Fits t a := by
  constructor
  · rintro ⟨s,rfl⟩
    exact C.fits h s
  intro r
  obtain ⟨v,e⟩ := C.solve _ r h
  exact ⟨⟨v,C.lift_values a v e h⟩,funext fun i =>
    Subtype.ext (funext fun x => (e x i).symm)⟩

theorem range_rank :
    Module.finrank K (LinearMap.range (C.includeSection h)) =
      Module.finrank K (fiberLine L t).globals :=
  (LinearEquiv.ofInjective _ (C.section_injective h)).finrank_eq.symm

end Columns
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Columns.range_iff
