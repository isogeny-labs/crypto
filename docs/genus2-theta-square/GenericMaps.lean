import GenericPoints

/-! Functoriality, including passage to an open chart. -/
noncomputable section
open Set Topology
namespace ThetaSquare
variable {X Y Z : Type} [TopologicalSpace X] [TopologicalSpace Y] [TopologicalSpace Z]
namespace ZPoint
variable {f : X → Y} {g : Y → Z}

def push (h : Continuous f) (s : ZPoint X) : ZPoint Y :=
  ⟨closure (f '' s.locus),(s.irr.image f h.continuousOn).closure,isClosed_closure⟩

@[simp] theorem push_point (h : Continuous f) (x : X) :
    push h (point x) = point (f x) := by
  apply ZPoint.ext
  change closure (f '' closure {x}) = closure {f x}
  rw [closure_image_closure h,image_singleton]

theorem push_comp (h : Continuous f) (k : Continuous g) (s : ZPoint X) :
    push k (push h s) = push (k.comp h) s := by
  apply ZPoint.ext
  change closure (g '' closure (f '' s.locus)) = closure ((g ∘ f) '' s.locus)
  rw [closure_image_closure k,image_image]
  rfl

theorem push_id (s : ZPoint X) : push continuous_id s = s := by
  apply ZPoint.ext
  change closure (id '' s.locus) = s.locus
  rw [image_id,s.closed.closure_eq]

theorem push_touch (h : Continuous f) {V : Set Y} (v : IsOpen V) (s : ZPoint X) :
    push h s ∈ touch V ↔ s ∈ touch (f ⁻¹' V) := by
  change (closure (f '' s.locus) ∩ V).Nonempty ↔ _
  rw [closure_inter_open_nonempty_iff v]
  exact ⟨by rintro ⟨_,⟨x,hx,rfl⟩,k⟩; exact ⟨x,hx,k⟩,
    by rintro ⟨x,hx,k⟩; exact ⟨_,⟨x,hx,rfl⟩,k⟩⟩

theorem push_continuous (h : Continuous f) : Continuous (push h) := by
  apply continuous_def.mpr
  rintro _ ⟨V,v,rfl⟩
  rw [show push h ⁻¹' touch V = touch (f ⁻¹' V) from Set.ext (push_touch h v)]
  exact open_touch (v.preimage h)

theorem push_preimage (h : IsOpenEmbedding f) (s : ZPoint X) :
    f ⁻¹' (push h.continuous s).locus = s.locus :=
  (h.isEmbedding.closure_eq_preimage_closure_image _).symm.trans s.closed.closure_eq

theorem push_injective (h : IsOpenEmbedding f) : Function.Injective (push h.continuous) := by
  intro s t e
  apply ZPoint.ext
  rw [← push_preimage h s,e,push_preimage h]

theorem push_image (h : IsOpenEmbedding f) (U : Set X) :
    push h.continuous '' touch U = touch (f '' U) := by
  ext z
  constructor
  · rintro ⟨s,⟨x,hx,m⟩,rfl⟩
    exact ⟨_,subset_closure (mem_image_of_mem _ hx),x,m,rfl⟩
  rintro ⟨_,hz,⟨x,hx,rfl⟩⟩
  have m : (z.locus ∩ range f).Nonempty := ⟨_,hz,x,rfl⟩
  let w : ZPoint X :=
    ⟨f ⁻¹' z.locus,z.irr.preimage h m,z.closed.preimage h.continuous⟩
  refine ⟨w,⟨x,hz,hx⟩,ZPoint.ext ?_⟩
  change closure (f '' (f ⁻¹' z.locus)) = z.locus
  rw [image_preimage_eq_inter_range]
  exact Subset.antisymm (closure_minimal inter_subset_left z.closed)
    (subset_closure_inter_of_isPreirreducible_of_isOpen z.irr.isPreirreducible h.isOpen_range m)

theorem push_openEmbedding (h : IsOpenEmbedding f) : IsOpenEmbedding (push h.continuous) := by
  apply IsOpenEmbedding.of_continuous_injective_isOpenMap (push_continuous h.continuous)
    (push_injective h)
  rintro _ ⟨U,u,rfl⟩
  rw [push_image h]
  exact open_touch (h.isOpenMap U u)

theorem push_range (h : IsOpenEmbedding f) : range (push h.continuous) = touch (range f) := by
  simpa only [touch_univ,image_univ] using push_image h univ

end ZPoint
end ThetaSquare
