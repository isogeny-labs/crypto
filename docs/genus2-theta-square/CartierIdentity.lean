import FourOrders

/-! The rational certificate in every local ring, including points on more
than one of the four theta translates. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z a b u v : Pic c} {r A B U V : Mer c}

theorem pole_balance (h : SimplePole c a r) (za : z ∈ thetaAt c a)
    (ab : a ≠ b) (au : a ≠ u) (av : a ≠ v)
    (ha : ThetaFrame c a z A) (hb : ThetaFrame c b z B)
    (hu : ThetaFrame c u z U) (hv : ThetaFrame c v z V) :
    ∀ᶠ y in alongTheta c a, JUnit c y (r * (A*B) / (U*V)) := by
  have g := along_le c za
  filter_upwards [h.test c,(ha.near c).filter_mono g,(hb.near c).filter_mono g,
    (hu.near c).filter_mono g,(hv.near c).filter_mono g,avoid_other c ab,avoid_other c au,
    avoid_other c av] with y t i j m n x w l
  rw [← mul_assoc]
  exact ((t _ i).mul c (j.unit c x)).div c ((m.unit c w).mul c (n.unit c l))

theorem zero_balance (h : SimplePole c u r⁻¹) (zu : z ∈ thetaAt c u)
    (uv : u ≠ v) (ua : u ≠ a) (ub : u ≠ b)
    (ha : ThetaFrame c a z A) (hb : ThetaFrame c b z B)
    (hu : ThetaFrame c u z U) (hv : ThetaFrame c v z V) :
    ∀ᶠ y in alongTheta c u, JUnit c y (r * (A*B) / (U*V)) := by
  have g := along_le c zu
  filter_upwards [h.test c,(ha.near c).filter_mono g,(hb.near c).filter_mono g,
    (hu.near c).filter_mono g,(hv.near c).filter_mono g,avoid_other c uv,avoid_other c ua,
    avoid_other c ub] with y t i j m n l w x
  have d := (t _ m).inv c
  rw [inv_mul_eq_div,inv_div] at d
  have e := (d.mul c ((i.unit c w).mul c (j.unit c x))).div c (n.unit c l)
  rwa [div_mul_eq_mul_div,div_div] at e

theorem four_frame {p q : Aff c} (n : p.val.1 ≠ q.val.1)
    (o : p.val.2 ≠ 0) (w : q.val.2 ≠ 0)
    (ha : ThetaFrame c (addr c p) z A) (hb : ThetaFrame c (addr c q) z B)
    (hu : ThetaFrame c 0 z U) (hv : ThetaFrame c (addr c p + addr c q) z V) :
    JUnit c z (difference c p q * (A*B) / (U*V)) := by
  have x : addr c p ≠ 0 := finite_ne c p
  have y : addr c q ≠ 0 := finite_ne c q
  have s : addr c p + addr c q ≠ addr c p := add_ne_left.mpr y
  have t : addr c p + addr c q ≠ addr c q := add_ne_right.mpr x
  have d := distinct_addresses c n
  have h := sum_ne c n
  apply unit_extend c [addr c p,addr c q,0,addr c p + addr c q]
  · exact div_ne_zero (mul_ne_zero (difference_ne c n) (mul_ne_zero (ha.ne c) (hb.ne c)))
      (mul_ne_zero (hu.ne c) (hv.ne c))
  · filter_upwards [ha.near c,hb.near c,hu.near c,hv.near c] with l a b f g j
    simp only [List.forall_mem_cons,List.not_mem_nil,false_implies,implies_true,and_true] at j
    obtain ⟨i,k,m,r⟩ := j
    have j0 : Outside c l := by rwa [thetaAt_zero] at m
    exact ((difference_unit c n j0 i k r).mul c ((a.unit c i).mul c (b.unit c k))).div c
      ((f.unit c m).mul c (g.unit c r))
  intro a j z'
  simp only [List.mem_cons,List.not_mem_nil,or_false] at j
  rcases j with rfl|rfl|rfl|rfl
  · exact pole_balance c (first_pole c n o) z' d x s.symm ha hb hu hv
  · rw [mul_comm A B]
    exact pole_balance c (second_pole c n w) z' d.symm y t.symm hb ha hu hv
  · exact zero_balance c (first_zero c n o) z' h.symm x.symm y.symm ha hb hu hv
  · rw [mul_comm U V]
    exact zero_balance c (second_zero c n w) z' h s t ha hb hv hu

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.four_frame
