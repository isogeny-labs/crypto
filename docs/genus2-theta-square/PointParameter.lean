import PointPatch
import LineTensor

/-! The abscissa difference generates the point ideal at an ordinary point. -/
noncomputable section
open Polynomial FractionalIdeal TopologicalSpace
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology

def GivesBasis (x : Patch c) (P : Place c) (r : FF c) : Prop :=
  r ≠ 0 ∧ germ c x P r ∧ germ c (-x) P r⁻¹

theorem GivesBasis.product {x y : Patch c} {P : Place c} {r s : FF c}
    (a : GivesBasis c x P r) (b : GivesBasis c y P s) :
    GivesBasis c (x+y) P (r*s) := by
  refine ⟨mul_ne_zero a.1 b.1,Quintic.product c _ _ _ a.2.1 b.2.1,?_⟩
  rw [neg_add,mul_inv]
  exact Quintic.product c _ _ _ a.2.2 b.2.2

theorem GivesBasis.unit {x : Patch c} {P : Place c} {r s : FF c}
    (a : GivesBasis c x P r) (b : s ∈ stalkRing c P)
    (u : Chart.UnitAt (stalkRing c P) s) : GivesBasis c x P (r*s) := by
  have d : GivesBasis c 0 P s :=
    ⟨u.1,(structure_test c _ _).mp b,by rw [neg_zero]; exact (structure_test c _ _).mp u.2⟩
  simpa only [add_zero] using a.product c d

variable [CharZero K]

theorem point_parameter (p : Aff c) (o : p.val.2 ≠ 0) :
    GivesBasis c (-(pointPatch c p)) (placeOf c (some p)) (verticalUnit c p).val := by
  refine ⟨(verticalUnit c p).ne_zero,?_,?_⟩
  · apply (allAffine c _ _ _).mpr _ ⟨_,RingHom.ker_isPrime (atPoint c p)⟩
    change _ ∈ (- -Additive.ofMul (U c (some p))).toMul.val
    rw [neg_neg]
    change _ ∈ (U c (some p)).val
    rw [val_U]
    exact (mem_coeIdeal _).mpr ⟨i c (X - C p.val.1),Ideal.subset_span (by simp),rfl⟩
  have g : p ≠ conjugate c p := by
    intro e
    have a : p.val.2 = -p.val.2 := congrArg (fun t : Aff c => t.val.2) e
    exact (mul_ne_zero (two_ne_zero (α := K)) o) (by rw [two_mul]; exact eq_neg_iff_add_eq_zero.mp a)
  have k := product c _ _ (placeOf c (some p)) (vertical_inverse c p _) (patch_off c g)
  rw [add_neg_cancel_right,Units.val_inv_eq_inv_val,mul_one] at k
  rwa [neg_neg]

theorem parameter_pair {p q : Aff c} (o : p.val.2 ≠ 0) (n : p ≠ q) :
    GivesBasis c (-(pairLine c (some p) (some q))) (placeOf c (some p)) (verticalUnit c p).val := by
  have h : GivesBasis c (-(pointPatch c q)) (placeOf c (some p)) 1 :=
    ⟨one_ne_zero,patch_off c n,by rw [neg_neg,inv_one]; exact patch_one c q _⟩
  rw [← patch_sum,neg_add]
  simpa only [mul_one] using (point_parameter c p o).product c h

theorem away_pair {p q r : Points c} (n : ¬(r = p ∨ r = q)) :
    GivesBasis c (-(pairLine c p q)) (placeOf c r) 1 :=
  ⟨one_ne_zero,by_contra fun h => n ((zeroSet c p q r).mp h),by
    rw [neg_neg,inv_one]; exact regularOne c _ _ _⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.parameter_pair
