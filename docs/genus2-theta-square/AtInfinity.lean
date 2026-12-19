import ReciprocalSlope

noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def pivot (t : K) : K[X] := C c.f.leadingCoeff * (1 - C t * X)
def adjust (d : Datum c) (t s : K) :=
  C (squareShift c d t s) * d.a + C c.f.leadingCoeff * X * d.a - d.w c
def adjustA (d : Datum c) (t s : K) :=
  C (2*shortSlope c d t s)*d.v + C t*adjust c d t s
def adjustV (d : Datum c) (t s : K) :=
  C (2*t*squareShift c d t s)*d.v + C (shortSlope c d t s)*adjust c d t s +
    C (2*c.f.leadingCoeff*t)*X*d.v

def AtBack (z : Points c) (t s : K) : Prop :=
  (z = none ∧ t = 0 ∧ s = 0) ∨
    ∃ p : Aff c, z = some p ∧ t*p.val.1 = 1 ∧ s = t^3*p.val.2

structure BackStep (d e : Datum c) (t s : K) : Prop where
  quad : pivot c t * (e.a - d.a) = adjustA c d t s
  lin : pivot c t * (e.v - d.v) = adjustV c d t s

theorem back_step {p : Aff c} {d e : Datum c} {t s k : K}
    (h : t*p.val.1 = 1) (y : s = t^3*p.val.2)
    (u : backA c d t ≠ 0) (g : Step c d p k e) : BackStep c d e t s := by
  have i : C t * C p.val.1 = (1:K[X]) := by rw [← C_mul,h,map_one]
  have w := short_eq c h y u g.slope
  have b := shift_eq c h y u g.slope
  have a := g.cut
  simp only [cutPoly,stem,map_mul,map_ofNat,map_pow] at a
  have f : pivot c t * (e.a - d.a) = adjustA c d t s := by
    simp only [pivot,adjustA,adjust,w,b,map_mul,map_ofNat,map_pow,map_sub]
    linear_combination C t*a - C c.f.leadingCoeff*(e.a-d.a)*i
  refine ⟨f,?_⟩
  rw [g.line]
  simp only [pivot,adjustA,adjustV,w,b,map_mul,map_ofNat,map_pow,map_sub] at f ⊢
  linear_combination C k*f + 2*C c.f.leadingCoeff*d.v*i

theorem step_at_origin (d : Datum c) : BackStep c d d 0 0 := by
  constructor <;> simp [adjustA,adjustV,shortSlope]

variable [CharZero K] [IsAlgClosed K]

theorem back_translate {z : Points c} {d : Datum c} {t s : K}
    (h : AtBack c z t s) (u : backA c d t ≠ 0) :
    ∃ e, datumClass c e = datumClass c d + abel c z ∧ BackStep c d e t s := by
  rcases h with ⟨rfl,rfl,rfl⟩ | ⟨p,rfl,x,y⟩
  · exact ⟨d,(add_zero _).symm,step_at_origin c d⟩
  have v : d.a.eval p.val.1 ≠ 0 := right_ne_zero_of_mul
    (show t^2 * d.a.eval p.val.1 ≠ 0 by rwa [← backA_eq c d x])
  obtain ⟨e,g⟩ := step_exists c (slope_left c d p v)
  exact ⟨e,g.value c,back_step c x y u g⟩

end ThetaSquare.Quintic
