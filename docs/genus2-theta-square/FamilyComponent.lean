import FamilyChart
import FamilyTopology

/-! Compute the connected component using the topology tested by all
admissible families. Compare this topology with the restriction chart. -/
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
attribute [local instance] co_smooth co_proper co_integral co_geo smooth_product
  integral_product proper_prod
open KPoints.PLine
attribute [local instance] jo_geo jo_smooth
variable {T : OverK K}
attribute [local instance] familyTopology

theorem flat_clopen : IsClopen (thetaFlat c : Set (PicJ c)) := by
  have cl (T : OverK K) [i : Smooth T.hom] [p : IsProper T.hom]
      [g : GeometricallyIntegral T.hom] (L : (JObj c ⊗ T).left.Modules) (h : RankOne L) :
      IsClopen (familyValue c T L h ⁻¹' (thetaFlat c : Set (PicJ c))) := by
    rw [← algebraic_flat]
    by_cases e : ∃ x, familyValue c T L h x ∈ algebraicSubgroup c
    · obtain ⟨x,m⟩ := e
      have u : familyValue c T L h ⁻¹' (algebraicSubgroup c : Set (PicJ c)) = Set.univ := by
        apply Set.eq_univ_of_forall
        intro y
        have d : familyValue c T L h y - familyValue c T L h x ∈ algebraicSubgroup c :=
          AddSubgroup.subset_closure ⟨_,_,⟨T,i,p,g,L,h,y,x,rfl,rfl⟩,rfl⟩
        have a := (algebraicSubgroup c).add_mem d m
        rw [sub_add_cancel] at a
        exact a
      rw [u]
      exact isClopen_univ
    · have v : familyValue c T L h ⁻¹' (algebraicSubgroup c : Set (PicJ c)) = ∅ :=
        Set.eq_empty_of_forall_notMem (fun x m => e ⟨x,m⟩)
      rw [v]
      exact isClopen_empty
  constructor
  · apply isOpen_compl_iff.mp
    intro T _ _ _ L h
    exact (cl T L h).1.isOpen_compl
  · intro T _ _ _ L h
    exact (cl T L h).2

theorem family_component : connectedComponent (0 : PicJ c) = (thetaFlat c : Set (PicJ c)) := by
  apply Set.Subset.antisymm ((flat_clopen c).connectedComponent_subset (thetaFlat c).zero_mem)
  rw [← family_range]
  have := jac_irreducible c
  exact (isPreconnected_range (difference_continuous c)).subset_connectedComponent
    ⟨0,map_zero _⟩

theorem component_topology :
    restrictionTopology c (thetaFlat c) =
    TopologicalSpace.induced (fun x : thetaFlat c => x.val) (familyTopology c) := by
  let : TopologicalSpace (thetaFlat c) := restrictionTopology c (thetaFlat c)
  exact ((difference_embedding c).isInducing.comp (restrictionChart c).symm.isInducing).eq_induced.trans
    (congrArg (fun f => TopologicalSpace.induced f (familyTopology c))
      (funext fun x => from_flat c x.property))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.family_component
#print axioms ThetaSquare.Quintic.component_topology
