import ThetaFrame

/-! A simple pole along a theta translate means that multiplication by
one reduced equation gives a unit at a general point of the curve. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}
variable {a b : Pic c}

def SimplePole (a : Pic c) (r : Mer c) : Prop :=
  ∃ z ∈ thetaAt c a, ∃ s, ThetaFrame c a z s ∧ JUnit c z (r*s)

theorem SimplePole.test (h : SimplePole c a r) :
    ∀ᶠ y in alongTheta c a, ∀ s, ThetaFrame c a y s → JUnit c y (r*s) := by
  obtain ⟨z,m,t,j,k⟩ := h
  refine (along_iff c).mpr ⟨z,m,?_⟩
  filter_upwards [j.near c,k.near c] with y e u s v
  have w := u.mul c (e.overlap c v)
  rwa [mul_assoc,mul_div_cancel₀ _ (e.ne c)] at w

theorem SimplePole.shift (x : Pic c) (h : SimplePole c a r) :
    SimplePole c (x+a) (slide c x r) := by
  obtain ⟨z,m,t,j,k⟩ := h
  refine ⟨z-x,?_,_,ThetaFrame.shift c x (r := t) (by rwa [sub_add_cancel]),?_⟩
  · rw [← theta_pre_shift]
    change z-x+x ∈ thetaAt c a
    rwa [sub_add_cancel]
  rw [← map_mul]
  exact JUnit.slide c x (by rwa [sub_add_cancel])

theorem SimplePole.scale {k : K} (n : k ≠ 0) (h : SimplePole c a r) :
    SimplePole c a (r / constantJ c k) := by
  obtain ⟨z,m,t,j,u⟩ := h
  exact ⟨z,m,t,j,by rw [div_mul_eq_mul_div]; exact u.div c ((rep_const c z k).unit c n)⟩

theorem SimplePole.neg (h : SimplePole c a r) : SimplePole c a (-r) := by
  simpa only [map_neg,map_one,div_neg,div_one] using h.scale c (neg_ne_zero.mpr one_ne_zero)

theorem SimplePole.opposite {k : K} (e : r*s = constantJ c k) (n : k ≠ 0)
    (h : SimplePole c a s) : SimplePole c a r⁻¹ := by
  have p := (map_ne_zero_iff _ (constantJ c).injective).mpr n
  have g : r⁻¹ = s / constantJ c k := by
    apply inv_eq_of_mul_eq_one_right
    rw [← mul_div_assoc,e,div_self p]
  rw [g]
  exact h.scale c n

end ThetaSquare.Quintic
