import IdealInclusion

/-! Any equation which generates the reduced ideal gives a basis of
the negative theta line, with its prescribed value on all nearby points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Opposite ThetaSquare.Functions Scheme.Modules
variable (a : Pic c)
variable {V : (jacScheme c).Opens} {r : Mer c}
variable (n : r ≠ 0) (h : ∀ y, classicalPoint c y ∈ V → ThetaFrame c a y r)

include h in
theorem generator_criterion (y : Pic c) (hy : classicalPoint c y ∈ V) (b : Mer c) :
    cartierGerm c 1 y b ↔ cartierGerm c (thetaData c a)⁻¹ y (r*b) := by
  apply change_cartier
  rw [factor_inv,factor_one,div_one,← div_eq_mul_inv]
  exact (theta_frame c a y).overlap c (h y hy)

def generator_trivialization :
    ModuleData.LocalChange
      (ModuleData.ofPresheaf (PresheafOfModules.unit
        (presheaf (X := SurfaceCat c) (surfaceRing c) ⋙ forget₂ CommRingCat RingCat)))
      (surfaceData c (thetaData c a)⁻¹) V where
  app U i := (surfaceUnit c U).trans (onSections c 1 (thetaData c a)⁻¹ r n U
    (fun y hy => generator_criterion c a h y (i hy)))
  add U i s t := by
    apply Subtype.ext
    funext q
    exact mul_add r _ _
  smul U i u s := by
    apply Subtype.ext
    funext q
    exact mul_left_comm r _ _
  natural _ _ _ := rfl

theorem equation_basis {z : Pic c} {e : Pic c → K} (k : Equation c a z e) :
    ∃ V : (jacScheme c).Opens, classicalPoint c z ∈ V ∧
      ∃ s : Sections.Sec (idealLine c a) V, Sections.Basis (idealLine c a) V s ∧
        ∀ y (hy : classicalPoint c y ∈ V), jEval c y hy (evalHom (idealInclusion c a) V s) = e y := by
  have u := (k.at_center c).regular.rep c
  obtain ⟨V,hz,d⟩ := surface_neighborhood c ((k.near c).and (u.near c))
  let r := (k.at_center c).regular.rat c
  have m : ∀ y, classicalPoint c y ∈ V → ThetaFrame c a y r :=
    fun y hy => ⟨e,d y hy⟩
  let w : LocalIso (trivial (jacScheme c)) (idealLine c a) V :=
    ModuleData.asLocal _ _ (generator_trivialization c a (k.rat_ne c) m)
  refine ⟨V,hz,_,Sections.basis_local w (Sections.unit_basis V),fun y hy => ?_⟩
  apply jEval_rep c hy
  change JRep c y (r * 1) e
  rw [mul_one]
  exact (d y hy).2

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.equation_basis
