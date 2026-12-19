import FormCharts

/-! The local generator on the reciprocal chart has multiplier -x.
Its double pole is exactly compensated by the 2W twist. -/
noncomputable section
open WithZero
open Polynomial AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
open ThetaSquare.Sections
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra

def backFrame : (FF c)ˣ := Units.mk0 (-xcoord c) (neg_ne_zero.mpr (xcoord_ne c))

theorem back_frame_test (x : scheme c) (h : x ∈ secondOpen c) (r : FF c) :
    germ c 0 x r ↔ germ c (canonicalPatch c) x ((backFrame c).val * r) := by
  have u : recip c ∈ stalkRing c x := by
    obtain ⟨Q,rfl⟩ := h
    rw [toCurve_ring]
    exact Chart.base_mem (FF c) Q (uChart c)
  change germ c 0 x r ↔ germ c (canonicalPatch c) x (-xcoord c * r)
  cases x with
  | none =>
    rw [atW,atW,map_mul,Valuation.map_neg,xcoord,x_size]
    change atInfinity c r ≤ exp (0:ℤ) ↔ exp (2:ℤ) * atInfinity c r ≤ exp (2:ℤ)
    rw [exp_zero]
    simpa only [mul_one] using (mul_le_mul_iff_right₀ (b := atInfinity c r) (c := 1)
      (show 0 < exp (2:ℤ) from pos_of_ne_zero exp_ne_zero)).symm
  | some P =>
    have a : xcoord c ∈ stalkRing c (some P) := Chart.base_mem (FF c) P _
    let L := stalkRing c (some P)
    change germ c 0 _ r ↔ germ c 0 (some P) (-xcoord c * r)
    rw [← structure_test,← structure_test]
    refine ⟨fun e => L.mul_mem (L.neg_mem a) e,fun e => ?_⟩
    have b := L.mul_mem (L.neg_mem u) e
    rw [← mul_assoc,neg_mul_neg,recip,inv_mul_cancel₀ (xcoord_ne c),one_mul] at b
    exact b

def backForms [CharZero K] [IsAlgClosed K] : FormChart c (secondOpen c) where
  f := reflect 6 c.f
  p := backPlane c
  constant := back_base c
  regular z _ h := by
    obtain ⟨Q,rfl⟩ := h
    rw [toCurve_ring]
    exact Chart.base_mem (FF c) Q (secondEquiv c z)
  fraction x hx r hr := by
    obtain ⟨Q,rfl⟩ := hx
    rw [toCurve_ring] at hr ⊢
    obtain ⟨a,b,h,e⟩ := (Chart.regular_iff (FF c) Q r).mp hr
    have u := (Chart.avoids (FF c) Q b).mp h
    obtain ⟨a',rfl⟩ := (secondEquiv c).surjective a
    obtain ⟨b',rfl⟩ := (secondEquiv c).surjective b
    exact ⟨a',b',u, (mul_comm _ _).trans ((eq_div_iff u.1).mp e)⟩
  frame := backFrame c
  test := back_frame_test c
  scaled := diff_back c
  coprime := reflected_coprime c

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.backForms
