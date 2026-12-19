import ChartField

/-! The ideal of denominators detects regularity in a chart. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}

def denominators (b : Pic c) (r : Mer c) : Ideal (datumRing c) where
  carrier := {a | ∃ p, embedAt c b a * r = embedAt c b p}
  zero_mem' := ⟨0,by rw [map_zero,zero_mul]⟩
  add_mem' := by
    rintro a u ⟨p,h⟩ ⟨q,k⟩
    exact ⟨p+q,by rw [map_add,add_mul,h,k,map_add]⟩
  smul_mem' := by
    rintro t a ⟨p,h⟩
    exact ⟨t*p,by rw [smul_eq_mul,map_mul,mul_assoc,h,map_mul]⟩

theorem good_iff_clear (b : Pic c) (d : Datum c) (r : Mer c) :
    JGood c (chart c b d) r ↔ ∃ a ∈ denominators c b r, a.val d ≠ 0 := by
  constructor
  · intro h
    obtain ⟨a,p,n,e⟩ := chart_denominator c h
    exact ⟨a,⟨p,e⟩,n⟩
  rintro ⟨a,⟨p,e⟩,n⟩
  exact chart_good c n e

theorem clear_power (b : Pic c) (r : Mer c) (a : datumRing c)
    (h : ∀ d, a.val d ≠ 0 → JGood c (chart c b d) r) :
    ∃ n : ℕ, ∃ p : datumRing c, embedAt c b a ^ n * r = embedAt c b p := by
  obtain ⟨n,p,t⟩ := datum_power c (denominators c b r) a (by
    intro d e
    by_contra j
    obtain ⟨u,m,g⟩ := (good_iff_clear c b d r).mp (h d j)
    exact g (e u m))
  rw [map_pow] at t
  exact ⟨n,p,t⟩

theorem local_power {z : Pic c} (h : JGood c z s)
    (w : ∀ᶠ y in 𝓝 z, JUnit c y s → JGood c y r) :
    ∃ n : ℕ, JGood c z (s^n * r) := by
  obtain ⟨b,d,rfl⟩ := all_charts c z
  obtain ⟨a,p,n,e⟩ := chart_denominator c h
  have t := (h.near c).and w
  rw [chart_near] at t
  obtain ⟨u,hu,m,v⟩ := t
  let q : datumRing c := ⟨u,hu⟩
  obtain ⟨k,l,j⟩ := clear_power c b r (q*p) (by
    intro x g
    have nq : u x ≠ 0 := left_ne_zero_of_mul g
    have np : p.val x ≠ 0 := right_ne_zero_of_mul g
    obtain ⟨hx,vx⟩ := v x nq
    apply vx
    have ra := rep_embed c b x a
    have rp := rep_embed c b x p
    have rs := JGood.rep c hx
    have re := ra.mul c rs
    rw [e] at re
    have w := re.agree c rp
    rw [inCoords_chart,inCoords_chart] at w
    exact rs.unit c (right_ne_zero_of_mul (w.trans_ne np)))
  have unit := ((unit_embed c b d q).mpr m).mul c ((unit_embed c b d a).mpr n)
  have g := (rep_embed c b d l).good c
  rw [← j,map_mul,← e,← mul_assoc,mul_pow,mul_assoc] at g
  refine ⟨k,?_⟩
  simpa only [inv_pow,inv_mul_cancel_left₀ (pow_ne_zero k unit.1)] using
    (unit.2.2.pow c k).mul c g

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.local_power
