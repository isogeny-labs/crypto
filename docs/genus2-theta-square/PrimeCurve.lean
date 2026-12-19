import PrimeCut
import TranslatedTheta

/-! Every irreducible curve on the surface has a reduced local equation. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

structure PrimeCurve (S : Set (Pic c)) : Prop where
  closed : IsClosed S
  irreducible : IsIrreducible S
  proper : S ≠ Set.univ
  positive : S.Nontrivial

variable {S : Set (Pic c)} {b : Pic c} {d : Datum c}

theorem PrimeCurve.second (h : PrimeCurve c S) (m : chart c b d ∈ S) :
    ∃ u, chart c b u ∈ S ∧ u ≠ d := by
  have := closed_points c
  obtain ⟨y,k,n⟩ := h.positive.exists_ne (chart c b d)
  obtain ⟨_,t,⟨v,rfl⟩,j⟩ := h.irreducible.2 _ _ (chart_open c b).isOpen_range
    (isClosed_singleton (x := chart c b d)).isOpen_compl ⟨_,m,d,rfl⟩ ⟨y,k,n⟩
  exact ⟨v,t,fun e => j (congrArg _ e)⟩

theorem PrimeCurve.chart_proper (h : PrimeCurve c S) (m : chart c b d ∈ S) :
    ∃ f : datumRing c, f.val d = 0 ∧ f ∉ vanish (datumRing c) (chart c b ⁻¹' S) := by
  obtain ⟨u,k,n⟩ := h.second c m
  obtain ⟨i,j⟩ := Function.ne_iff.mp (fun e => n (encode_inj c e))
  let f : datumRing c := ⟨_,(datumRing c).sub_mem
    (coord_mem (fun a z => encode c z a) i) ((datumRing c).algebraMap_mem (encode c d i))⟩
  exact ⟨f,sub_self _,fun e => sub_ne_zero.mpr j (e u k)⟩

theorem PrimeCurve.local_cut (h : PrimeCurve c S) {z : Pic c} (m : z ∈ S) :
    ∃ b d, chart c b d = z ∧ ∃ f, Cuts (datumRing c) (chart c b ⁻¹' S) d f := by
  obtain ⟨p,_,_⟩ := ordinary_away c 0
  obtain ⟨q,n,v⟩ := ordinary_away c p.val.1
  obtain ⟨d,g⟩ := presents_exists c p q
    (fun e => n (show q.val.1 = (conjugate c p).val.1 by rw [e]))
  let b := datumClass c d - z
  have r : chart c b d = z := sub_sub_cancel _ _
  have u : chart c b d ∈ S := r.symm ▸ m
  have := datum_noetherian c
  exact ⟨b,d,r,Parameters.curve_cut
    (e := ⟨_,root_mem c q.val.1⟩) (t := ⟨_,other_mem c p⟩)
    (pair_parameters c g n.symm v) ((g.swap c).root c) (other_zero c g) u
    (vanish_prime _ (h.irreducible.preimage (chart_open c b) ⟨_,u,d,rfl⟩))
    (h.chart_proper c u)⟩

theorem PrimeCurve.equation (h : PrimeCurve c S) (z : Pic c) :
    ∃ e, ∀ᶠ y in 𝓝 z, LocalEq c S y e := by
  by_cases v : z ∈ S
  · obtain ⟨b,d,rfl,e,k⟩ := h.local_cut c v
    refine ⟨inCoords c b e,?_⟩
    rw [chart_near]
    exact k.near.mono fun _ j => cuts_equation c j
  refine ⟨fun _ => 1,?_⟩
  have w : ∀ᶠ y in 𝓝 z, y ∉ S := h.closed.isOpen_compl.mem_nhds v
  exact (eventually_eventually_nhds.mpr w).mono fun y a =>
    ⟨jConst c y 1,a.mono fun _ g t => (g t).elim,
      fun f hf _ => ⟨f,hf,Eventually.of_forall fun u => (one_mul (f u)).symm⟩⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.PrimeCurve.equation
