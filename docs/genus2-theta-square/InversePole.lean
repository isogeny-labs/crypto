import OriginTheta
import AbelMap

/-! Recover 1/X and Y/X³ directly from a two-point translate near the origin. -/
noncomputable section
open Polynomial Filter ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) (p q : Aff c)

def slopeOffset (d : Datum c) :=
  (d.w c).coeff 2 + c.f.leadingCoeff * (p.val.1 + q.val.1)

def poleDen (d : Datum c) :=
  residueAt c p d ^ 2 - rootAt c p.val.1 d ^ 2 * slopeOffset c p q d

def inverseU (d : Datum c) :=
  c.f.leadingCoeff * rootAt c p.val.1 d ^ 2 / poleDen c p q d

def inverseUK (d : Datum c) :=
  c.f.leadingCoeff * rootAt c p.val.1 d * residueAt c p d / poleDen c p q d

def inverseV (d : Datum c) :=
  inverseUK c p q d * backA c d (inverseU c p q d) +
    inverseU c p q d ^ 2 * backV c d (inverseU c p q d)

variable {p q} {d e : Datum c} {r : Aff c} {k : K}

theorem pole_abscissa (h : Step c d (conjugate c p) k e) (a : Presents c e r q) :
    k^2 - slopeOffset c p q d = c.f.leadingCoeff * r.val.1 := by
  have w : e.a.coeff 2 = 1 := e.two ▸ e.monic.coeff_natDegree
  have z : d.a.coeff 2 = 1 := d.two ▸ d.monic.coeff_natDegree
  have t := step_coeff c h 1
  rw [show 1+1 = 2 by rfl,cutPoly,coeff_sub,coeff_add,coeff_C_mul,coeff_C_mul,
    coeff_eq_zero_of_natDegree_lt (show d.v.natDegree < 2 from Nat.lt_succ_of_le d.small),z,w,
    (a.coeffs c).1] at t
  have i : (-r.val.1 - q.val.1 - p.val.1) * c.f.leadingCoeff =
      (d.w c).coeff 2 - (2*k*0 + k^2*1) := by
    apply (eq_div_iff (lead_ne c)).mp
    simp only [t,mul_one]
    exact add_sub_cancel_right _ p.val.1
  unfold slopeOffset
  linear_combination i

theorem pole_ordinate (h : Step c d (conjugate c p) k e) (a : Presents c e r q) :
    r.val.2 = k * d.a.eval r.val.1 + d.v.eval r.val.1 := by
  have t := a.eval c
  rw [h.line,eval_sub,eval_mul,eval_C,eval_sub,
    show e.a.eval r.val.1 = 0 from a.root c] at t
  linear_combination t

theorem pole_inverse (h : Step c d (conjugate c p) k e) (a : Presents c e r q)
    (n : poleDen c p q d ≠ 0) :
    AtBack c (some r) (inverseU c p q d) (inverseV c p q d) := by
  have w := residue_slope c h.slope
  have i : inverseU c p q d * r.val.1 = 1 := by
    rw [inverseU,div_mul_eq_mul_div,div_eq_iff n,one_mul,poleDen,w,mul_pow,
      mul_comm (k^2),← mul_sub,pole_abscissa c h a]
    ring
  have u : inverseUK c p q d = inverseU c p q d * k := by
    rw [inverseUK,inverseU,div_mul_eq_mul_div,w]
    ring
  refine Or.inr ⟨r,rfl,i,?_⟩
  rw [inverseV,u,backA_eq c d i,backV_eq c d i,pole_ordinate c h a]
  ring

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pole_inverse
