import ThetaSpan
import ThetaSquare

/-! The topology induced by normalized restriction on the degree-zero
subgroup of the theta span, and the geometric family giving these classes. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open Scheme.Modules

@[instance_reducible] def restrictionTopology (B : AddSubgroup (PicJ c)) : TopologicalSpace B :=
  TopologicalSpace.induced (fun u : B => normalizedRestriction c u.val) (jacTopology c)

def familyPoint (x : Pic c) : thetaFlat c :=
  ⟨thetaDifference c x,difference_flat c x⟩

local instance flatTopology : TopologicalSpace (thetaFlat c) :=
  restrictionTopology c (thetaFlat c)

def restrictionChart : Pic c ≃ₜ thetaFlat c where
  toFun := familyPoint c
  invFun b := -normalizedRestriction c b.val
  left_inv x := by
    change -normalizedRestriction c (thetaDifference c x) = x
    rw [normalized_difference,neg_neg]
  right_inv b := Subtype.ext (from_flat c b.property)
  continuous_toFun := by
    apply continuous_induced_rng.mpr
    have m : (fun u : thetaFlat c => normalizedRestriction c u.val) ∘ familyPoint c =
        reflectJ c := funext (normalized_difference c)
    exact m.symm ▸ (reflectJ c).continuous
  continuous_invFun := (reflectJ c).continuous.comp
    (continuous_induced_dom (f := fun b : thetaFlat c => normalizedRestriction c b.val))

theorem flat_dimension : topologicalKrullDim (thetaFlat c) = 2 :=
  (IsHomeomorph.topologicalKrullDim_eq _ (restrictionChart c).isHomeomorph).symm.trans
    (surface_dimension c)

def theta_family : SurfaceFamily (familyPoint c) where
  sourceTopology := jacTopology c
  pointsClosed := closed_points c
  targetTopology := flatTopology c
  irreducible := (restrictionChart c).irreducibleSpace_iff.mp (jac_irreducible c)
  sourceDim := lower_dimension c
  targetDim := by rw [flat_dimension]; norm_num
  regular := (restrictionChart c).continuous
  proper := (restrictionChart c).isClosedMap

theorem family_point_class (x : Pic c) :
    surfaceClasses c (lineClass _ (Sections.rank_pullback (atClass c x).left
      (family_rank c))) = (familyPoint c x).val := family_class c x

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.restrictionChart
#print axioms ThetaSquare.Quintic.theta_family
