import Mathlib.Algebra.Group.Subgroup.Defs
import Mathlib.Tactic

/-!
# H117 quadratic trace-fiber relative holonomy

Translation by a fixed rational half identifies a quadratic trace fiber with
the anti-fixed subgroup.  The corresponding Frobenius displacement is minus
twice the translated point.  These statements concern the complete fiber;
they deliberately say nothing about a coordinate-dependent section.
-/

namespace H117RelativeHolonomy

variable {A : Type*} [AddCommGroup A]

/-- Translating a point in the trace fiber by its fixed rational half produces
an anti-fixed point. -/
theorem traceFiber_to_antiFixed (sigma : A →+ A) {P R : A}
    (hR : sigma R = R) (htrace : P + sigma P = R + R) :
    sigma (P - R) = -(P - R) := by
  rw [map_sub, hR]
  have hsum : sigma P + P = R + R := by
    simpa [add_comm] using htrace
  have hP : sigma P = R + R - P := by
    exact eq_sub_of_add_eq hsum
  rw [hP]
  abel

/-- Adding a fixed rational half to an anti-fixed point lands in its trace
fiber. -/
theorem antiFixed_to_traceFiber (sigma : A →+ A) {T R : A}
    (hR : sigma R = R) (hanti : sigma T = -T) :
    (T + R) + sigma (T + R) = R + R := by
  rw [map_add, hR, hanti]
  abel

/-- Relative Frobenius holonomy is minus twice the translated anti-fixed
point. -/
theorem relativeHolonomy_eq_neg_two (sigma : A →+ A) {P R : A}
    (hR : sigma R = R) (htrace : P + sigma P = R + R) :
    sigma P - P = -(P - R) - (P - R) := by
  have hanti := traceFiber_to_antiFixed sigma hR htrace
  calc
    sigma P - P = sigma (P - R) - (P - R) := by
      rw [map_sub, hR]
      abel
    _ = -(P - R) - (P - R) := by rw [hanti]

/-- Translation by a fixed rational half is an explicit equivalence between
the trace fiber and the anti-fixed subgroup. -/
def traceFiberEquivAntiFixed (sigma : A →+ A) (R : A) (hR : sigma R = R) :
    {P : A // P + sigma P = R + R} ≃ {T : A // sigma T = -T} where
  toFun P := ⟨P.1 - R, traceFiber_to_antiFixed sigma hR P.2⟩
  invFun T := ⟨T.1 + R, antiFixed_to_traceFiber sigma hR T.2⟩
  left_inv P := by
    apply Subtype.ext
    simp
  right_inv T := by
    apply Subtype.ext
    simp

/-- Under the explicit equivalence, complete-fiber holonomy depends only on
the anti-fixed coordinate and not on the rational half. -/
theorem completeFiber_holonomy_factorization (sigma : A →+ A)
    (R : A) (hR : sigma R = R)
    (P : {P : A // P + sigma P = R + R}) :
    sigma P.1 - P.1 =
      -(traceFiberEquivAntiFixed sigma R hR P).1 -
        (traceFiberEquivAntiFixed sigma R hR P).1 := by
  exact relativeHolonomy_eq_neg_two sigma hR P.2

end H117RelativeHolonomy

#print axioms H117RelativeHolonomy.traceFiber_to_antiFixed
#print axioms H117RelativeHolonomy.antiFixed_to_traceFiber
#print axioms H117RelativeHolonomy.relativeHolonomy_eq_neg_two
#print axioms H117RelativeHolonomy.traceFiberEquivAntiFixed
#print axioms H117RelativeHolonomy.completeFiber_holonomy_factorization
