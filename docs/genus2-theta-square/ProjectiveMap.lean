import QuinticCoordinates
import RationalCharts

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite MvPolynomial
open ThetaSquare.Functions ThetaSquare.Projective
namespace ThetaSquare.Quintic
attribute [local instance] MvPolynomial.gradedAlgebra
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology

def frontMap : Spec (CommRingCat.of (R c)) ⟶ P4 K :=
  toProj (homogeneousSubmodule (Fin 5) K) (front c) (variable_deg K 0) (by decide)
    (by rw [front_unit]; exact isUnit_one)

def backMap : Spec (CommRingCat.of (second c)) ⟶ P4 K :=
  toProj (homogeneousSubmodule (Fin 5) K) (back c) (variable_deg K 3) (by decide)
    (by rw [back_unit]; exact isUnit_one)

theorem toProjective_exists :
    ∃ m : scheme c ⟶ P4 K,
      enterFirst c ≫ m = frontMap c ∧ enterSecond c ≫ m = backMap c :=
  glued_map (stalkRing c) (genericPoint c) (cover c) (firstOpen c) (secondOpen c)
    (affineOpen c).isEmbedding.toHomeomorph (second_embedding c).isEmbedding.toHomeomorph
    (fun _ => rfl) (toCurve_ring c) (chart_union c) (front c) (back c) 0 3
    (front_unit c) (back_unit c) (scaleConstant c) (scaleVariable c)

/-- The five functions of pole order at most six define a scheme morphism. -/
def toProjective : scheme c ⟶ P4 K := (toProjective_exists c).choose

theorem finiteChart_map : enterFirst c ≫ toProjective c = frontMap c :=
  (toProjective_exists c).choose_spec.1

theorem infinityChart_map : enterSecond c ≫ toProjective c = backMap c :=
  (toProjective_exists c).choose_spec.2

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.toProjective
