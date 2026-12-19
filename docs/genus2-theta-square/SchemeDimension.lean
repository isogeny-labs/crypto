import SurfaceScheme
import Mathlib.AlgebraicGeometry.Properties
import Mathlib.Topology.Sober

/-! The dimension is preserved on adjoining the generic points. -/
noncomputable section
open Set TopologicalSpace
namespace ThetaSquare.ZPoint
variable {X : Type} [TopologicalSpace X]

theorem specializes_iff (p q : ZPoint X) : p ⤳ q ↔ q.locus ⊆ p.locus := by
  rw [specializes_iff_forall_open]
  constructor
  · intro h x hx
    by_contra n
    obtain ⟨_,m,v⟩ := h _ (open_touch p.closed.isOpen_compl) ⟨x,hx,n⟩
    exact v m
  rintro m _ ⟨_,_,rfl⟩ ⟨x,u,v⟩
  exact ⟨x,m u,v⟩

attribute [local instance] specializationOrder

def byLocus [T0Space (ZPoint X)] : ZPoint X ≃o IrreducibleCloseds X where
  toFun p := ⟨p.locus,p.irr,p.closed⟩
  invFun s := ⟨s,s.isIrreducible,s.isClosed⟩
  left_inv _ := rfl
  right_inv _ := rfl
  map_rel_iff' := by
    intro p q
    exact (specializes_iff q p).symm

theorem dim_eq (X : Type) [TopologicalSpace X] [T0Space (ZPoint X)] [QuasiSober (ZPoint X)] :
    topologicalKrullDim (ZPoint X) = topologicalKrullDim X :=
  Order.krullDim_eq_of_orderIso (irreducibleSetEquivPoints.trans byLocus)

end ThetaSquare.ZPoint

namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem jac_dimension : topologicalKrullDim (jacScheme c) = 2 := by
  have t : T0Space (Surface c) := inferInstanceAs (T0Space (jacScheme c))
  have s : QuasiSober (Surface c) := inferInstanceAs (QuasiSober (jacScheme c))
  exact (ZPoint.dim_eq (Pic c)).trans (surface_dimension c)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.jac_dimension
