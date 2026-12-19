import CartierScalar

/-! Equality of Cartier classes is exactly isomorphism of the resulting modules. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
variable (D E : Cartier c)

theorem reciprocal_factor (z : Pic c) :
    cartierGerm c D z (localFactor c D z)⁻¹ := by
  rw [cartierGerm,mul_inv_cancel₀ (factor_ne c D z)]
  exact (rep_one c z).good c

theorem cartier_class_of_change
    (e : ModuleData.Change (surfaceData c D) (surfaceData c E)) :
    divisorClass c D = divisorClass c E := by
  obtain ⟨u,h⟩ := cartier_germs c e
  have v (z) : JUnit c z (u * (localFactor c E z / localFactor c D z)) := by
    obtain ⟨a,m,t⟩ := (h z).2 _ (reciprocal_factor c E z)
    have w := (h z).1 _ (reciprocal_factor c D z)
    have k : u * (localFactor c E z / localFactor c D z) *
        (localFactor c D z * a) = 1 := by
      rw [mul_assoc,← mul_assoc (_ / _),div_mul_cancel₀ _ (factor_ne c D z),mul_left_comm,t,
        mul_inv_cancel₀ (factor_ne c E z)]
    refine ⟨left_ne_zero_of_mul_eq_one k,?_,?_⟩
    · rw [div_eq_mul_inv,mul_left_comm]
      exact w
    rw [inv_eq_of_mul_eq_one_right k]
    exact m
  exact ((divisor_eq_iff c E D).mpr ⟨u,left_ne_zero_of_mul (v 0).1,v⟩).symm

theorem cartier_module_iff :
    Nonempty (cartierModule c D ≅ cartierModule c E) ↔ divisorClass c D = divisorClass c E := by
  refine ⟨fun ⟨e⟩ => ?_,fun h => ⟨cartierIso c D E h⟩⟩
  apply cartier_class_of_change c D E
  exact ModuleData.fromIso ((Scheme.Modules.toPresheafOfModules (jacScheme c)).mapIso e)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cartier_module_iff
