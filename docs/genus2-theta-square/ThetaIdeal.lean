import ShiftedAbel
import TranslatedTheta

/-! On every open the kernel of restriction to a shifted Abel curve
is precisely the functions in the negative theta sheaf. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra

theorem classical_near {U : (jacScheme c).Opens} {z : Pic c} (h : classicalPoint c z ∈ U) :
    ∀ᶠ y in 𝓝 z, classicalPoint c y ∈ U :=
  (ZPoint.point_continuous (X := Pic c)).continuousAt.tendsto.eventually (U.isOpen.eventually_mem h)

theorem theta_divide {z : Pic c} {r : Mer c} {f : Pic c → K} (a : Pic c)
    (h : JRep c z r f) :
    cartierGerm c (thetaData c a)⁻¹ z r ↔
      ∀ᶠ y in 𝓝 z, y ∈ thetaAt c a → f y = 0 := by
  rw [cartierGerm,factor_inv]
  have n := factor_ne c (thetaData c a) z
  obtain ⟨e,hk,u⟩ := theta_frame c a z
  have t := hk.at_center c
  constructor
  · rintro ⟨g,hg⟩
    have w := u.mul c hg
    rw [mul_inv_cancel_left₀ n] at w
    filter_upwards [h.agree_near c w,t.zero] with y hy m a
    exact hy.trans (by rw [m a,zero_mul])
  intro v
  obtain ⟨g,hg,a⟩ := t.divide _ h.regular v
  have w := h.local_eq c (u.mul c (hg.rep c)) a
  rw [w,inv_mul_cancel_left₀ n]
  exact (hg.rep c).good c

theorem ideal_sections (a : Pic c) {U : (jacScheme c).Opens}
    (s : Functions.ringOn (surfaceRing c) U) :
    s ∈ RingHom.ker ((shiftedAbel c a).app U).hom ↔
      s.val ∈ surfaceSections c (thetaData c a)⁻¹ U := by
  refine (shifted_ker c a (U := U) s).trans ?_
  have b := (on_classical c U _ s.property.1).mp s.property
  constructor
  · refine fun t => ⟨s.property.1,fun z h => ?_⟩
    obtain ⟨f,hf⟩ := b z h
    apply (theta_divide c a hf).mpr
    filter_upwards [classical_near c h,hf.near c] with y hy r e
    rw [s.property.1 _ ⟨_,hy⟩] at r
    exact (jEval_rep c hy s r).symm.trans (t y hy e)
  intro t z h m
  obtain ⟨f,hf⟩ := b z h
  exact (jEval_rep c h s hf).trans (((theta_divide c a hf).mp (t.2 z h)).self_of_nhds m)

attribute [local instance] shifted_closed

theorem theta_ideal (a : Pic c) (U : (jacScheme c).affineOpens)
    (s : Functions.ringOn (surfaceRing c) U.val) :
    s ∈ (shiftedAbel c a).ker.ideal U ↔
      s.val ∈ surfaceSections c (thetaData c a)⁻¹ U.val := by
  rw [Scheme.Hom.ker_apply]
  exact ideal_sections c a s

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.ideal_sections
#print axioms ThetaSquare.Quintic.theta_ideal
