import BranchFinite
import RowRings
import ChartFinite
import Mathlib.AlgebraicGeometry.Morphisms.Proper

/-! Finiteness of the four-coordinate morphism implies properness of the surface. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Projective MvPolynomial
attribute [local instance] MvPolynomial.gradedAlgebra
variable (B : BranchPair c)

def branchRows : SurfaceRows c B (Fin 4) where
  index := id
  form := fourMer c B
  ne := fourMer_ne c B
  row := ratio4 c B
  formula := ratio_embed c B
  domain := ratio_open c B

theorem finite_branch_ring (i : Fin 4) :
    ((branchRows c B).coordinateRing c i).Finite :=
  finite_ratios c _ B i ((branchRows c B).scalars c i)
    ((branchRows c B).scalar_eq c i) ((branchRows c B).contains c i)

theorem finite_branch_chart (i : Fin 4) :
    IsFinite ((branchRows c B).morphism c ∣_ (branchRows c B).target c i) := by
  let D := branchRows c B
  exact proj_chart_finite (D.morphism c) (enterJac c (center4 c B i)) (D.evalRow c i)
    (D.index i) (D.one c i) (finite_branch_ring c B i) (D.enter c i)
    (fun p => (D.chart_iff c i p).mp)

set_option backward.isDefEq.respectTransparency.types false in
theorem branch_finite : IsFinite ((branchRows c B).morphism c) := by
  have h : ⨆ i, (branchRows c B).target c i = ⊤ :=
    Proj.iSup_basicOpen_eq_top' (homogeneousSubmodule (Fin 4) K) X
      (fun i => ⟨1,variable_deg K i⟩) (generate _ _)
  exact IsZariskiLocalAtTarget.of_iSup_eq_top (P := @IsFinite)
    ((branchRows c B).target c) h (finite_branch_chart c B)

theorem jac_proper : IsProper (jacBase c) := by
  obtain ⟨B⟩ := branches_exist c
  have := branch_finite c B
  have := Projective.proper (Fin 4) K
  rw [← (branchRows c B).over_base c]
  infer_instance

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.branch_finite
#print axioms ThetaSquare.Quintic.jac_proper
