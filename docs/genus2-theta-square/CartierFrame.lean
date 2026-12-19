import CartierTransport
import LocalChange

/-! Local generators at all scheme points, checked using classical centers. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions

def surfaceUnit (U : JOpen c) :
    ringOn (surfaceRing c) U ≃ surfaceSections c 1 U where
  toFun s := ⟨s.val,s.property.1,fun z h => (cartierGerm_one c z _).mpr
    ((on_classical c U _ s.property.1).mp s.property z h)⟩
  invFun s := ⟨s.val,(on_classical c U _ s.property.1).mpr
    (fun z h => (cartierGerm_one c z _).mp (s.property.2 z h))⟩
  left_inv _ := rfl
  right_inv _ := rfl

variable (D : Cartier c)

def frameAt (p : Surface c) := p.irr.nonempty.choose

def frameScalar (p : Surface c) : Mer c := (localFactor c D (frameAt c p))⁻¹

theorem frame_ne (p : Surface c) : frameScalar c D p ≠ 0 :=
  inv_ne_zero (factor_ne c D _)

def frameOpen (p : Surface c) : JOpen c :=
  ⟨_,ZPoint.open_touch (isOpen_interior (s := {z | JUnit c z
    (localFactor c D (frameAt c p) / localFactor c D z)}))⟩

theorem frame_center (p : Surface c) : p ∈ frameOpen c D p :=
  ⟨frameAt c p,p.irr.nonempty.choose_spec,mem_interior_iff_mem_nhds.mpr (compatible c D _)⟩

theorem frame_unit (p : Surface c) (z : Pic c) (hz : classicalPoint c z ∈ frameOpen c D p) :
    JUnit c z (frameScalar c D p * localFactor c D z) := by
  have w : JUnit c z (localFactor c D (frameAt c p) / localFactor c D z) :=
    interior_subset ((ZPoint.point_touch isOpen_interior z).mp hz)
  rw [frameScalar,inv_mul_eq_div]
  simpa only [inv_div] using w.inv c

theorem frame_change (p : Surface c) (E : Cartier c) (z : Pic c)
    (hz : classicalPoint c z ∈ frameOpen c D p) (r : Mer c) :
    cartierGerm c E z r ↔ cartierGerm c (D*E) z (frameScalar c D p*r) :=
  change_cartier c E (D*E) (frameScalar c D p) z
    (by rw [factor_mul,mul_div_cancel_right₀ _ (factor_ne c E z)]; exact frame_unit c D p z hz) r

end ThetaSquare.Quintic
