import PrimeDivisor
import BranchWindows

/-! On this irreducible surface the codimension-one components of a proper
closed set are exactly the non-singleton irreducible closed subsets. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Order

theorem jac_noetherian : NoetherianSpace (Pic c) := by
  have : CompactSpace (jacScheme c) := compact_surface c
  have := surface_finiteType c
  have := LocallyOfFiniteType.isLocallyNoetherian (jacBase c)
  have : AlgebraicGeometry.IsNoetherian (jacScheme c) := by constructor
  have : NoetherianSpace (Surface c) := AlgebraicGeometry.IsNoetherian.noetherianSpace
    (X := jacScheme c)
  have m : IsInducing (ZPoint.point : Pic c → ZPoint (Pic c)) := by
    constructor
    apply TopologicalSpace.ext
    funext s
    apply propext
    rw [isOpen_induced_iff]
    exact ⟨fun h => ⟨_,ZPoint.open_touch h,ZPoint.touch_preimage h⟩,by
      rintro ⟨u,t,rfl⟩; exact t.preimage ZPoint.point_continuous⟩
  exact m.noetherianSpace

theorem PrimeCurve.maximal {S T : Set (Pic c)} (h : PrimeCurve c S)
    (i : IsClosed T) (r : IsIrreducible T) (n : T ≠ Set.univ) (w : S ⊆ T) : S = T := by
  have := closed_points c
  have := jac_irreducible c
  obtain ⟨p,hp,q,hq,j⟩ := h.positive
  by_contra k
  let a : IrreducibleCloseds (Pic c) :=
    ⟨{p},isIrreducible_singleton,isClosed_singleton⟩
  let b : IrreducibleCloseds (Pic c) := ⟨S,h.irreducible,h.closed⟩
  let d : IrreducibleCloseds (Pic c) := ⟨T,r,i⟩
  let u : IrreducibleCloseds (Pic c) :=
    ⟨_,IrreducibleSpace.isIrreducible_univ _,isClosed_univ⟩
  have ab : a < b := lt_of_le_not_ge (Set.singleton_subset_iff.mpr hp)
    (fun e => j (show q = p from e hq).symm)
  have bd : b < d := lt_of_le_not_ge w fun e => k (Set.Subset.antisymm w e)
  have du : d < u := lt_of_le_not_ge (Set.subset_univ _)
    fun e => n (Set.Subset.antisymm (Set.subset_univ _) e)
  let A : LTSeries (IrreducibleCloseds (Pic c)) := .singleton _ a
  let L := ((A.snoc b ab).snoc d bd).snoc u du
  have m : 3 ≤ topologicalKrullDim (Pic c) := LTSeries.length_le_krullDim L
  rw [surface_dimension] at m
  norm_num at m

def curveComponents (S : Set (Pic c)) : Set (Set (Pic c)) :=
  {U | PrimeCurve c U ∧ U ⊆ closure S ∧ closure S ≠ Set.univ}

theorem components_finite (S : Set (Pic c)) : (curveComponents c S).Finite := by
  have := jac_noetherian c
  obtain ⟨F,hF,hC,hI,w⟩ := NoetherianSpace.exists_finite_set_isClosed_irreducible
    (isClosed_closure (s := S))
  refine hF.subset ?_
  lift F to Finset (Set (Pic c)) using hF
  rintro U ⟨h,i,n⟩
  obtain ⟨V,v,t⟩ := isIrreducible_iff_sUnion_isClosed.mp h.irreducible F hC (w ▸ i)
  have u : V ⊆ closure S := by rw [w]; exact Set.subset_sUnion_of_mem v
  have m : V ≠ Set.univ := fun e => n (Set.Subset.antisymm (Set.subset_univ _) (e ▸ u))
  rw [h.maximal c (hC _ v) (hI _ v) m t]
  exact v

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.jac_noetherian
#print axioms ThetaSquare.Quintic.components_finite
