import SurfaceModule
import ModuleMaps

/-! A principal change of Cartier data induces an isomorphism of scheme modules. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions

theorem good_times_unit {z : Pic c} {u r : Mer c} (h : JUnit c z u) :
    JGood c z r ↔ JGood c z (u*r) :=
  ⟨fun k => h.2.1.mul c k,fun k => by
    simpa only [inv_mul_cancel_left₀ h.1] using h.2.2.mul c k⟩

variable (D E : Cartier c) (r : Mer c)

theorem change_cartier (z : Pic c)
    (h : JUnit c z (r * (localFactor c E z / localFactor c D z))) (a : Mer c) :
    cartierGerm c D z a ↔ cartierGerm c E z (r*a) := by
  have e := factor_ne c D z
  rw [cartierGerm,cartierGerm,good_times_unit c h]
  have v : r * (localFactor c E z / localFactor c D z) * (localFactor c D z * a) =
      localFactor c E z * (r*a) := by
    rw [mul_assoc,← mul_assoc (_ / _),div_mul_cancel₀ _ e,mul_left_comm]
  rw [v]

def onSections (n : r ≠ 0) (U : JOpen c)
    (h : ∀ z, classicalPoint c z ∈ U → ∀ a, cartierGerm c D z a ↔ cartierGerm c E z (r*a)) :
    surfaceSections c D U ≃ surfaceSections c E U where
  toFun s := ⟨fun p => r * s.val p,fun p q => congrArg (r * ·) (s.property.1 p q),
    fun z hz => (h z hz _).mp (s.property.2 z hz)⟩
  invFun s := ⟨fun p => r⁻¹ * s.val p,fun p q => congrArg (r⁻¹ * ·) (s.property.1 p q),
    fun z hz => (h z hz _).mpr (by rw [mul_inv_cancel_left₀ n]; exact s.property.2 z hz)⟩
  left_inv s := Subtype.ext (funext fun p => inv_mul_cancel_left₀ n (s.val p))
  right_inv s := Subtype.ext (funext fun p => mul_inv_cancel_left₀ n (s.val p))

def changeSections (n : r ≠ 0)
    (h : ∀ z, JUnit c z (r * (localFactor c E z / localFactor c D z))) :
    ModuleData.Change (surfaceData c D) (surfaceData c E) where
  app U := onSections c D E r n U (fun z _ => change_cartier c D E r z (h z))
  add U s t := by
    apply Subtype.ext
    funext p
    exact mul_add r _ _
  smul U x s := by
    apply Subtype.ext
    funext p
    exact mul_left_comm r _ _
  natural _ _ := rfl

def cartierIso (h : divisorClass c D = divisorClass c E) :
    cartierModule c D ≅ cartierModule c E :=
  let a := (divisor_eq_iff c E D).mp h.symm
  Scheme.Modules.fullyFaithfulToPresheafOfModules.preimageIso
    (changeSections c D E a.choose a.choose_spec.1 a.choose_spec.2).iso

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cartierIso
