import ClassicalTopology

/-! Local realization of point rules by morphisms over the field. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}

def MapAt (F : FieldPoint S → FieldPoint T) (p : FieldPoint S) : Prop :=
  ∃ U : S.left.Opens, atPoint p ∈ U ∧ ∃ f : sub S U ⟶ T,
    ∀ q : FieldPoint (sub S U), q ≫ f = F (q ≫ inc S U)

theorem map_near :
    MapAt F p ↔ Near S.hom T.hom (toPoint T ∘ F ∘ (toPoint S).symm) (toPoint S p) := by
  constructor
  · rintro ⟨U,i,f,h⟩
    exact ⟨U,i,f.left,Over.w f,fun q =>
      congrArg Over.Hom.left (h ((toPoint (sub S U)).symm q))⟩
  rintro ⟨U,i,f,a,h⟩
  exact ⟨U,i,Over.homMk f a,fun q =>
    Over.OverMorphism.ext (h (toPoint (sub S U) q))⟩

theorem map_from_open (i : A ⟶ S) [IsOpenImmersion i.left]
    (a : atPoint p ∈ Set.range i.left) (f : A ⟶ T) (e : ∀ q : FieldPoint A, q ≫ f = F (q ≫ i)) :
    MapAt F p := by
  apply map_near.mpr
  apply near_of_open _ _ _ _ i.left a
  refine ⟨f.left,(Over.w f).trans (Over.w i).symm,fun q => ?_⟩
  let r : FieldPoint A := Over.homMk q.val (by rw [← Over.w i]; exact q.property)
  exact congrArg Over.Hom.left (e r)

theorem map_hom (f : S ⟶ T) (p : FieldPoint S) :
    MapAt (fun x => x ≫ f) p :=
  ⟨⊤,True.intro,inc S ⊤ ≫ f,fun q => (Category.assoc q _ _).symm⟩

theorem MapAt.near (h : MapAt F p) : ∀ᶠ q in 𝓝 p, MapAt F q := by
  obtain ⟨U,i,g⟩ := h
  exact (mem_near i).mono fun _ j => ⟨_,j,g⟩

def narrow {U V : S.left.Opens} (i : V ≤ U) : sub S V ⟶ sub S U :=
  Over.homMk (S.left.homOfLE i) (by
    change _ ≫ (U.ι ≫ S.hom) = V.ι ≫ S.hom
    rw [← Category.assoc,Scheme.homOfLE_ι])

theorem narrow_inc {U V : S.left.Opens} (i : V ≤ U) :
    narrow (S := S) i ≫ inc S U = inc S V :=
  Over.OverMorphism.ext (Scheme.homOfLE_ι _ i)

theorem MapAt.congr (h : MapAt F p) {H : FieldPoint S → FieldPoint T}
    (t : ∀ᶠ q in 𝓝 p, F q = H q) : MapAt H p := by
  obtain ⟨U,i,f,a⟩ := h
  obtain ⟨V,j,b⟩ := near_iff.mp t
  refine ⟨U ⊓ V,⟨i,j⟩,narrow inf_le_left ≫ f,fun q => ?_⟩
  rw [← Category.assoc,a,Category.assoc,narrow_inc]
  exact b _ (mem_inc q).2

theorem MapAt.pair (h : MapAt F p) (g : MapAt G p) :
    MapAt (fun x => lift (F x) (G x)) p := by
  obtain ⟨U,i,f,a⟩ := h
  obtain ⟨V,j,l,b⟩ := g
  refine ⟨U ⊓ V,⟨i,j⟩,lift (narrow inf_le_left ≫ f) (narrow inf_le_right ≫ l),fun q => ?_⟩
  rw [comp_lift,← Category.assoc,← Category.assoc,a,b,Category.assoc,Category.assoc,
    narrow_inc,narrow_inc]

theorem realize [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left]
    [LocallyOfFiniteType T.hom] [IsSeparated T.hom] (h : ∀ p, MapAt F p) :
    ∃ f : S ⟶ T, ∀ p : FieldPoint S, p ≫ f = F p := by
  obtain ⟨f,b,e⟩ := glue S.hom T.hom (toPoint T ∘ F ∘ (toPoint S).symm)
    (fun p => map_near.mp (h ((toPoint S).symm p)))
  exact ⟨Over.homMk f b,fun p => Over.OverMorphism.ext (e (toPoint S p))⟩

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.realize
