import FiberRatio

/-! See-saw for the projection from a product with a marked first factor. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open PLine
variable [IsAlgClosed K] [IsProper S.hom] [IsProper T.hom]
  [AlgebraicGeometry.IsReduced (S ⊗ T).left]
attribute [local instance] proper_prod
variable (L : PLine (S ⊗ T)) {V : T.left.Opens}
variable (aff : AffineSections S) (fin : ∀ M : PLine S, Module.Finite K M.globals)
  (t : FieldPoint T)

include aff fin in
theorem see_saw (k : ScalarsConstant S) (x : FieldPoint S)
    (h : ∀ y : FieldPoint T, (fiberLine L y).cl = 0) :
    L.cl = along (snd S T) (along (sliceLeft x) L.cl) := by
  choose g b using fun y => trivial_near L aff fin y h
  let f := snd S T ≫ sliceLeft (T := T) x
  rw [along_comp]
  change L.cl = (pull f L).cl
  apply class_equal.mpr
  let u (p : FieldPoint (S ⊗ T)) := g (p ≫ snd S T) p / g (p ≫ snd S T) (p ≫ f)
  have sp (p : FieldPoint (S ⊗ T)) : (p ≫ f) ≫ snd S T = p ≫ snd S T := by
    rw [show p ≫ f = (p ≫ snd S T) ≫ sliceLeft x from (Category.assoc ..).symm,at_left,lift_snd]
  have a (p : FieldPoint (S ⊗ T)) : Generates L (g (p ≫ snd S T)) (p ≫ snd S T) :=
    (b _).self_of_nhds
  refine ⟨u,fun p => ?_,fun p => div_ne_zero (a p p rfl).2 (a p _ (sp p)).2⟩
  apply ((a p p rfl).1.div ((a p _ (sp p)).1.comp f) (a p _ (sp p)).2).congr
  filter_upwards [(KPoints.continuous (snd S T)).continuousAt.eventually (b (p ≫ snd S T))]
    with q e
  change _ / g _ (q ≫ f) = g _ q / g _ (q ≫ f)
  rw [show q ≫ f = (q ≫ snd S T) ≫ sliceLeft x from (Category.assoc ..).symm]
  exact ratio_unique k q x e (a q)

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.see_saw
