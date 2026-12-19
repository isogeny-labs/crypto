import UpperDimension

/-! The translated affine atlas is an irreducible surface with closed points. -/
noncomputable section
open TopologicalSpace Order ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology

omit [IsAlgClosed K] in
theorem finite_image_sub : Set.range (addr c) ⊆ thetaSet c := by
  rintro _ ⟨p,rfl⟩
  exact ⟨some p,rfl⟩

theorem chain_of_three {α : Type} [Preorder α] {x y z : α} (a : x < y) (b : y < z) :
    2 ≤ krullDim α := by
  let A : LTSeries α := .singleton _ x
  let B : LTSeries α := A.snoc y a
  let C : LTSeries α := B.snoc z b
  exact LTSeries.length_le_krullDim C

theorem lower_dimension : 2 ≤ topologicalKrullDim (Pic c) := by
  have := closed_points c
  have := jac_irreducible c
  obtain ⟨p,hp⟩ := affine_at c 0
  obtain ⟨q,hq⟩ := affine_at c 1
  have he : IsIrreducible (Set.range (addr c)) := ⟨⟨_,p,rfl⟩,affine_image c⟩
  let a : IrreducibleCloseds (Pic c) := ⟨{addr c p},isIrreducible_singleton,isClosed_singleton⟩
  let b : IrreducibleCloseds (Pic c) := ⟨_,he.closure,isClosed_closure⟩
  let d : IrreducibleCloseds (Pic c) := ⟨_,IrreducibleSpace.isIrreducible_univ _,isClosed_univ⟩
  have ab : a < b := by
    apply lt_of_le_not_ge
    · exact Set.singleton_subset_iff.mpr (subset_closure (Set.mem_range_self p))
    intro h
    have eq : addr c q = addr c p := h (subset_closure (Set.mem_range_self q))
    rw [addr_inj c eq,hp] at hq
    exact zero_ne_one hq
  have bd : b < d := by
    apply lt_of_le_not_ge (Set.subset_univ _)
    intro h
    obtain ⟨z,hz⟩ := outside_some c
    exact hz (closure_minimal (finite_image_sub c) (theta_closed c) (h (Set.mem_univ z)))
  exact chain_of_three ab bd

theorem surface_dimension : topologicalKrullDim (Pic c) = 2 :=
  le_antisymm (upper_dimension c) (lower_dimension c)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.surface_dimension
