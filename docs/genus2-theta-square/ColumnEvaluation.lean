import VectorGerms
import ColumnEquations

/-! Evaluate a regular vector in the fixed ambient space at the varying
point of the first factor. -/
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
variable {L : PLine (S ⊗ T)} {V : T.left.Opens}
namespace Columns
variable (C : Columns L V) {t : FieldPoint T} (h : atPoint t ∈ V)

def evaluateAt (u : FieldPoint T → C.Ambient) (i : C.I) (q : FieldPoint (S ⊗ T)) : K :=
  (u (q ≫ snd S T) i).val (q ≫ fst S T)

theorem evaluate_regular [Module.Finite K C.Ambient] {u : FieldPoint T → C.Ambient}
    (i : C.I) (p : FieldPoint (S ⊗ T)) (r : Varying.RegularVector u (p ≫ snd S T)) :
    (pull (fst S T) (C.target i)).RegularAt (C.evaluateAt u i) p := by
  let b := Module.finBasis K C.Ambient
  let v (j : Fin (Module.finrank K C.Ambient)) (q : FieldPoint (S ⊗ T)) :=
    b.coord j (u (q ≫ snd S T)) * (b j i).val (q ≫ fst S T)
  have a (j : Fin (Module.finrank K C.Ambient)) (_ : j ∈ Finset.univ) :
      (pull (fst S T) (C.target i)).RegularAt (v j) p :=
    (((b j i).property (p ≫ fst S T)).comp (fst S T)).scale
      ((r (b.coord j)).comp (snd S T))
  apply (regular_sum Finset.univ v a).congr
  apply Eventually.of_forall
  intro q
  have e := congrArg (C.coordAt i (q ≫ fst S T)) (b.sum_repr (u (q ≫ snd S T)))
  simp only [map_sum,map_smul,smul_eq_mul] at e
  exact e

end Columns
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Columns.evaluate_regular
