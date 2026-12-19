import SeparatingSystem
import SurfaceProper

/-! Projectivity over the field by a closed immersion with 32 homogeneous coordinates. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Projective MvPolynomial
attribute [local instance] MvPolynomial.gradedAlgebra

theorem SurfaceRows.closed_chart {B : BranchPair c} {ι : Type} (D : SurfaceRows c B ι)
    (i : Fin 4) (h : Function.Surjective (D.coordinateRing c i)) :
    IsClosedImmersion (D.morphism c ∣_ D.target c i) :=
  proj_chart_closed (D.morphism c) (enterJac c (center4 c B i)) (D.evalRow c i)
    (D.index i) (D.one c i) h (D.enter c i) (fun p => (D.chart_iff c i p).mp)

theorem SurfaceRows.closed {B : BranchPair c} {ι : Type} [Finite ι] (D : SurfaceRows c B ι)
    (h : ∀ i, Function.Surjective (D.coordinateRing c i)) :
    IsClosedImmersion (D.morphism c) := by
  have := Projective.proper ι K
  have : IsProper (D.morphism c ≫ projectiveBase ι K) := by
    rw [D.over_base]; exact jac_proper c
  have : IsProper (D.morphism c) := IsProper.of_comp _ (projectiveBase ι K)
  have cl := (D.morphism c).isClosedMap.isClosed_range
  apply closed_by_target
  intro y
  by_cases b : y ∈ Set.range (D.morphism c)
  · obtain ⟨p,rfl⟩ := b
    obtain ⟨i,a⟩ := jac_covers c B p
    exact ⟨D.target c i,(D.chart_iff c i p).mpr a,D.closed_chart c i (h i)⟩
  let V : (projectiveSpace ι K).Opens := ⟨_,cl.isOpen_compl⟩
  exact ⟨V,b,avoid_closed _ V (fun p w => w ⟨p,rfl⟩)⟩

theorem surfaceProjective :
    AlgebraicGeometry.IsIntegral (jacScheme c) ∧ topologicalKrullDim (jacScheme c) = 2 ∧
    IsProper (jacBase c) ∧
    ∃ j : jacScheme c ⟶ projectiveSpace SurfaceIndex K, IsClosedImmersion j ∧
      j ≫ projectiveBase SurfaceIndex K = jacBase c := by
  obtain ⟨B⟩ := branches_exist c
  obtain ⟨n,hn,h⟩ := uniform_power c B
  let D := separatingRows c B hn h
  exact ⟨integral_surface c,jac_dimension c,jac_proper c,D.morphism c,
    D.closed c (separating_onto c B hn h),D.over_base c⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.surfaceProjective
