import SurfaceCocycle

/-! Every locally free rank-one module is represented by Cartier data. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
variable {M : ModuleData (ringData (X := SurfaceCat c) (surfaceRing c))}
variable (T : FieldFrames (X := SurfaceCat c) (surfaceRing c) M)

def localFrameMap (p : Surface c) :
    ModuleData.LocalChange M (surfaceData c (frameCartier c T)) (T.chart p) where
  app U i := (T.readFrame p U i).trans ((surfaceUnit c U).trans
    (onSections c 1 (frameCartier c T) _ (inv_ne_zero (coeff_nonzero c T p)) U
      (fun z hz => coeff_generator c T p z (i hz))))
  add U i s t := by
    apply Subtype.ext
    funext q
    exact (congrArg (fun f : ringOn (surfaceRing c) U => (localCoefficient c T p)⁻¹ * f.val q)
      ((T.maps p).add U i s t)).trans (mul_add _ _ _)
  smul U i r s := by
    apply Subtype.ext
    funext q
    exact (congrArg (fun f : ringOn (surfaceRing c) U => (localCoefficient c T p)⁻¹ * f.val q)
      ((T.maps p).smul U i r s)).trans (mul_left_comm _ _ _)
  natural {U V} j i s := by
    apply Subtype.ext
    funext q
    exact congrArg (fun f : ringOn (surfaceRing c) V => (localCoefficient c T p)⁻¹ * f.val q)
      ((T.maps p).natural j i s)

theorem localFrame_value (p : Surface c) (U : JOpen c) (i : U ≤ T.chart p)
    (s : M.obj U) (q : U) :
    (show surfaceSections c (frameCartier c T) U from
      (localFrameMap c T p).app U i s).val q =
      (localCoefficient c T p)⁻¹ * (T.readFrame p U i s).val q := rfl

def frameChanges : ModuleData.ChartChanges M (surfaceData c (frameCartier c T)) where
  chart := T.chart
  center := T.center
  localMap := localFrameMap c T
  agree p q U i j s := by
    apply Subtype.ext
    funext a
    rw [localFrame_value,localFrame_value,← T.change (genericJ c) p q U i j s a]
    rw [← T.factor_ratio (genericJ c) q p]
    unfold localCoefficient
    have a := T.factor_nonzero (genericJ c) (genericJ c).pt p
    have b := T.factor_nonzero (genericJ c) (genericJ c).pt q
    field_simp

theorem surface_all_modules (A : (jacScheme c).Modules) (h : RankOne A) :
    ∃ D : Cartier c, Nonempty (A ≅ cartierModule c D) := by
  let T := fromFrames c A (frames A h)
  exact ⟨frameCartier c T,⟨ModuleData.ChartChanges.moduleIso _ _ (frameChanges c T)⟩⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.surface_all_modules
