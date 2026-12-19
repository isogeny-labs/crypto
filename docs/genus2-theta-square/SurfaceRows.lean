import SurfaceOverlap
import OverBase

/-! Homogeneous coordinates on the surface, normalized on four affine windows. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Projective MvPolynomial
attribute [local instance] MvPolynomial.gradedAlgebra

structure SurfaceRows (B : BranchPair c) (ι : Type) where
  index : Fin 4 → ι
  form : ι → Mer c
  ne : ∀ i, form (index i) ≠ 0
  row : Fin 4 → ι → datumRing c
  formula : ∀ i t, embedAt c (center4 c B i) (row i t) = form t / form (index i)
  domain : ∀ i j d, (row i (index j)).val d ≠ 0 ↔
    Outside c (chart c (center4 c B i) d + center4 c B j)

namespace SurfaceRows
variable {B : BranchPair c} {ι : Type} (D : SurfaceRows c B ι)

def evalRow (i : Fin 4) : MvPolynomial ι K →+* datumRing c :=
  (MvPolynomial.aeval (D.row i)).toRingHom

theorem eval_var (i : Fin 4) (t : ι) : D.evalRow c i (X t) = D.row i t :=
  aeval_X (D.row i) t

theorem eval_scalar (i : Fin 4) (k : K) :
    D.evalRow c i (C k) = algebraMap K (datumRing c) k := aeval_C _ _

theorem one (i : Fin 4) : D.evalRow c i (X (D.index i)) = 1 := by
  rw [D.eval_var]
  apply embed_injective c (center4 c B i)
  rw [D.formula,div_self (D.ne i),map_one]

def chartMap (i : Fin 4) : Spec (CommRingCat.of (datumRing c)) ⟶ projectiveSpace ι K :=
  toProj (homogeneousSubmodule ι K) (D.evalRow c i) (variable_deg K (D.index i))
    (by decide) (by rw [D.one]; exact isUnit_one)

theorem glue :
    ∃ m : jacScheme c ⟶ projectiveSpace ι K, ∀ i, enterJac c (center4 c B i) ≫ m = D.chartMap c i := by
  let a := fun i => jacWindow c (center4 c B i)
  let u := fun i => mapChart (a i) (D.evalRow c i) (D.index i) (D.one c i)
  have w (i j) :
      (jacScheme c).homOfLE (show jacOpen c (center4 c B i) ⊓ jacOpen c (center4 c B j) ≤
          jacOpen c (center4 c B i) from inf_le_left) ≫ u i =
        (jacScheme c).homOfLE (show jacOpen c (center4 c B i) ⊓ jacOpen c (center4 c B j) ≤
          jacOpen c (center4 c B j) from inf_le_right) ≫ u j := by
    refine jac_agree c _ _ _ _ _ _ _ _ ?_ ?_
    · intro x
      rw [D.eval_scalar,D.eval_scalar,AlgHom.commutes,AlgHom.commutes]
    intro t
    rw [D.eval_var,D.eval_var,D.eval_var,D.formula,D.formula,D.formula,
      div_mul_div_cancel₀ (D.ne j)]
  obtain ⟨m,e⟩ := glueFamily _ (four_windows c B) u w
  refine ⟨m,fun i => ?_⟩
  exact (Category.assoc _ _ _).trans
    ((congrArg ((a i).hom ≫ ·) (e i)).trans ((a i).hom_inv_id_assoc _))

def morphism := (D.glue c).choose

theorem enter (i : Fin 4) :
    enterJac c (center4 c B i) ≫ D.morphism c = D.chartMap c i := (D.glue c).choose_spec i

theorem over_base : D.morphism c ≫ projectiveBase ι K = jacBase c := by
  apply family_ext _ (four_windows c B) (A := fun _ => Spec (CommRingCat.of (datumRing c)))
    (fun i => jacWindow c (center4 c B i))
  intro i
  change enterJac c _ ≫ _ = enterJac c _ ≫ _
  rw [← Category.assoc,D.enter,enterJac_over]
  exact Projective.over (D.evalRow c i) (D.index i) _ _ (D.eval_scalar c i)

end SurfaceRows
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.SurfaceRows.over_base
