import RealizeJ

/-! Addition of two scheme-valued families, checked at all K-points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
variable {X : Scheme.{0}} (k : X ⟶ Spec (CommRingCat.of K))

theorem class_comp (m : X ⟶ jacScheme c) (e : m ≫ jacBase c = k)
    {Z : Scheme.{0}} (i : Z ⟶ X) (p : Point (i ≫ k)) :
    classOfMap c k m e (includePoint k i p) =
      classOfMap c (i ≫ k) (i ≫ m) (by rw [Category.assoc,e]) p :=
  congrArg (rationalPoint c).symm (Subtype.ext (Category.assoc _ _ _))

theorem chart_range_open {m : X ⟶ jacScheme c} {U : X.Opens} {b : Pic c}
    (e : U ≤ m ⁻¹ᵁ (enterJac c b).opensRange) :
    Set.range (U.ι ≫ m) ⊆ Set.range (enterJac c b) := by
  rintro _ ⟨p,rfl⟩
  exact e p.property

theorem add_families [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X]
    (m n : X ⟶ jacScheme c) (e : m ≫ jacBase c = k) (t : n ≫ jacBase c = k) :
    Geometric.Regular k (jacBase c) (fun p =>
      rationalPoint c (classOfMap c k m e p + classOfMap c k n t p)) := by
  have := surface_finiteType c
  have := jac_proper c
  apply glue
  intro p
  obtain ⟨b,h⟩ := surface_cover c (m (place k p))
  obtain ⟨d,a⟩ := surface_cover c (n (place k p))
  let U := (m ⁻¹ᵁ (enterJac c b).opensRange) ⊓ (n ⁻¹ᵁ (enterJac c d).opensRange)
  refine ⟨U,⟨h,a⟩,realize_regularJ c (U.ι ≫ k)
    (fun q => classOfMap c k m e (includePoint k U.ι q) +
      classOfMap c k n t (includePoint k U.ι q)) ?_⟩
  intro q
  simp only [class_comp]
  exact (chart_input c _ _ _ b (chart_range_open c inf_le_left) q).add c
    (chart_input c _ _ _ d (chart_range_open c inf_le_right) q)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.add_families
