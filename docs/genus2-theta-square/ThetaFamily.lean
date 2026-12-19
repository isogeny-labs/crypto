import FamilyPull
import SheafTensor
import RestrictionLaw
import GroupSquare

/-! A line on J × J with fibers tₓ*Θ ⊗ Θ⁻¹ over the second projection. -/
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

def sliceAt {S T : OverK K} (x : FieldPoint T) : S ⟶ S ⊗ T :=
  lift (𝟙 _) (toUnit _ ≫ x)

def atClass (x : Pic c) : JObj c ⟶ JObj c ⊗ JObj c :=
  sliceAt (namedPoint c x)

def movedLine := (pullback (jointAddition c).left).obj (thetaLine c 0)

def fixedIdeal := (pullback (fst (JObj c) (JObj c)).left).obj (idealLine c 0)

def differenceFamily : (JObj c ⊗ JObj c).left.Modules :=
  (Sections.tensor (movedLine c) (fixedIdeal c)).obj

theorem family_rank : RankOne (differenceFamily c) :=
  Sections.tensor_rank (Sections.rank_pullback (jointAddition c).left (thetaLine_rank c 0))
    (Sections.rank_pullback (fst (JObj c) (JObj c)).left (cartierRank c (thetaData c 0)⁻¹))
    (Sections.tensor (movedLine c) (fixedIdeal c))

def moved_fiber (x : Pic c) :
    (pullback (atClass c x).left).obj (movedLine c) ≅ thetaLine c x :=
  Sections.via _ _ (translation c x).hom
    (congrArg CommaMorphism.left (sum_translate c x)) (thetaLine c 0) ≪≫
      theta_translate c x 0 ≪≫ eqToIso (congrArg (thetaLine c) (add_zero x))

def fixed_fiber (x : Pic c) :
    (pullback (atClass c x).left).obj (fixedIdeal c) ≅ idealLine c 0 :=
  Sections.returns _ _ (congrArg CommaMorphism.left
    (lift_fst (𝟙 (JObj c)) (toUnit _ ≫ namedPoint c x))) (idealLine c 0)

def differenceData (x : Pic c) : Cartier c := thetaData c x * (thetaData c 0)⁻¹

theorem difference_fiber (x : Pic c) :
    Nonempty ((pullback (atClass c x).left).obj (differenceFamily c) ≅
      cartierModule c (differenceData c x)) :=
  Sections.pull_change (atClass c x).left
    (Sections.rank_pullback (jointAddition c).left (thetaLine_rank c 0))
    (Sections.rank_pullback (fst (JObj c) (JObj c)).left (cartierRank c (thetaData c 0)⁻¹))
    (Sections.tensor (movedLine c) (fixedIdeal c))
    (tensorCartier c (thetaData c x) (thetaData c 0)⁻¹) (moved_fiber c x) (fixed_fiber c x)

theorem difference_class (x : Pic c) :
    divisorClass c (differenceData c x) = thetaDifference c x := by
  rw [differenceData,class_mul,negative_class]
  exact (sub_eq_add_neg _ _).symm

theorem family_class (x : Pic c) :
    surfaceClasses c (lineClass _ (Sections.rank_pullback (atClass c x).left
      (family_rank c))) = thetaDifference c x :=
  (congrArg (surfaceClasses c) ((lineClass_eq _ _ _ (cartierRank c _)).mpr
    (difference_fiber c x))).trans ((surfaceClasses_bundle c _).trans (difference_class c x))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.family_rank
#print axioms ThetaSquare.Quintic.difference_fiber
#print axioms ThetaSquare.Quintic.family_class
