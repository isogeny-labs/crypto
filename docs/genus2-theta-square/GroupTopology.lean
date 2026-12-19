import FiniteDensity

noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem closed_points : T1Space (Pic c) := by
  constructor
  intro z
  rw [← isOpen_compl_iff,isOpen_iff_mem_nhds]
  intro w ne
  obtain ⟨b,h⟩ := move_finite c ((Set.finite_singleton w).insert z)
  have hz := h z (by simp)
  have hw := h w (by simp)
  let d := readChart c (w+b)
  let e := readChart c (z+b)
  have a : chart c b d = w := chart_read c hw
  have k : chart c b e = z := chart_read c hz
  have n : encode c d ≠ encode c e := fun m =>
    ne (show w = z by rw [← a,← k,encode_inj c m])
  obtain ⟨i,g⟩ := Function.ne_iff.mp n
  let f := fun u => encode c u i - encode c e i
  have hf : f ∈ datumRing c := (datumRing c).sub_mem (coord_mem _ i)
    ((datumRing c).algebraMap_mem _)
  rw [← a,jac_nhds,jacNear_chart]
  change ∀ᶠ u in around (datumRing c) d, chart c b u ≠ z
  apply (basic hf (show f d ≠ 0 from sub_ne_zero.mpr g)).mono
  intro u h eq
  exact h (sub_eq_zero.mpr (congrArg (fun t => encode c t i) (chart_inj c b (eq.trans k.symm))))

theorem generic_point_add {S : Set (Pic c)} (h : IsOpen S) (z : Pic c)
    {p : Aff c} (m : z + addr c p ∈ S) :
    ∀ᶠ q in cofinite, z + addr c q ∈ S := by
  have r := (regular_constant c (finiteRing c) p z).point c
    ((finite_regular c).mp (regular_id _ _))
  exact ((r.tendsto c).eventually (h.eventually_mem m)).filter_mono (affine_density c p)

theorem affine_image : IsPreirreducible (Set.range (addr c)) := by
  have := infinite_affine c
  rintro U V a b ⟨_,⟨p,rfl⟩,hp⟩ ⟨_,⟨q,rfl⟩,hq⟩
  obtain ⟨r,hr,hs⟩ := ((generic_point_add c a 0 (p := p) (by rwa [zero_add])).and
    (generic_point_add c b 0 (p := q) (by rwa [zero_add]))).exists
  rw [zero_add] at hr hs
  exact ⟨_,⟨r,rfl⟩,hr,hs⟩

theorem sum_irreducible (S T : Set (Pic c)) (a : IsPreirreducible S) (b : IsPreirreducible T) :
    IsPreirreducible {z | ∃ s ∈ S, ∃ t ∈ T, s+t=z} := by
  rintro U V hu hv ⟨_,⟨s,hs,t,ht,rfl⟩,h⟩ ⟨_,⟨u,hu',v,hv',rfl⟩,k⟩
  obtain ⟨x,hx,p,q⟩ := a _ _ (hu.preimage (translation_continuous c t))
    (hv.preimage (translation_continuous c v)) ⟨s,hs,h⟩ ⟨u,hu',k⟩
  have g : Continuous (fun z => x + z) := by
    simp_rw [add_comm x]; exact translation_continuous c x
  obtain ⟨y,hy,r,l⟩ := b _ _ (hu.preimage g) (hv.preimage g) ⟨t,ht,p⟩ ⟨v,hv',q⟩
  exact ⟨x+y,⟨x,hx,y,hy,rfl⟩,r,l⟩

theorem jac_irreducible : IrreducibleSpace (Pic c) := by
  let P := Set.range (addr c)
  let S := {z | ∃ p ∈ P, ∃ q ∈ P, p+q=z}
  have a := sum_irreducible c P P (affine_image c) (affine_image c)
  have j : ∀ z, Outside c z → z ∈ S := by
    intro z h
    obtain ⟨p,q,_,e⟩ := out_rep c h
    exact ⟨_,⟨p,rfl⟩,_,⟨q,rfl⟩,e⟩
  have e : {z | ∃ s ∈ S, ∃ t ∈ S, s+t=z} = Set.univ := by
    apply Set.eq_univ_of_forall
    intro z
    obtain ⟨b,h⟩ := move_finite c ((Set.finite_singleton z).insert 0)
    have g := h 0 (by simp)
    rw [zero_add] at g
    exact ⟨_,j _ (h z (by simp)),_,j _ (Outside.neg c g),add_neg_cancel_right _ _⟩
  exact (irreducibleSpace_def _).mpr ⟨⟨0,True.intro⟩,(congrArg IsPreirreducible e).mp (sum_irreducible c S S a a)⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.closed_points
#print axioms ThetaSquare.Quintic.jac_irreducible
