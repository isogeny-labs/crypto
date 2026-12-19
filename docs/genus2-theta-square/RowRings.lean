import SurfaceDomains
import ChartRings

/-! The maps on coordinate rings of the distinguished target charts. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Projective MvPolynomial
attribute [local instance] MvPolynomial.gradedAlgebra
open HomogeneousLocalization

namespace SurfaceRows
variable {B : BranchPair c} {ι : Type} (D : SurfaceRows c B ι)

def coordinateRing (i : Fin 4) := coords (D.evalRow c i) (D.index i) (D.one c i)

def scalars (i : Fin 4) := (fromZeroRingHom (homogeneousSubmodule ι K)
  (Submonoid.powers (X (D.index i)))).comp (embedBase ι K)

theorem scalar_eq (i : Fin 4) :
    (D.coordinateRing c i).comp (D.scalars c i) = algebraMap K (datumRing c) := by
  apply RingHom.ext
  intro x
  exact (on_scalars (D.evalRow c i) (f := X (D.index i))
    (by rw [D.one]; exact isUnit_one) x).trans (D.eval_scalar c i x)

theorem contains (i : Fin 4) (t : ι) :
    D.row i t ∈ (D.coordinateRing c i).range := by
  rw [← D.eval_var c i t]
  exact var_image (D.evalRow c i) _ (D.one c i) t

theorem containsBase (i : Fin 4) (x : K) :
    algebraMap K (datumRing c) x ∈ (D.coordinateRing c i).range :=
  ⟨D.scalars c i x,DFunLike.congr_fun (D.scalar_eq c i) x⟩

end SurfaceRows
end ThetaSquare.Quintic
