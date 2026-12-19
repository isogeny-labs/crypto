import GenericOpen

/-! Translation, reflection and invertible transition functions of the reduced ideal. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

def thetaAt (a : Pic c) : Set (Pic c) := (fun z => z+a) ⁻¹' thetaSet c

omit [IsAlgClosed K] in
@[simp] theorem thetaAt_zero : thetaAt c 0 = thetaSet c := by
  ext z
  change z + 0 ∈ thetaSet c ↔ _
  rw [add_zero]

theorem closed_thetaAt (a : Pic c) : IsClosed (thetaAt c a) :=
  (theta_closed c).preimage (translation_continuous c a)

def reflectJ : Pic c ≃ₜ Pic c where
  toFun z := -z
  invFun z := -z
  left_inv := neg_neg
  right_inv := neg_neg
  continuous_toFun := by
    apply continuous_jac
    intro b
    apply continuous_iff_continuousAt.mpr
    intro d
    rw [ContinuousAt,zariski_nhds]
    exact ((chart_regular c b d).neg c).tendsto c
  continuous_invFun := by
    apply continuous_jac
    intro b
    apply continuous_iff_continuousAt.mpr
    intro d
    rw [ContinuousAt,zariski_nhds]
    exact ((chart_regular c b d).neg c).tendsto c

structure BiRegular (t : Pic c ≃ₜ Pic c) : Prop where
  forward : ∀ {z f}, JLoc c (t z) f → JLoc c z (f ∘ t)
  backward : ∀ {z f}, JLoc c (t.symm z) f → JLoc c z (f ∘ t.symm)

theorem move_regular (a : Pic c) : BiRegular c (moveBy c a) :=
  ⟨fun h => JLoc.translate c a h,fun h => JLoc.translate c (-a) h⟩

theorem reflect_regular : BiRegular c (reflectJ c) :=
  ⟨fun h => JLoc.inversion c h,fun h => JLoc.inversion c h⟩

theorem reflect_theta : reflectJ c ⁻¹' thetaSet c = thetaSet c := by
  ext z
  change -z ∈ thetaSet c ↔ z ∈ thetaSet c
  apply not_iff_not.mp
  exact out_neg c z

variable {z a : Pic c} {e f : Pic c → K}

theorem LocalEq.pull {S : Set (Pic c)} {t : Pic c ≃ₜ Pic c} (r : BiRegular c t)
    (h : LocalEq c S (t z) e) : LocalEq c (t ⁻¹' S) z (e ∘ t) := by
  refine ⟨r.forward h.regular,(t.continuous.continuousAt.tendsto.eventually h.zero),?_⟩
  intro g hg v
  have u : JLoc c (t z) (g ∘ t.symm) := r.backward (by rwa [t.symm_apply_apply])
  have w : ∀ᶠ y in 𝓝 (t z), y ∈ S → (g ∘ t.symm) y = 0 := by
    have j := t.symm.continuous.continuousAt (x := t z)
    rw [ContinuousAt,t.symm_apply_apply] at j
    exact (j.eventually v).mono fun y hy m => hy (by simpa using m)
  obtain ⟨k,hk,d⟩ := h.divide _ u w
  refine ⟨_,r.forward hk,?_⟩
  exact (t.continuous.continuousAt.tendsto.eventually d).mono fun y hy => by simpa using hy

theorem LocalEq.shift (h : LocalEq c (thetaSet c) (z+a) e) :
    LocalEq c (thetaAt c a) z (fun y => e (y+a)) :=
  LocalEq.pull c (move_regular c a) (z := z) h

theorem LocalEq.nonzero (h : LocalEq c (thetaAt c a) z e) (w : z ∉ thetaAt c a) :
    e z ≠ 0 := by
  obtain ⟨f,_,d⟩ := h.divide _ (jConst c z 1)
    (((closed_thetaAt c a).isOpen_compl.eventually_mem w).mono fun _ m n => (m n).elim)
  intro j
  exact one_ne_zero (d.self_of_nhds.trans (by rw [j,zero_mul]))

def Equation (a z : Pic c) (e : Pic c → K) : Prop :=
  ∀ᶠ y in 𝓝 z, LocalEq c (thetaAt c a) y e

theorem Equation.at_center (h : Equation c a z e) : LocalEq c (thetaAt c a) z e :=
  h.self_of_nhds

theorem Equation.near (h : Equation c a z e) : ∀ᶠ y in 𝓝 z, Equation c a y e :=
  eventually_eventually_nhds.mpr h

theorem equation_exists (a z : Pic c) : ∃ e, Equation c a z e := by
  obtain ⟨e,w⟩ := theta_eqn c (z+a)
  exact ⟨_,(((translation_continuous c a).continuousAt (x := z)).tendsto.eventually w).mono
    fun _ h => h.shift c⟩

theorem Equation.generic_ne (h : Equation c a z e) :
    ∀ᶠ y in generalJ c, e y ≠ 0 :=
  ((h.filter_mono (gen_le c z)).and (gen_out c a)).mono fun _ u =>
    u.1.nonzero c u.2

theorem Equation.overlap (h : Equation c a z e) (k : LocalEq c (thetaAt c a) z f) :
    ∃ u, JLoc c z u ∧ u z ≠ 0 ∧ ∀ᶠ y in 𝓝 z, f y = e y * u y := by
  have w := h.at_center c
  obtain ⟨u,hu,p⟩ := w.divide f k.regular k.zero
  obtain ⟨v,hv,q⟩ := k.divide e w.regular w.zero
  refine ⟨u,hu,?_,p⟩
  have g : u z * v z = 1 := by
    apply (hu.mul c hv).agree c (jConst c z 1)
    filter_upwards [h.generic_ne c,(p.and q).filter_mono (gen_le c z)] with y n r
    exact mul_left_cancel₀ n (by rw [← mul_assoc,← r.1,← r.2,mul_one])
  exact left_ne_zero_of_mul (g.trans_ne one_ne_zero)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.Equation.overlap
