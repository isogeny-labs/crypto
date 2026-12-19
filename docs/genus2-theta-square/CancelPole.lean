import SurfaceStalk

/-! Cancel one local equation whenever the quotient is generically
regular along the irreducible curve. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}
variable {a : Pic c}

def alongTheta (a : Pic c) : Filter (Pic c) :=
  general (translated_theta_irreducible c a)

theorem along_le (h : z ∈ thetaAt c a) : alongTheta c a ≤ 𝓝 z := general_le _ h

theorem along_iff {P : Pic c → Prop} :
    (∀ᶠ y in alongTheta c a, P y) ↔ ∃ x ∈ thetaAt c a, ∀ᶠ y in 𝓝 x, P y :=
  general_iff _

theorem along_point {P : Pic c → Prop} (w : ∀ᶠ y in alongTheta c a, P y) :
    ∃ x ∈ thetaAt c a, P x := general_point w

theorem Equation.rat_ne (h : Equation c a z f) :
    (h.at_center c).regular.rat c ≠ 0 := by
  intro m
  obtain ⟨_,n,e⟩ := ((h.generic_ne c).and ((rat_zero c _).mp m)).exists
  exact n e

theorem Equation.support (h : Equation c a z f) :
    ∀ᶠ y in 𝓝 z, f y = 0 ↔ y ∈ thetaAt c a :=
  h.mono fun _ m =>
    ⟨fun u => Classical.byContradiction fun v => m.nonzero c v u,m.zero.self_of_nhds⟩

theorem Equation.cancel (h : Equation c a z f) (u : JRep c z s f)
    (p : ∀ᶠ y in alongTheta c a, JGood c y r) (v : JGood c z (s*r)) :
    JGood c z r := by
  have ns : s ≠ 0 := u.eq ▸ h.rat_ne c
  by_cases t : z ∈ thetaAt c a
  · obtain ⟨g,k⟩ := v
    have w : ∀ᶠ y in 𝓝 z, y ∈ thetaAt c a → g y = 0 := by
      filter_upwards [k.near c] with y j hy
      by_contra n
      have gen := (j.regular.ne c n).filter_mono (along_le c hy)
      obtain ⟨x,hx,m,b,d,l,q⟩ := along_point c
        (gen.and (p.and (((k.near c).and ((u.near c).and (h.support c))).filter_mono
          (along_le c t))))
      exact m ((d.agree c (l.mul c (b.rep c))).trans (by rw [q.mpr hx,zero_mul]))
    obtain ⟨b,hb,e⟩ := (h.at_center c).divide g k.regular w
    have eq := (k.iff_eq c (u.mul c (hb.rep c))).mpr (e.filter_mono (gen_le c z))
    exact ⟨b,⟨hb,(mul_left_cancel₀ ns eq).symm⟩⟩
  have m := u.unit c ((h.at_center c).nonzero c t)
  simpa only [inv_mul_cancel_left₀ ns] using m.2.2.mul c v

theorem Equation.cancel_power (h : Equation c a z f) (u : JRep c z s f)
    (p : ∀ᶠ y in alongTheta c a, JGood c y r) (n : ℕ) (v : JGood c z (s^n*r)) :
    JGood c z r := by
  by_cases t : z ∈ thetaAt c a
  · induction n with
    | zero => simpa only [pow_zero,one_mul] using v
    | succ n ih =>
      rw [pow_succ',mul_assoc] at v
      exact ih (h.cancel c u ((((u.good c).near c).filter_mono (along_le c t)).and p
        |>.mono fun _ e => (e.1.pow c n).mul c e.2) v)
  have m := (u.pow c n).unit c (pow_ne_zero n ((h.at_center c).nonzero c t))
  simpa only [inv_mul_cancel_left₀ m.1] using m.2.2.mul c v

end ThetaSquare.Quintic
