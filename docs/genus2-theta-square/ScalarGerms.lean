import GeneralPoints
import OpenValues

/-! Scalar functions represented locally by a section of the structure
sheaf. Their values are tested only inside the indicated open. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}
variable {a b : FieldPoint S → K}

def ScalarAt (a : FieldPoint S → K) (p : FieldPoint S) : Prop :=
  ∃ V : S.left.Opens, atPoint p ∈ V ∧ ∃ s : Γ(S.left, V),
    ∀ q (m : atPoint q ∈ V), openValue S.hom (toPoint S q) m s = a q

theorem ScalarAt.near (h : ScalarAt a p) : ∀ᶠ q in 𝓝 p, ScalarAt a q := by
  obtain ⟨V,m,v⟩ := h
  exact (mem_near m).mono fun _ i => ⟨_,i,v⟩

theorem ScalarAt.mul (h : ScalarAt a p) (j : ScalarAt b p) :
    ScalarAt (fun y => a y * b y) p := by
  obtain ⟨V,i,s,k⟩ := h
  obtain ⟨W,l,t,o⟩ := j
  let r : V ⊓ W ≤ V := inf_le_left
  let w : V ⊓ W ≤ W := inf_le_right
  refine ⟨V ⊓ W,⟨i,l⟩,S.left.presheaf.map (homOfLE r).op s *
    S.left.presheaf.map (homOfLE w).op t,fun q m => ?_⟩
  rw [map_mul]
  exact congrArg₂ (· * ·) ((openValue_restrict S.hom (toPoint S q) m r s).trans (k q _))
    ((openValue_restrict S.hom (toPoint S q) m w t).trans (o q _))

theorem ScalarAt.sub (h : ScalarAt a p) (j : ScalarAt b p) :
    ScalarAt (fun y => a y - b y) p := by
  obtain ⟨V,i,s,k⟩ := h
  obtain ⟨W,l,t,o⟩ := j
  let r : V ⊓ W ≤ V := inf_le_left
  let w : V ⊓ W ≤ W := inf_le_right
  refine ⟨V ⊓ W,⟨i,l⟩,S.left.presheaf.map (homOfLE r).op s -
    S.left.presheaf.map (homOfLE w).op t,fun q m => ?_⟩
  rw [map_sub]
  exact congrArg₂ (· - ·) ((openValue_restrict S.hom (toPoint S q) m r s).trans (k q _))
    ((openValue_restrict S.hom (toPoint S q) m w t).trans (o q _))

theorem ScalarAt.comp {g : FieldPoint T → K} (f : S ⟶ T) (h : ScalarAt g (p ≫ f)) :
    ScalarAt (fun q => g (q ≫ f)) p := by
  obtain ⟨V,m,s,w⟩ := h
  refine ⟨f.left ⁻¹ᵁ V,m,f.left.appLE V _ le_rfl s,?_⟩
  intro q n
  exact (openValue_app S.hom T.hom f.left (Over.w f) le_rfl (toPoint S q) n s).trans
    (w (q ≫ f) n)

theorem ScalarAt.ne (h : ScalarAt a p) (n : a p ≠ 0) : ∀ᶠ q in 𝓝 p, a q ≠ 0 := by
  obtain ⟨V,i,s,t⟩ := h
  have m := (openValue_ne S.hom (toPoint S p) i s).mpr ((t _ i).trans_ne n)
  apply near_iff.mpr
  refine ⟨S.left.basicOpen s,m,fun q hq => ?_⟩
  have u : atPoint q ∈ V := S.left.basicOpen_le s hq
  rw [← t _ u]
  exact (openValue_ne _ _ _ _).mp hq

theorem ScalarAt.identical [IsAlgClosed K] [LocallyOfFiniteType S.hom]
    [IrreducibleSpace S.left] (h : ScalarAt a p) (j : ScalarAt b p)
    (v : ∀ᶠ x in gen S, a x = b x) : a p = b p := by
  by_contra n
  obtain ⟨x,d,e⟩ := (v.and (((h.sub j).ne (sub_ne_zero.mpr n)).filter_mono (gen_le p))).exists
  exact e (sub_eq_zero.mpr d)

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.ScalarAt.identical
