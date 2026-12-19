import ClosedWindow
import CurveFamilies

/-! Generation tests for the two coordinate rings on the completed curve. -/
noncomputable section
open Polynomial Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra

theorem front_generators : PlaneGenerators K (i c X) (Y c) := by
  intro B _ f g h x y
  have e (a : K) : i c (C a) = algebraMap K (R c) a := by
    rw [IsScalarTower.algebraMap_apply K K[X] (R c)]
    rfl
  have t : f.comp (i c) = g.comp (i c) := Polynomial.ringHom_ext
    (fun a => by rw [RingHom.comp_apply,RingHom.comp_apply,e,h]) x
  have w (a : K[X]) : f (i c a) = g (i c a) := DFunLike.congr_fun t a
  apply RingHom.ext
  intro z
  rw [decompose c z,map_add,map_add,map_mul,map_mul,w,w,y]

theorem back_generators : PlaneGenerators K (uChart c) (vChart c) := by
  intro B _ f g h x y
  have t : f.comp (polyChart c) = g.comp (polyChart c) := Polynomial.ringHom_ext
    (fun a => by rw [RingHom.comp_apply,RingHom.comp_apply,polyChart_C]; exact h a)
    (by rw [RingHom.comp_apply,RingHom.comp_apply,polyChart_X,x])
  have w (a : K[X]) : f (polyChart c a) = g (polyChart c a) := DFunLike.congr_fun t a
  apply RingHom.ext
  intro z
  obtain ⟨a,b,rfl⟩ := normalForm c z
  rw [map_add,map_add,map_mul,map_mul,w,w,y]

end ThetaSquare.Quintic
