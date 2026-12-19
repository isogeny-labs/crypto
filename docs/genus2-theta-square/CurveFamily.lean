import ThetaFamily

/-! A family on C × J inducing the identity on degree-zero classes.
The second factor uses inversion to cancel the sign in Abel restriction. -/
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

def CObj : OverK K := Over.mk (baseMap c)

def abelOver : CObj c ⟶ JObj c := Over.homMk (abelMap c) (abel_over c)

def curveToProduct : CObj c ⊗ JObj c ⟶ JObj c ⊗ JObj c :=
  lift (fst _ _ ≫ abelOver c) (snd _ _ ≫ negative c)

def curveSlice (x : Pic c) : CObj c ⟶ CObj c ⊗ JObj c :=
  sliceAt (namedPoint c x)

theorem named_negative (x : Pic c) :
    namedPoint c x ≫ negative c = namedPoint c (-x) := by
  apply jClass_injective c
  rw [negative_point,jClass_named,jClass_named]

theorem slice_square (x : Pic c) :
    curveSlice c x ≫ curveToProduct c = abelOver c ≫ atClass c (-x) := by
  unfold curveSlice curveToProduct atClass sliceAt
  apply CartesianMonoidalCategory.hom_ext
  · rw [Category.assoc,lift_fst,Category.assoc,lift_fst,← Category.assoc,lift_fst,Category.id_comp,Category.comp_id]
  · rw [Category.assoc,lift_snd,Category.assoc,lift_snd,← Category.assoc,lift_snd,Category.assoc,named_negative,← Category.assoc,comp_toUnit]

def curveFamily : (CObj c ⊗ JObj c).left.Modules :=
  (pullback (curveToProduct c).left).obj (differenceFamily c)

theorem curve_family_rank : RankOne (curveFamily c) :=
  Sections.rank_pullback _ (family_rank c)

def curveFiber (x : Pic c) : (scheme c).Modules :=
  (pullback (curveSlice c x).left).obj (curveFamily c)

theorem curve_fiber_rank (x : Pic c) : RankOne (curveFiber c x) :=
  Sections.rank_pullback _ (curve_family_rank c)

theorem curve_fiber_iso (x : Pic c) :
    Nonempty (curveFiber c x ≅ (pullback (abelMap c)).obj
      (cartierModule c (differenceData c (-x)))) :=
  ⟨Sections.via _ _ (abelMap c ≫ (atClass c (-x)).left)
      (congrArg CommaMorphism.left (slice_square c x)) (differenceFamily c) ≪≫
    (pullbackComp (abelMap c) (atClass c (-x)).left).symm.app (differenceFamily c) ≪≫
    (pullback (abelMap c)).mapIso (difference_fiber c (-x)).some⟩

theorem curve_family_class (x : Pic c) :
    lineClasses c (lineClass _ (curve_fiber_rank c x)) = (x,0) := by
  have h := (lineClass_eq _ _ (curve_fiber_rank c x)
    (Sections.rank_pullback (abelMap c) (cartierRank c (differenceData c (-x))))).mpr
      (curve_fiber_iso c x)
  rw [h,← restrict_cartier,difference_class]
  change abelPull c (thetaDifference c (-x)) = _
  rw [restrict_difference,neg_neg]

theorem unique_fiber (L : (scheme c).Modules) (h : RankOne L)
    (d : (lineClasses c (lineClass L h)).2 = 0) :
    ∃! x, Nonempty (L ≅ curveFiber c x) := by
  let y := lineClasses c (lineClass L h)
  have e (x : Pic c) : Nonempty (L ≅ curveFiber c x) ↔ y = (x,0) := by
    rw [← curve_family_class,Equiv.apply_eq_iff_eq]
    exact (lineClass_eq _ _ h (curve_fiber_rank c x)).symm
  exact ⟨y.1,(e _).mpr (Prod.ext rfl d),fun x u => (congrArg Prod.fst ((e x).mp u)).symm⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.curve_family_rank
#print axioms ThetaSquare.Quintic.curve_family_class
#print axioms ThetaSquare.Quintic.unique_fiber
