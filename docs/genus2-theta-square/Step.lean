import Slope

/-! Polynomial identities for a change of chart by one curve point. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def stem (p : Aff c) := C c.f.leadingCoeff * (X - C p.val.1)

def joinPoly (d : Datum c) (k : K) := d.v + C k * d.a

def cutPoly (d : Datum c) (k : K) :=
  d.w c - (C (2*k) * d.v + C (k^2) * d.a)

structure Step (d : Datum c) (p : Aff c) (k : K) (e : Datum c) : Prop where
  slope : Slope c d p k
  cut : cutPoly c d k = stem c p * e.a
  line : e.v = C k * (e.a - d.a) - d.v

theorem join_factor (d : Datum c) (k : K) :
    c.f - joinPoly c d k ^ 2 = d.a * cutPoly c d k := by
  unfold joinPoly cutPoly
  rw [map_mul,map_ofNat,map_pow]
  linear_combination d.factor c

theorem cut_degree (d : Datum c) (k : K) :
    (cutPoly c d k).natDegree = 3 ∧ (cutPoly c d k).leadingCoeff = c.f.leadingCoeff := by
  have m := d.small
  have n := d.two
  obtain ⟨t,r⟩ := Datum.cubic c d
  have e : (C (2*k) * d.v + C (k^2) * d.a).natDegree < (d.w c).natDegree :=
    lt_of_le_of_lt (natDegree_add_le _ _) (max_lt
      (lt_of_le_of_lt (natDegree_C_mul_le _ _) (by omega))
      (lt_of_le_of_lt (natDegree_C_mul_le _ _) (by omega)))
  have h : d.w c ≠ 0 := by intro f; simp [f] at t
  refine ⟨(natDegree_sub_eq_left_of_natDegree_lt e).trans t,
    (leadingCoeff_sub_of_degree_lt ?_).trans r⟩
  exact degree_le_natDegree.trans_lt (by rw [degree_eq_natDegree h]; exact_mod_cast e)

theorem cut_at {d : Datum c} {p : Aff c} {k : K} (s : Slope c d p k) :
    (cutPoly c d k).eval p.val.1 = 0 := by
  simp only [cutPoly,eval_sub,eval_add,eval_mul,eval_C]
  linear_combination -s.2 - k * s.1

theorem step_exists {d : Datum c} {p : Aff c} {k : K} (s : Slope c d p k) :
    ∃ e, Step c d p k e := by
  obtain ⟨n,l⟩ := cut_degree c d k
  obtain ⟨b,hb,nb,e⟩ := remove_linear c _ n l _ (cut_at c s)
  let v := C k * (b - d.a) - d.v
  have hv : v.natDegree ≤ 1 := (natDegree_sub_le _ _).trans (max_le
    ((natDegree_C_mul_le _ _).trans (diff_small hb d.monic nb d.two)) d.small)
  have f := join_factor c d k
  rw [e] at f
  change c.f - joinPoly c d k ^ 2 = d.a * (stem c p * b) at f
  have dv : b ∣ v^2 - c.f := by
    refine ⟨C k ^ 2 * b - 2*C k * joinPoly c d k - d.a*stem c p,?_⟩
    unfold v joinPoly at *
    linear_combination -f
  exact ⟨⟨b,v,hb,nb,hv,dv⟩,s,e,rfl⟩

theorem Step.join {d e : Datum c} {p : Aff c} {k : K} (s : Step c d p k e) :
    c.f - joinPoly c d k ^ 2 = d.a * (stem c p * e.a) :=
  (join_factor c d k).trans (congrArg (d.a * ·) s.cut)

end ThetaSquare.Quintic
