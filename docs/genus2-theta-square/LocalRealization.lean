import FieldPoints

/-! A pointwise rule realized on a neighborhood of each closed point glues uniquely. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))

def Near (F : Point k → Point l) (p : Point k) : Prop :=
  ∃ U : X.Opens, place k p ∈ U ∧ Regular (U.ι ≫ k) l (F ∘ includePoint k U.ι)

theorem near_of_open (F : Point k → Point l) (p : Point k)
    (i : Z ⟶ X) [IsOpenImmersion i] (h : place k p ∈ Set.range i)
    (a : Regular (i ≫ k) l (F ∘ includePoint k i)) : Near k l F p := by
  obtain ⟨f,b,t⟩ := a
  let e := i.isoOpensRange
  have w : e.inv ≫ i = i.opensRange.ι := by
    exact (congrArg (e.inv ≫ ·) i.isoOpensRange_hom_ι.symm).trans (e.inv_hom_id_assoc _)
  have v : e.inv ≫ (i ≫ k) = i.opensRange.ι ≫ k := by rw [← Category.assoc,w]
  refine ⟨i.opensRange,h,e.inv ≫ f,by rw [Category.assoc,b,v],?_⟩
  intro q
  have u : includePoint k i (post _ _ e.inv v q) = includePoint k i.opensRange.ι q :=
    Subtype.ext (show (q.val ≫ e.inv) ≫ i = _ by rw [Category.assoc,w]; rfl)
  rw [← Category.assoc]
  exact (t (post _ _ e.inv v q)).trans (congrArg (fun z => (F z).val) u)

variable [IsAlgClosed K] [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X]
  [LocallyOfFiniteType l] [IsSeparated l]

theorem glue (F : Point k → Point l) (h : ∀ p, Near k l F p) : Regular k l F := by
  choose U m g b t using
    (show ∀ p, ∃ V : X.Opens, place k p ∈ V ∧ ∃ f : V.toScheme ⟶ Y,
      f ≫ l = V.ι ≫ k ∧ ∀ q : Point (V.ι ≫ k), q.val ≫ f = (F (includePoint k V.ι q)).val from h)
  have cov : iSup U = ⊤ := cover_points k _ fun p => Opens.mem_iSup.mpr ⟨p,m p⟩
  have r (p : Point k) (V : X.Opens) (a : V ≤ U p) :
      Realizes (V.ι ≫ k) l (F ∘ includePoint k V.ι) (X.homOfLE a ≫ g p) := by
    have w : X.homOfLE a ≫ ((U p).ι ≫ k) = V.ι ≫ k := by
      rw [← Category.assoc,X.homOfLE_ι]
    refine ⟨by rw [Category.assoc,b,w],?_⟩
    intro q
    have u : includePoint k (U p).ι (post _ _ (X.homOfLE a) w q) = includePoint k V.ι q :=
      Subtype.ext (show (q.val ≫ X.homOfLE a) ≫ (U p).ι = _ by
        rw [Category.assoc,X.homOfLE_ι]; rfl)
    rw [← Category.assoc]
    exact (t p (post _ _ (X.homOfLE a) w q)).trans (congrArg (fun z => (F z).val) u)
  obtain ⟨f,w⟩ := Projective.glueFamily U cov g (by
    intro i j
    have a := r i (U i ⊓ U j) inf_le_left
    have d := r j (U i ⊓ U j) inf_le_right
    exact separate _ l a.1 d.1 fun q => (a.2 q).trans (d.2 q).symm)
  refine ⟨f,?_,?_⟩
  · apply (X.openCoverOfIsOpenCover U cov).hom_ext
    intro p
    change Point k at p
    change (U p).ι ≫ f ≫ l = (U p).ι ≫ k
    rw [← Category.assoc,w,b]
  intro p
  obtain ⟨q,u⟩ := lift_point k (U p).ι p (by rw [Scheme.Opens.range_ι]; exact m p)
  rw [← u]
  change (q.val ≫ (U p).ι) ≫ f = _
  rw [Category.assoc,w]
  exact t p q

end ThetaSquare.Geometric
#print axioms ThetaSquare.Geometric.glue
