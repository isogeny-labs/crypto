import Mathlib.Topology.Irreducible

/-! Adding the generic points of irreducible closed subsets. -/
noncomputable section
open Set Topology
namespace ThetaSquare
variable {X Y Z : Type} [TopologicalSpace X] [TopologicalSpace Y] [TopologicalSpace Z]

@[ext] structure ZPoint (X : Type) [TopologicalSpace X] where
  locus : Set X
  irr : IsIrreducible locus
  closed : IsClosed locus

namespace ZPoint

def touch (U : Set X) : Set (ZPoint X) := {z | (z.locus ∩ U).Nonempty}

theorem mem_touch {U : Set X} {z : ZPoint X} :
    z ∈ touch U ↔ ∃ x ∈ z.locus, x ∈ U := Iff.rfl

@[simp] theorem touch_univ : touch (univ : Set X) = univ := by
  ext z
  simp only [touch,mem_ofPred_eq,inter_univ,mem_univ,iff_true]
  exact z.irr.nonempty

@[simp] theorem touch_empty : touch (∅ : Set X) = ∅ := by
  ext z
  simp [mem_touch]

theorem touch_inter {U V : Set X} (h : IsOpen U) (k : IsOpen V) :
    touch (U ∩ V) = touch U ∩ touch V := by
  ext z
  exact ⟨by rintro ⟨x,a,b,d⟩; exact ⟨⟨x,a,b⟩,x,a,d⟩,
    fun m => z.irr.isPreirreducible U V h k m.1 m.2⟩

theorem touch_mono {U V : Set X} (h : U ⊆ V) : touch U ⊆ touch V :=
  fun _ ⟨x,e,k⟩ => ⟨x,e,h k⟩

instance : TopologicalSpace (ZPoint X) where
  IsOpen S := ∃ U : Set X, IsOpen U ∧ touch U = S
  isOpen_univ := ⟨_,isOpen_univ,touch_univ⟩
  isOpen_inter := by
    rintro _ _ ⟨U,h,rfl⟩ ⟨V,k,rfl⟩
    exact ⟨_,h.inter k,touch_inter h k⟩
  isOpen_sUnion := by
    intro s h
    let T := {U : Set X | IsOpen U ∧ touch U ∈ s}
    refine ⟨⋃₀ T,isOpen_sUnion (fun _ u => u.1),?_⟩
    ext z
    constructor
    · rintro ⟨x,a,t⟩
      obtain ⟨U,b,g⟩ := mem_sUnion.mp t
      exact mem_sUnion.mpr ⟨touch U,b.2,x,a,g⟩
    intro v
    obtain ⟨S,m,g⟩ := mem_sUnion.mp v
    obtain ⟨U,u,rfl⟩ := h S m
    obtain ⟨x,q,k⟩ := g
    exact ⟨x,q,mem_sUnion.mpr ⟨U,⟨u,m⟩,k⟩⟩

theorem open_iff {S : Set (ZPoint X)} : IsOpen S ↔ ∃ U, IsOpen U ∧ touch U = S := Iff.rfl

theorem open_touch {U : Set X} (h : IsOpen U) : IsOpen (touch U) := ⟨_,h,rfl⟩

def point (x : X) : ZPoint X :=
  ⟨closure {x},isIrreducible_singleton.closure,isClosed_closure⟩

theorem point_locus [T1Space X] (x : X) : (point x).locus = {x} :=
  isClosed_singleton.closure_eq

theorem point_touch {U : Set X} (h : IsOpen U) (x : X) :
    point x ∈ touch U ↔ x ∈ U := by
  constructor
  · rintro ⟨y,k,m⟩
    obtain ⟨t,v,ht⟩ := mem_closure_iff.mp k U h m
    exact (mem_singleton_iff.mp ht) ▸ v
  exact fun g => ⟨x,subset_closure (mem_singleton x),g⟩

theorem touch_preimage {U : Set X} (h : IsOpen U) : point ⁻¹' touch U = U :=
  Set.ext fun x => point_touch h x

theorem point_continuous : Continuous (point : X → ZPoint X) := by
  apply continuous_def.mpr
  rintro _ ⟨U,h,rfl⟩
  rwa [touch_preimage h]

theorem opens_eq {S : Set (ZPoint X)} (h : IsOpen S) :
    touch (point ⁻¹' S) = S := by
  obtain ⟨U,k,rfl⟩ := open_iff.mp h
  rw [touch_preimage k]

end ZPoint
end ThetaSquare
