import SymmetricFrame

/-! Pullback to the ordered pair of curves detects triviality of
lines on the Jacobian. -/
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
variable (L : PLine (JObj c)) (v : FieldPoint (pairSpace c) → K)
  (h : v ∈ (pull (pairCover c) L).globals) (n : ∀ q, v q ≠ 0)

include h n in
theorem descend_frame : (fun p => v (selectPair c (jClass c p))) ∈ L.globals := by
  intro p
  let a (q : FieldPoint (pairSpace c)) := v q / L.frame p (q ≫ pairCover c)
  have m (q : FieldPoint (pairSpace c)) : a (q ≫ pairSwap c) = a q := by
    unfold a
    rw [symmetric_frame c L v h n,Category.assoc,pair_exchange]
  have t : ∀ᶠ z in 𝓝 (jClass c p), L.RegularAt (L.frame p) (namedPoint c z) :=
    (named_continuous c).continuousAt.eventually (by rw [named_jClass]; exact L.regular_frame p)
  obtain ⟨U,i,o,b⟩ := mem_nhds_iff.mp t
  have r (q : FieldPoint (pairSpace c)) (j : project c (pairCover c) q ∈ U) :
      ScalarAt a q := by
    have u : L.RegularAt (L.frame p) (namedPoint c (jClass c (q ≫ pairCover c))) := i j
    rw [named_jClass] at u
    exact (h q).ratio (u.comp (pairCover c)) (L.frame_ne _ _)
  have e := (symmetric_scalar c a m o ⟨_,b⟩ r).1 p b
  apply e.congr
  exact Eventually.of_forall fun q => by simp only [a,select_sum]

theorem pair_detects (a : Classes (JObj c)) (e : along (pairCover c) a = 0) :
    a = 0 := by
  obtain ⟨M,rfl⟩ := all_classes a
  obtain ⟨w,r,j⟩ := class_zero.mp (show (pull (pairCover c) M).cl = 0 from e)
  exact class_zero.mpr ⟨_,descend_frame c M w r j,fun _ => j _⟩

theorem restriction_detects (D : PicJ c) (h : ∀ z, abelPull c (translateClass c z D) = 0) :
    D = 0 := by
  obtain ⟨a,rfl⟩ := (jacIndex c).surjective D
  exact (congrArg (jacIndex c) (pair_detects c a (pair_trivial c a h))).trans (map_zero _)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.descend_frame
#print axioms ThetaSquare.Quintic.restriction_detects
