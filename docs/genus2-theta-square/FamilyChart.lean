import FamilyOpens

/-! Restriction is continuous on the full group. The translation map
is a topological embedding for the topology defined using families. -/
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

def restrictFamily (a : Classes (JObj c ⊗ T)) : Classes (CObj c ⊗ T) :=
  along (lift (fst _ _ ≫ abelOver c) (snd _ _)) a

theorem restrict_fiber (a : Classes (JObj c ⊗ T)) (t : FieldPoint T) :
    fiberIndex c t (restrictFamily c a) = abelPull c (jacIndex c (along (sliceAt t) a)) := by
  change curveIndex c (along (sliceAt t) _) = _
  have m : sliceAt t ≫ lift (fst _ _ ≫ abelOver c) (snd _ _) =
      abelOver c ≫ sliceAt t := by
    simp only [sliceAt,comp_lift,lift_fst_assoc,lift_snd,Category.id_comp,Category.comp_id,
      comp_toUnit_assoc]
  unfold restrictFamily
  rw [along_comp,m,← along_comp,index_restriction]
  rfl

theorem normalized_continuous : Continuous (normalizedRestriction c) := by
  apply continuous_def.mpr
  intro U o T _ _ _ L h
  let a := Fiber.cls (S := JObj c ⊗ T) h
  have e : normalizedRestriction c ∘ familyValue c T L h =
      jClass c ∘ classMap c (restrictFamily c a) := by
    ext t : 1
    simp only [Function.comp_apply,classMap,jClass_named,restrict_fiber,a,index_family]
    rfl
  rw [← Set.preimage_comp,e]
  exact o.preimage ((class_continuous c).comp (classMap_continuous c _))

theorem difference_continuous : Continuous (thetaDifference c) := by
  have eq : ⇑(thetaDifference c) =
      familyValue c (JObj c) (differenceFamily c) (family_rank c) ∘ namedPoint c :=
    funext fun z => (family_class c z).symm
  rw [eq]
  exact (family_continuous c _ _).comp (named_continuous c)

theorem difference_embedding : Topology.IsEmbedding (thetaDifference c) := by
  refine Topology.IsEmbedding.of_comp (difference_continuous c) (normalized_continuous c) ?_
  rw [show normalizedRestriction c ∘ thetaDifference c =
    ⇑(reflectJ c) from funext (normalized_difference c)]
  exact (reflectJ c).isEmbedding

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.normalized_continuous
#print axioms ThetaSquare.Quintic.difference_embedding
