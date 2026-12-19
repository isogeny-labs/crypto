import FieldCocycle
import CartierFrame

/-! Construct a Cartier datum from arbitrary local module trivializations. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions

def fromFrames (M : (jacScheme c).Modules) (T : Frames M) :
    FieldFrames (X := SurfaceCat c) (surfaceRing c) (ModuleData.ofPresheaf M.val) where
  chart := T.chart
  center := T.center
  maps i := {
    app := fun U h => ((T.frame i).app U h).toEquiv
    add := fun U h => map_add ((T.frame i).app U h)
    smul := fun U h => map_smul ((T.frame i).app U h)
    natural := (T.frame i).natural }

variable {M : ModuleData (ringData (X := SurfaceCat c) (surfaceRing c))}
variable (T : FieldFrames (X := SurfaceCat c) (surfaceRing c) M)

def localCoefficient (p : Surface c) := T.factor (genericJ c) (genericJ c).pt p

theorem coeff_nonzero (p : Surface c) : localCoefficient c T p ≠ 0 :=
  T.factor_nonzero _ _ _

theorem coeff_unit (i j : Surface c) (z : Pic c) (a : classicalPoint c z ∈ T.chart i)
    (b : classicalPoint c z ∈ T.chart j) :
    JUnit c z (localCoefficient c T i / localCoefficient c T j) := by
  have v := T.factor_at (genericJ c) i j (classicalPoint c z) a b
  have w := T.factor_at (genericJ c) j i (classicalPoint c z) b a
  rw [surface_classical] at v w
  rw [localCoefficient,localCoefficient,T.factor_ratio]
  exact ⟨T.factor_nonzero _ _ _,w,by rw [T.factor_reverse]; exact v⟩

def frameCartier : Cartier c := by
  refine ⟨fun z => Units.mk0 _ (coeff_nonzero c T (classicalPoint c z)),?_⟩
  intro z
  have u : IsOpen (classicalPoint c ⁻¹' (T.chart (classicalPoint c z)).1) :=
    (T.chart _).isOpen.preimage ZPoint.point_continuous
  exact (u.eventually_mem (show z ∈ _ from T.center _)).mono
    fun y a => coeff_unit c T _ _ y a (T.center _)

theorem frame_factor (z : Pic c) :
    localFactor c (frameCartier c T) z = localCoefficient c T (classicalPoint c z) := rfl

theorem coeff_generator (p : Surface c) (z : Pic c) (a : classicalPoint c z ∈ T.chart p)
    (r : Mer c) : cartierGerm c 1 z r ↔
      cartierGerm c (frameCartier c T) z ((localCoefficient c T p)⁻¹ * r) := by
  apply change_cartier
  rw [factor_one,div_one,frame_factor,inv_mul_eq_div]
  exact coeff_unit c T _ _ z (T.center _) a

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.frameCartier
