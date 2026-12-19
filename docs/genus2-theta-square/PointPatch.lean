import Support
import CurveValues

/-! A single finite point and the parameter cut out by a vertical line. -/
noncomputable section
open Polynomial FractionalIdeal TopologicalSpace
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology

def verticalUnit (p : Aff c) : (FF c)ˣ :=
  Units.mk0 (inc c (i c (X - C p.val.1)))
    (IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors (mem_nonZeroDivisors_iff_ne_zero.mpr (xne c _)))

variable [CharZero K]

def pointPatch (p : Aff c) : Patch c := (-Additive.ofMul (U c (some p)),0)

theorem patch_sum (p q : Aff c) :
    pointPatch c p + pointPatch c q = pairLine c (some p) (some q) := by
  refine Prod.ext ?_ ?_
  · change -Additive.ofMul (U c (some p)) + -Additive.ofMul (U c (some q)) =
      -Additive.ofMul (U c (some p) * U c (some q))
    rw [← neg_add]
    rfl
  change (0 : ℤ) + 0 = 2 - weight c (some p) (some q)
  unfold weight u
  rw [natDegree_mul (base_ne c _) (base_ne c _)]
  simp [base]

theorem patch_off {p q : Aff c} (n : p ≠ q) :
    germ c (-(pointPatch c q)) (placeOf c (some p)) 1 := by
  obtain ⟨r,a,b⟩ := separates c p (some q) (mt Option.some.inj n)
  change ¬ denom c (- -Additive.ofMul (U c (some q))).toMul.val 1 ≤ RingHom.ker (atPoint c p)
  rw [neg_neg]
  intro g
  apply b
  apply RingHom.mem_ker.mp
  apply g
  change inc c r * 1 ∈ (U c (some q)).val
  rw [mul_one,val_U]
  exact (mem_coeIdeal _).mpr ⟨r,a,rfl⟩

theorem patch_one (q : Aff c) (P : FinitePlace c) :
    germ c (pointPatch c q) (some P) 1 := by
  apply (allAffine c _ _ _).mpr _ P
  let M := U c (some q)
  have a : M.val ≤ 1 := by unfold M; rw [val_U]; exact coeIdeal_le_one
  have b : (M⁻¹).val * M.val ≤ (M⁻¹).val * 1 :=
    mul_le.mpr fun _ ha _ hb => mul_mem_mul ha (a hb)
  rw [Units.inv_mul,mul_one] at b
  exact b ((mem_one_iff _).mpr ⟨1,map_one _⟩)

theorem vertical_patch (p : Aff c) :
    U c (some p) * U c (some (conjugate c p)) =
      toPrincipalIdeal (R c) (FF c) (verticalUnit c p) := by
  rw [← Units.val_inj,Units.val_mul,val_U,val_U,← coeIdeal_mul,coe_toPrincipalIdeal]
  change (↑(I c (some p) * I c (bar c (some p))) : FI c) = _
  rw [pair_prod,coeIdeal_span_singleton]
  rfl

theorem vertical_inverse (p : Aff c) (P : FinitePlace c) :
    germ c (pointPatch c p + pointPatch c (conjugate c p)) (some P)
      ((↑(verticalUnit c p)⁻¹ : FF c)) := by
  rw [patch_sum]
  apply (allAffine c _ _ _).mpr _ P
  change _ ∈ ((U c (some p) * U c (some (conjugate c p)))⁻¹).val
  rw [vertical_patch,← map_inv,coe_toPrincipalIdeal]
  exact mem_spanSingleton_self _ _

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.vertical_inverse
