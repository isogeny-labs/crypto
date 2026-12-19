import AffineCoordinates
import SurfaceIntegral
import CurveFamily

/-! Pass from the affine coordinate criterion to arbitrary locally
finite type integral schemes over an algebraically closed field. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))

theorem integral_geometric [IsAlgClosed K] [LocallyOfFiniteType k]
    [AlgebraicGeometry.IsIntegral X] : GeometricallyIntegral k := by
  let I := {V : X.Opens // IsAffineOpen V ∧ Nonempty V}
  let W : I → X.Opens := Subtype.val
  have a : iSup W = ⊤ := by
    apply top_unique
    intro x _
    obtain ⟨_,⟨V,v,rfl⟩,m,_⟩ :=
      X.isBasis_affineOpens.exists_subset_of_mem_open (Set.mem_univ x) isOpen_univ
    exact Opens.mem_iSup.mpr ⟨⟨V,v,⟨⟨x,m⟩⟩⟩,m⟩
  constructor
  intro L _ y A f g h
  have : Surjective y := ⟨Function.surjective_to_subsingleton (α := Spec _) (β := Spec _) y⟩
  have : Surjective f :=
    MorphismProperty.of_isPullback (P := @Surjective) h.flip (show Surjective y from ‹_›)
  apply integral_cover W a f.surjective
  rintro ⟨V,v,m⟩
  have : Nonempty V.toScheme := m
  have := isIntegral_of_isOpenImmersion V.ι
  have : IsAffine V.toScheme := v
  have := values_domain (V.ι ≫ k)
  apply integral_on_window k (functions (V.ι ≫ k)) h V (valuesChart (V.ι ≫ k))
  rw [Category.assoc,values_over]

end ThetaSquare.Geometric

namespace ThetaSquare.Quintic
open ThetaSquare.Geometric
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

omit [CharZero K] [IsAlgClosed K] in
theorem co_proper : IsProper (CObj c).hom := schemeProper c
theorem co_smooth : Smooth (CObj c).hom := schemeSmooth c
omit [CharZero K] [IsAlgClosed K] in
theorem co_integral : AlgebraicGeometry.IsIntegral (CObj c).left := integral_curve c

theorem co_geo : GeometricallyIntegral (CObj c).hom := by
  have := co_integral c
  have := co_smooth c
  exact integral_geometric _

end ThetaSquare.Quintic
#print axioms ThetaSquare.Geometric.integral_geometric
#print axioms ThetaSquare.Quintic.co_geo
