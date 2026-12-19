import Extension
import RationalPull

/-! Local rational generators of the reduced ideal of each translate. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}
variable {a b : Pic c}

def ThetaFrame (a z : Pic c) (r : Mer c) : Prop := ∃ f, Equation c a z f ∧ JRep c z r f

theorem frame_exists (a z : Pic c) : ∃ r, ThetaFrame c a z r := by
  obtain ⟨e,h⟩ := equation_exists c a z
  exact ⟨_,e,h,(h.at_center c).regular.rep c⟩

theorem ThetaFrame.ne (h : ThetaFrame c a z r) : r ≠ 0 := by
  obtain ⟨e,k,u⟩ := h
  exact u.eq ▸ k.rat_ne c

theorem ThetaFrame.good (h : ThetaFrame c a z r) : JGood c z r := by
  obtain ⟨e,_,u⟩ := h
  exact u.good c

theorem ThetaFrame.unit (h : ThetaFrame c a z r) (n : z ∉ thetaAt c a) : JUnit c z r := by
  obtain ⟨e,k,u⟩ := h
  exact u.unit c ((k.at_center c).nonzero c n)

theorem ThetaFrame.near (h : ThetaFrame c a z r) : ∀ᶠ y in 𝓝 z, ThetaFrame c a y r := by
  obtain ⟨e,k,u⟩ := h
  exact ((k.near c).and (u.near c)).mono fun _ w => ⟨e,w⟩

theorem ThetaFrame.overlap (h : ThetaFrame c a z r) (k : ThetaFrame c a z s) :
    JUnit c z (s/r) := by
  have n := h.ne c
  obtain ⟨e,w,u⟩ := h
  obtain ⟨f,v,t⟩ := k
  obtain ⟨g,j,m,p⟩ := w.overlap c (v.at_center c)
  have eq := t.local_eq c (u.mul c (j.rep c)) p
  rw [eq,mul_div_cancel_left₀ _ n]
  exact (j.rep c).unit c m

theorem theta_pre_shift (x a : Pic c) :
    moveBy c x ⁻¹' thetaAt c a = thetaAt c (x+a) := by
  ext z
  change z+x+a ∈ thetaSet c ↔ z+(x+a) ∈ thetaSet c
  rw [add_assoc]

theorem ThetaFrame.shift (x : Pic c) (h : ThetaFrame c a (z+x) r) :
    ThetaFrame c (x+a) z (slide c x r) := by
  obtain ⟨f,k,u⟩ := h
  refine ⟨_,?_,u.slide c x⟩
  have v := ((translation_continuous c x).continuousAt (x := z)).tendsto.eventually k
  refine v.mono fun y hy => ?_
  rw [← theta_pre_shift]
  exact LocalEq.pull c (move_regular c x) (z := y) hy

theorem ThetaFrame.reflect (h : ThetaFrame c 0 (reflectJ c z) r) :
    ThetaFrame c 0 z ((reflect_regular c).pull c r) := by
  obtain ⟨f,k,u⟩ := h
  refine ⟨_,?_,u.pull c (reflect_regular c)⟩
  have v := ((reflectJ c).continuous.continuousAt (x := z)).tendsto.eventually k
  refine v.mono fun y hy => ?_
  have j := LocalEq.pull c (reflect_regular c) (z := y) hy
  rw [thetaAt_zero,reflect_theta] at j
  rw [thetaAt_zero]
  exact j

theorem avoid_other (n : a ≠ b) : ∀ᶠ y in alongTheta c a, y ∉ thetaAt c b := by
  have := infinite_affine c
  obtain ⟨p,w⟩ := (bad_finite c (sub_ne_zero.mpr n.symm)).exists_notMem
  have t : Outside c (b-a+addr c p) := not_not.mp w
  apply (along_iff c).mpr
  refine ⟨addr c p - a,?_,(closed_thetaAt c b).isOpen_compl.eventually_mem ?_⟩
  · change addr c p - a + a ∈ thetaSet c
    rw [sub_add_cancel]
    exact ⟨some p,rfl⟩
  change Outside c (addr c p - a + b)
  rwa [show addr c p - a + b = b-a+addr c p by abel]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.ThetaFrame.overlap
