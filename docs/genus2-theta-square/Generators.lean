import Reciprocal

/-! Polynomial normal form at infinity, with no choice of branch point. -/
noncomputable section
open Polynomial QuadraticAlgebra WithZero
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev ground : K →+* FF c := ((inc c).comp (i c)).comp C
abbrev readU : K[X] →+* FF c := eval₂RingHom (ground c) (recip c)

theorem ground_mem (a : K) : ground c a ∈ second c := by
  have h := scaled_of_degree c (i c (C a)) 0 (by simp [i,norm_algebraMap])
  rw [pow_zero,mul_one] at h
  exact h

theorem readU_C (a : K) : readU c (C a) = ground c a := eval₂_C _ _
theorem readU_X : readU c X = recip c := eval₂_X _ _

theorem polynomial_mem (a : K[X]) : readU c a ∈ second c := by
  induction a using Polynomial.induction_on' with
  | add p q hp hq => rw [map_add]; exact (second c).add_mem hp hq
  | monomial n b =>
    rw [← C_mul_X_pow_eq_monomial,map_mul,map_pow,readU_X,readU_C]
    exact (second c).mul_mem (ground_mem c b) ((second c).pow_mem (recip_mem c) n)

theorem reflect_scaled (a : K[X]) (n : ℕ) (h : a.natDegree ≤ n) :
    inc c (i c a) * recip c ^ n = readU c (reflect n a) := by
  let _ := invertibleOfNonzero (xcoord_ne c)
  have e := eval₂_reflect_mul_pow (ground c) (xcoord c) n a h
  rw [invOf_eq_inv] at e
  have w : eval₂RingHom (ground c) (xcoord c) = (inc c).comp (i c) := by
    ext t
    · exact eval₂_C _ _
    · exact eval₂_X _ _
  change readU c (reflect n a) * xcoord c^n = eval₂RingHom (ground c) (xcoord c) a at e
  rw [w] at e
  change _ = inc c (i c a) at e
  rw [← e,recip,inv_pow,mul_inv_cancel_right₀ (pow_ne_zero _ (xcoord_ne c))]

theorem decompose (a : R c) : a = i c a.re + i c a.im * Y c := by
  ext <;> simp [i,Y]

theorem generated (f : FF c) (hf : f ∈ second c) :
    ∃ a b : K[X], f = readU c a + readU c b * ordinate c := by
  obtain ⟨n,r,rfl⟩ := (second_iff c f).mp hf |>.1
  rw [scaled,pole_comparison] at hf
  have h : r.re.natDegree ≤ n := by
    rcases hf.1 with e | e
    · simp [e]
    · omega
  refine ⟨reflect n r.re,?_⟩
  rw [← reflect_scaled c _ _ h,decompose c r,map_add,map_mul,add_mul]
  by_cases hb : r.im = 0
  · exact ⟨0,by simp [hb]⟩
  have k := hf.2.resolve_left hb
  have b : r.im.natDegree ≤ n-3 := by omega
  refine ⟨reflect (n-3) r.im,?_⟩
  rw [← reflect_scaled c _ _ b,ordinate,mul_mul_mul_comm (inc c (i c r.im))
    (recip c^(n-3)) (inc c (Y c)),← pow_add,Nat.sub_add_cancel (show 3 ≤ n by omega),← decompose c r]

theorem reciprocal_eqn : ordinate c ^ 2 = readU c (reflect 6 c.f) := by
  have t : Y c ^ 2 = i c c.f := by
    rw [pow_two]
    ext <;> simp [Y,i]
  rw [← reflect_scaled c c.f 6 (by rw [c.quintic]; decide),ordinate,
    mul_pow,← map_pow,t,← pow_mul]

def scalarChart : K →+* second c := (ground c).codRestrict _ (ground_mem c)
def polyChart : K[X] →+* second c := (readU c).codRestrict _ (polynomial_mem c)

theorem normalForm (f : second c) :
    ∃ a b : K[X], f = polyChart c a + polyChart c b * vChart c := by
  obtain ⟨a,b,h⟩ := generated c f f.property
  exact ⟨a,b,Subtype.ext h⟩

theorem chart_square : vChart c ^ 2 = polyChart c (reflect 6 c.f) :=
  Subtype.ext (reciprocal_eqn c)

theorem polyChart_X : polyChart c X = uChart c := Subtype.ext (readU_X c)
theorem polyChart_C (a : K) : polyChart c (C a) = scalarChart c a :=
  Subtype.ext (readU_C c a)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.normalForm
#print axioms ThetaSquare.Quintic.chart_square
