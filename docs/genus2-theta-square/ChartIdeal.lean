import LocalParameters

/-! The prime of theta in an arbitrary translated chart. -/
noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

def chartTheta (b : Pic c) : Set (Datum c) := chart c b ⁻¹' thetaSet c

variable {b : Pic c} {d : Datum c}

theorem chartTheta_prime (h : d ∈ chartTheta c b) :
    (vanish (datumRing c) (chartTheta c b)).IsPrime :=
  vanish_prime _ ((theta_irreducible c).preimage (chart_open c b) ⟨_,h,d,rfl⟩)

theorem theta_second (h : d ∈ chartTheta c b) : ∃ u ∈ chartTheta c b, u ≠ d := by
  have := infinite_affine c
  have ne : b ≠ 0 := by
    intro e
    apply outside_datum c d
    change chart c b d ∈ thetaSet c at h
    rwa [chart,e,sub_zero] at h
  have v := (Set.finite_singleton (chart c b d)).preimage (addr_inj c).injOn
  obtain ⟨p,hp⟩ := ((bad_finite c ne).union v).exists_notMem
  have hx : Outside c (addr c p + b) := by
    rw [add_comm]
    exact by_contra fun e => hp (.inl e)
  obtain ⟨u,hu⟩ := Set.mem_range.mp (show addr c p ∈ Set.range (chart c b) by
    rw [chart_image]; exact hx)
  exact ⟨u,show chart c b u ∈ thetaSet c from ⟨some p,hu.symm⟩,
    fun e => hp (.inr (hu.symm.trans (congrArg _ e)))⟩

theorem chartTheta_proper (h : d ∈ chartTheta c b) :
    ∃ f : datumRing c, f.val d = 0 ∧ f ∉ vanish (datumRing c) (chartTheta c b) := by
  obtain ⟨u,m,ne⟩ := theta_second c h
  obtain ⟨i,k⟩ := Function.ne_iff.mp (fun e => ne (encode_inj c e))
  let f : datumRing c := ⟨_,(datumRing c).sub_mem
    (coord_mem (fun j w => encode c w j) i) ((datumRing c).algebraMap_mem (encode c d i))⟩
  exact ⟨f,sub_self _,fun e => sub_ne_zero.mpr k (e u m)⟩

theorem chart_cut {u v : Datum c → K} (h : d ∈ chartTheta c b)
    (a : u ∈ datumRing c) (k : v ∈ datumRing c)
    (w : Parameters (datumRing c) d u v)
    (z : ∀ m ∈ chartTheta c b, u m = 0) (g : v d = 0) :
    Cuts (datumRing c) (chartTheta c b) d u := by
  have := datum_noetherian c
  exact Parameters.principal (e := ⟨u,a⟩) (t := ⟨v,k⟩) w h
    (chartTheta_prime c h) (chartTheta_proper c h) z g

omit [CharZero K] in
theorem ordinary_away (a : K) : ∃ p : Aff c, p.val.1 ≠ a ∧ p.val.2 ≠ 0 := by
  obtain ⟨x,hx⟩ := ((finite_setOfPred_isRoot (nonzero c)).insert a).exists_notMem
  obtain ⟨p,rfl⟩ := affine_at c x
  refine ⟨p,fun e => hx (.inl e),fun e => hx (.inr ?_)⟩
  change c.f.eval p.val.1 = 0
  rw [← p.property,e]
  simp

end ThetaSquare.Quintic
