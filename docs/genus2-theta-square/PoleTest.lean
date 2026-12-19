import PoleComponent
import GeometricData

/-! Poles of a rational function are detected by testing its cleared
numerators at classical points. This also handles points where the
initial presentation has several vanishing denominator factors. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z : Pic c} {r s : Mer c} {S U : Set (Pic c)}

/-- Every regular numerator over a vanishing denominator vanishes. -/
def PoleTest (z : Pic c) (r : Mer c) : Prop :=
  ∀ s f g, JRep c z s f → JRep c z (s*r) g → f z = 0 → g z = 0

theorem PoleTest.cancel (t : ∀ᶠ x in 𝓝 z, PoleTest c x r)
    (h : PrimeCurve c S) (p : CurveFrame c S z s)
    (n : ℕ) (w : JGood c z (s^n*r)) : JGood c z r := by
  have m := p.ne c h
  obtain ⟨e,l,b⟩ := p
  induction n with
  | zero => simpa using w
  | succ n ih =>
    obtain ⟨g,v⟩ := w
    have u : ∀ᶠ y in 𝓝 z, y ∈ S → g y = 0 := by
      filter_upwards [t,b.near c,v.near c,l.self_of_nhds.zero] with y a i j k yS
      apply a _ _ _ (i.pow c (n+1)) j
      simp [k yS]
    obtain ⟨d,a,j⟩ := l.self_of_nhds.divide g v.regular u
    have q := v.local_eq c (b.mul c (a.rep c)) j
    rw [pow_succ',mul_assoc] at q
    apply ih
    rw [mul_left_cancel₀ m q]
    exact (a.rep c).good c

theorem PoleTest.on_curve (t : ∀ᶠ x in 𝓝 z, PoleTest c x r)
    (h : PrimeCurve c S)
    (w : ∀ᶠ x in 𝓝 z, ¬JGood c x r → x ∈ S) : JGood c z r := by
  obtain ⟨s,p⟩ := h.frame c z
  obtain ⟨f,a,b⟩ := p
  obtain ⟨n,v⟩ := local_power c (r := r) (b.good c) (by
    filter_upwards [w,b.near c,a.self_of_nhds.zero] with x m i j u
    exact Classical.byContradiction fun e => (i.unit_iff c).mp u (j (m e)))
  exact PoleTest.cancel c t h ⟨_,a,b⟩ n v

theorem pole_test (u : IsOpen U) (t : ∀ x ∈ U, PoleTest c x r) (m : z ∈ U) :
    JGood c z r := by
  have := jac_noetherian c
  by_contra a
  obtain ⟨x,⟨w,v⟩,T,i,l,h,k⟩ := local_component (good_open c r).isClosed_compl u
    ⟨z,a,m⟩
  have p : ∀ᶠ y in 𝓝 x, PoleTest c y r := (u.eventually_mem v).mono t
  apply w
  by_cases n : T.Nontrivial
  · have j : T ≠ Set.univ := by
      obtain ⟨y,b⟩ := (gen_good c r).exists
      exact fun e => i (show y ∈ T by rw [e]; exact Set.mem_univ _) b
    exact PoleTest.on_curve c p ⟨l,h,j,n⟩ k
  · have d : T.Subsingleton := Set.not_nontrivial_iff.mp n
    apply PoleTest.on_curve c p ((prime_theta c).preimage c (moveBy c (-x)))
    filter_upwards [k] with y f e
    have j : y = x := d (f e) (k.self_of_nhds w)
    change y + -x ∈ thetaSet c
    rw [j,add_neg_cancel]
    exact ⟨none,rfl⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pole_test
