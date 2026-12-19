import Degree
import Tangents

/-! The degree-two line attached to an incidence pair on the completed curve. -/
noncomputable section
open FractionalIdeal Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] [CharZero K] (c : Model K)

def pairLine (p q : Points c) : Patch c :=
  (-Additive.ofMul (U c p * U c q),2 - weight c p q)

theorem incidence (x : Pic c) (hx : x ≠ 0) (p q : Points c)
    (h : abel c p + abel c q = -x) :
    (∀ r, (r = p ∨ r = q) ↔ ∃ s, abel c r + x = abel c s) ∧
    (p = q → ∃ s, abel c p + x = abel c s ∧ PrincipalPart c p s) := by
  have a : abel c p + x = abel c (bar c q) := by
    rw [neg_bar]
    exact eq_neg_iff_add_eq_zero.mpr (by rw [add_right_comm,h,neg_add_cancel])
  constructor
  · intro r
    constructor
    · rintro (rfl|rfl)
      · exact ⟨_,a⟩
      · refine ⟨bar c p,?_⟩
        rw [neg_bar]
        exact eq_neg_iff_add_eq_zero.mpr (by rw [add_right_comm,add_comm (abel c r),h,neg_add_cancel])
    · rintro ⟨s,hs⟩
      apply uniquePair c p q r (bar c s) (by rw [h]; exact neg_ne_zero.mpr hx)
      rw [neg_bar,← hs,h]
      abel
  · rintro rfl
    refine ⟨_,a,(part_iff c _ _ ?_).mpr rfl⟩
    intro t
    rw [← t] at a
    exact hx (add_left_cancel (a.trans (add_zero _).symm))

variable [IsAlgClosed K]

theorem pair_class (p q : Points c) :
    classify c (pairLine c p q) = (abel c p + abel c q,2) := by
  let M := U c p * U c q
  have inv : finiteDegree c M⁻¹ = -finiteDegree c M := by
    have a := degree_mul c M M⁻¹
    have b := degree_mul c 1 1
    rw [mul_inv_cancel] at a
    rw [one_mul] at b
    omega
  apply Prod.ext
  · change Additive.ofMul (ClassGroup.mk (FF c) (U c p * U c q)⁻¹) = abel c p + abel c q
    rw [map_inv,map_mul,abel_U,abel_U,← neg_add]
    rfl
  · change 2 - weight c p q - finiteDegree c M⁻¹ = 2
    rw [inv]
    unfold M weight u
    rw [degree_mul,pointDegree,pointDegree,natDegree_mul (base_ne c p) (base_ne c q)]
    omega

open scoped Classical
def axis (x : Pic c) : Patch c :=
  if _ : x = 0 then pairLine c none none
  else pairLine c (covers c (-x)).choose (covers c (-x)).choose_spec.choose

theorem axis_class (x : Pic c) : classify c (axis c x) = (-x,2) := by
  unfold axis
  split
  · subst x
    rw [pair_class]
    simp [abel]
  · rw [pair_class,(covers c (-x)).choose_spec.choose_spec]

/-- The two products of the degree-two lines differ by a rational change.
The parameter z allows an arbitrary choice of origin for the family. -/
theorem axis_square (z x y : Pic c) :
    RationalChange c (axis c (z+x) + axis c (z+y)) (axis c (z+(x+y)) + axis c z) := by
  apply (class_iff c _ _).mp
  simp only [map_add,axis_class,Prod.mk_add_mk]
  congr 1
  abel

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.incidence
#print axioms ThetaSquare.Quintic.axis_square
