import SurfaceComponents

/-! Sum every codimension-one component of a closed support once.
The construction takes closure first and commutes with pullback. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {S U : Set (Pic c)} {t : Pic c ≃ₜ Pic c}

theorem PrimeCurve.preimage (h : PrimeCurve c S) (t : Pic c ≃ₜ Pic c) :
    PrimeCurve c (t ⁻¹' S) := by
  obtain ⟨p,i,q,j,n⟩ := h.positive
  refine ⟨h.closed.preimage t.continuous,h.irreducible.preimage t.isOpenEmbedding
    ⟨p,i,t.surjective p⟩,?_,t.symm p,?_,t.symm q,?_,t.symm.injective.ne n⟩
  · exact fun w => h.proper (Set.preimage_injective.mpr t.surjective w)
  · simpa
  · simpa

theorem preimage_component (t : Pic c ≃ₜ Pic c) (h : U ∈ curveComponents c S) :
    t ⁻¹' U ∈ curveComponents c (t ⁻¹' S) := by
  refine ⟨h.1.preimage c t,?_,?_⟩
  · rw [← t.preimage_closure]
    exact Set.preimage_mono h.2.1
  rw [← t.preimage_closure]
  exact fun w => h.2.2 (Set.preimage_injective.mpr t.surjective w)

open scoped Classical in
def primeClass (U : Set (Pic c)) : PicJ c :=
  if h : PrimeCurve c U then divisorClass c (h.divisor c) else 0

def reducedSupport (S : Set (Pic c)) : PicJ c :=
  ∑ U ∈ (components_finite c S).toFinset, primeClass c U

theorem prime_pull (b : BiRegular c t) (h : PrimeCurve c U) :
    b.onPic c (primeClass c U) = primeClass c (t ⁻¹' U) := by
  rw [primeClass,dite_eq_left h,primeClass,dite_eq_left (h.preimage c t),class_pull]
  apply (h.preimage c t).by_frames c
  exact fun z => CurveFrame.pull c b (z := z) (h.frame c (t z)).choose_spec

theorem reduced_pull (b : BiRegular c t) (S : Set (Pic c)) :
    b.onPic c (reducedSupport c S) = reducedSupport c (t ⁻¹' S) := by
  rw [reducedSupport,reducedSupport,map_sum]
  apply Finset.sum_bij (fun U _ => t ⁻¹' U)
  · intro U h
    rw [Set.Finite.mem_toFinset] at h ⊢
    exact preimage_component c t h
  · exact fun _ _ _ _ e => Set.preimage_injective.mpr t.surjective e
  · intro V h
    rw [Set.Finite.mem_toFinset] at h
    have k := preimage_component c t.symm h
    have m : t.symm ⁻¹' (t ⁻¹' S) = S := by ext; simp
    rw [m] at k
    exact ⟨_,(Set.Finite.mem_toFinset _).mpr k,by ext; simp⟩
  intro U h
  exact prime_pull c b ((Set.Finite.mem_toFinset _).mp h).1

theorem reduced_prime (h : PrimeCurve c S) :
    reducedSupport c S = divisorClass c (h.divisor c) := by
  have m : (components_finite c S).toFinset = {S} := by
    ext U
    rw [Set.Finite.mem_toFinset,Finset.mem_singleton]
    change (PrimeCurve c U ∧ U ⊆ closure S ∧ closure S ≠ Set.univ) ↔ U = S
    rw [h.closed.closure_eq]
    exact ⟨fun a => a.1.maximal c h.closed h.irreducible h.proper a.2.1,
      by rintro rfl; exact ⟨h,Set.Subset.rfl,h.proper⟩⟩
  rw [reducedSupport,m,Finset.sum_singleton,primeClass,dite_eq_left h]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.reduced_pull
#print axioms ThetaSquare.Quintic.reduced_prime
