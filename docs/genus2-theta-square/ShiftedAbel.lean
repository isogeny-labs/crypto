import OpenExt
import AbelClosed

/-! The ideal of a translated Abel image is detected at its field-valued points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
attribute [local instance] schemeSmooth integral_curve abel_closed

def shiftedAbel (a : Pic c) : scheme c ⟶ jacScheme c :=
  abelMap c ≫ (translation c (-a)).hom

theorem shifted_over (a : Pic c) : shiftedAbel c a ≫ jacBase c = baseMap c := by
  rw [shiftedAbel,Category.assoc,translation_base,abel_over]

theorem shifted_closed (a : Pic c) : IsClosedImmersion (shiftedAbel c a) := by
  unfold shiftedAbel
  infer_instance

theorem shifted_point (a : Pic c) (p : Points c) :
    post _ _ (shiftedAbel c a) (shifted_over c a) (curvePoint c p) =
      rationalPoint c (abel c p - a) := by
  obtain ⟨z,e⟩ := (rationalPoint c).surjective
    (post _ _ (shiftedAbel c a) (shifted_over c a) (curvePoint c p))
  rw [← e]
  apply congrArg (rationalPoint c)
  apply classical_injective c
  have t := rational_apply c z
  rw [e] at t
  change (translation c (-a)).hom (abelMap c (place (baseMap c) (curvePoint c p))) =
    classicalPoint c z at t
  rw [curve_place,abel_apply,translation_apply] at t
  rw [sub_eq_add_neg]
  exact t.symm

theorem shifted_ker (a : Pic c) {U : (jacScheme c).Opens} (s : Γ(jacScheme c, U)) :
    s ∈ RingHom.ker ((shiftedAbel c a).app U).hom ↔
      ∀ z (hz : classicalPoint c z ∈ U), z ∈ thetaAt c a → jEval c z hz s = 0 := by
  rw [ker_open_iff _ _ _ (shifted_over c a)]
  have t (p : Points c) :
      place (jacBase c) (rationalPoint c (abel c p - a)) =
        classicalPoint c (abel c p - a) := rational_apply c _
  constructor
  · rintro h z hz ⟨p,hp⟩
    change abel c p = z + a at hp
    have i : abel c p - a = z := sub_eq_iff_eq_add.mpr hp
    have r := h (curvePoint c p)
    rw [shifted_point,i] at r
    exact r (by rw [show place _ (rationalPoint c z) = _ from rational_apply c _]; exact hz)
  intro h q
  obtain ⟨p,rfl⟩ := curve_surj c q
  rw [shifted_point]
  intro hp
  exact h _ ((t p) ▸ hp) ⟨p,(sub_add_cancel _ _).symm⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.shifted_closed
#print axioms ThetaSquare.Quintic.shifted_ker
