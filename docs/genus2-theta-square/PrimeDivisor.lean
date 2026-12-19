import PrimeCurve

/-! Effective Cartier data and classes for irreducible curve supports,
with pullback along every biregular change of coordinates. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {S : Set (Pic c)} {z : Pic c} {r s : Mer c}

def CurveFrame (S : Set (Pic c)) (z : Pic c) (r : Mer c) : Prop :=
  ∃ e, (∀ᶠ y in 𝓝 z, LocalEq c S y e) ∧ JRep c z r e

theorem PrimeCurve.frame (h : PrimeCurve c S) (z : Pic c) : ∃ r, CurveFrame c S z r := by
  obtain ⟨e,k⟩ := h.equation c z
  exact ⟨_,e,k,k.self_of_nhds.regular.rep c⟩

theorem CurveFrame.near (h : CurveFrame c S z r) :
    ∀ᶠ y in 𝓝 z, CurveFrame c S y r := by
  obtain ⟨e,k,u⟩ := h
  exact ((eventually_eventually_nhds.mpr k).and (u.near c)).mono fun _ g => ⟨e,g⟩

theorem CurveFrame.ne (h : CurveFrame c S z r) (a : PrimeCurve c S) : r ≠ 0 := by
  obtain ⟨x,hx⟩ := Set.nonempty_compl.mpr a.proper
  obtain ⟨e,k,u⟩ := h
  have m : ∀ᶠ y in generalJ c, y ∉ S :=
    (a.closed.isOpen_compl.eventually_mem hx).filter_mono (gen_le c x)
  obtain ⟨y,⟨v,b⟩,n⟩ := (((k.and (u.near c)).filter_mono (gen_le c z)).and m).exists
  obtain ⟨_,_,d⟩ := v.divide _ (jConst c y 1)
    ((a.closed.isOpen_compl.eventually_mem n).mono fun _ j g => (j g).elim)
  exact b.ne c fun t => one_ne_zero (d.self_of_nhds.trans (by rw [t,zero_mul]))

theorem CurveFrame.ratio (h : CurveFrame c S z r) (g : CurveFrame c S z s)
    (n : r ≠ 0) : JGood c z (s/r) := by
  obtain ⟨e,k,u⟩ := h
  obtain ⟨f,w,t⟩ := g
  obtain ⟨b,i,j⟩ := k.self_of_nhds.divide f t.regular w.self_of_nhds.zero
  rw [t.local_eq c (u.mul c (i.rep c)) j,mul_div_cancel_left₀ _ n]
  exact (i.rep c).good c

theorem CurveFrame.overlap (h : CurveFrame c S z r) (g : CurveFrame c S z s)
    (a : PrimeCurve c S) : JUnit c z (r/s) :=
  ⟨div_ne_zero (h.ne c a) (g.ne c a),g.ratio c h (g.ne c a),by
    rw [inv_div]; exact h.ratio c g (h.ne c a)⟩

theorem CurveFrame.pull {t : Pic c ≃ₜ Pic c} (b : BiRegular c t)
    (h : CurveFrame c S (t z) r) : CurveFrame c (t ⁻¹' S) z (b.pull c r) := by
  obtain ⟨e,k,u⟩ := h
  exact ⟨e ∘ t,(t.continuous.continuousAt.tendsto.eventually k).mono
    fun _ a => a.pull c b,JRep.pull c b u⟩

def PrimeCurve.divisor (h : PrimeCurve c S) : Cartier c :=
  ⟨fun z => Units.mk0 (h.frame c z).choose ((h.frame c z).choose_spec.ne c h),
    fun z => ((h.frame c z).choose_spec.near c).mono fun y k =>
      k.overlap c (h.frame c y).choose_spec h⟩

theorem PrimeCurve.by_frames (h : PrimeCurve c S) (D : Cartier c)
    (e : ∀ z, CurveFrame c S z (localFactor c D z)) :
    divisorClass c D = divisorClass c (h.divisor c) := by
  refine (divisor_eq_iff c D _).mpr ⟨1,one_ne_zero,fun z => ?_⟩
  rw [one_mul]
  exact (e z).overlap c (h.frame c z).choose_spec h

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.PrimeCurve.divisor
#print axioms ThetaSquare.Quintic.PrimeCurve.by_frames
