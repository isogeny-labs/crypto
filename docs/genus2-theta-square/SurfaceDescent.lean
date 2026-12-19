import DescentMap
import ClosedWindow

/-! Once scalar descent holds generically, the only fiber condition
needed near a point is agreement of the prescribed point rule. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
attribute [local instance] jo_proper jo_integral
variable {S T : OverK K} [LocallyOfFiniteType S.hom] [IrreducibleSpace S.left]
    (π : S ⟶ JObj c) [UniversallyClosed π.left]

theorem map_down (sur : Function.Surjective (project c π)) (d : GenericDescent c π)
    (f : S ⟶ T) (F : Pic c → FieldPoint T) (z : Pic c)
    (e : ∀ᶠ y in 𝓝 z, ∀ p : FieldPoint S, project c π p = y → p ≫ f = F y) :
    MapAt (F ∘ jClass c) (namedPoint c z) := by
  obtain ⟨V,v,h⟩ := affine_neighborhood (F z)
  have a : ∀ᶠ y in 𝓝 z, ∀ p : FieldPoint S, project c π p = y →
      KPoints.atPoint (p ≫ f) ∈ V := by
    have w : ∀ᶠ q in 𝓝 (namedPoint c z), ∀ p, p ≫ π = q → KPoints.atPoint (p ≫ f) ∈ V := by
      apply tube π
      intro p b
      have l : project c π p = z := by rw [project,b,jClass_named]
      have i : KPoints.atPoint (p ≫ f) ∈ V := by rw [e.self_of_nhds p l]; exact h
      exact ((KPoints.continuous f).continuousAt.eventually (mem_near i))
    filter_upwards [(named_continuous c).continuousAt.eventually w] with y j p l
    exact j p (jClass_injective c (l.trans (jClass_named c y).symm))
  obtain ⟨U,m,t⟩ := surface_neighborhood c (e.and a)
  have i (y : Pic c) (n : classicalPoint c y ∈ U) : KPoints.atPoint (F y) ∈ V := by
    obtain ⟨p,hp⟩ := sur y
    rw [← (t y n).1 p hp]
    exact (t y n).2 p hp
  have b (q : FieldPoint (JObj c)) :
      KPoints.atPoint q = classicalPoint c (jClass c q) := by rw [← point_named,named_jClass]
  apply from_sections (U := U) (V := V) (by rw [point_named]; exact m) v
    (fun q j => i _ ((b q) ▸ j))
  intro s
  obtain ⟨r,k⟩ := section_down c π sur d f F z m i (fun p n => (t _ n).1 p rfl) s
  refine ⟨r,fun q j => ?_⟩
  obtain ⟨y,rfl⟩ := (pointHomeo c).surjective q
  change _ = openValue _ (toPoint _ (F (jClass c (namedPoint c y)))) _ s
  have n : classicalPoint c y ∈ U := by rw [← point_named]; exact j
  have u := k y n
  exact u.trans (same_value _ (congrArg (fun z => (toPoint T (F z)).val)
    (jClass_named c y).symm) s)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.map_down
