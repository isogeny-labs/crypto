import GeometricChart
import RationalPoints

/-! Every field extension preserves integrality of the projective surface. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))

theorem integral_cover {ι : Type} (U : ι → X.Opens) (hu : iSup U = ⊤)
    [IrreducibleSpace X] {f : Z ⟶ X} (s : Function.Surjective f)
    (h : ∀ i, AlgebraicGeometry.IsIntegral (f ⁻¹ᵁ U i).toScheme) :
    AlgebraicGeometry.IsIntegral Z := by
  let V := fun i => f ⁻¹ᵁ U i
  have a : iSup V = ⊤ := by rw [← f.preimage_iSup U,hu,f.preimage_top]
  have n (i : ι) : (U i : Set X).Nonempty := by
    have : Nonempty (V i).toScheme := (isIntegral_iff_irreducibleSpace_and_isReduced _ |>.mp
      (h i)).1.toNonempty
    obtain ⟨x⟩ := this
    exact ⟨f x.val,x.property⟩
  rw [isIntegral_iff_irreducibleSpace_and_isReduced]
  constructor
  · have : PreirreducibleSpace Z := by
      apply PreirreducibleSpace.of_isOpenCover (U := V) _ a
      · intro i
        exact (isIntegral_iff_irreducibleSpace_and_isReduced _ |>.mp (h i)).1.toPreirreducibleSpace
      intro i j _ d
      obtain ⟨x,m,t⟩ := ((U j).isOpen.dense (n j)).inter_open_nonempty _ (U i).isOpen (n i)
      obtain ⟨z,rfl⟩ := s x
      exact (disjoint_iff_inf_le.mp d : V i ⊓ V j ≤ ⊥) (show z ∈ V i ⊓ V j from ⟨m,t⟩)
    obtain ⟨z,_⟩ := s (Classical.arbitrary X)
    exact ⟨⟨z⟩⟩
  apply +allowSynthFailures @AlgebraicGeometry.IsReduced.of_openCover
    (𝒰 := Z.openCoverOfIsOpenCover V a)
  intro i
  exact (isIntegral_iff_irreducibleSpace_and_isReduced _ |>.mp (h i)).2

end ThetaSquare.Geometric

noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric

theorem jac_geometrically_integral : GeometricallyIntegral (jacBase c) := by
  have := integral_surface c
  constructor
  intro L _ y Z f g h
  have : Surjective y := ⟨Function.surjective_to_subsingleton (α := Spec _) (β := Spec _) y⟩
  have : Surjective f :=
    MorphismProperty.of_isPullback (P := @Surjective) h.flip (show Surjective y from ‹_›)
  exact integral_cover (jacOpen c) (jacOpen_cover c) f.surjective fun b =>
    integral_on_window _ (datumRing c) h _ (jacWindow c b) (enterJac_over c b)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.jac_geometrically_integral
