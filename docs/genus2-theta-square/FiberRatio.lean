import TrivialFibers
import ColumnSlices

/-! A nonzero generator on a whole fiber is unique after normalization. -/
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

def ScalarsConstant (S : OverK K) : Prop :=
  ∀ a : FieldPoint S → K, (∀ p, ScalarAt a p) → ∀ p q, a p = a q

def Generates (L : PLine (S ⊗ T)) (g : FieldPoint (S ⊗ T) → K) (y : FieldPoint T) :=
  ∀ q : FieldPoint (S ⊗ T), q ≫ snd S T = y → L.RegularAt g q ∧ g q ≠ 0

theorem ratio_unique (k : ScalarsConstant S) {g h : FieldPoint (S ⊗ T) → K}
    (q : FieldPoint (S ⊗ T)) (x : FieldPoint S)
    (r : Generates L g (q ≫ snd S T)) (s : Generates L h (q ≫ snd S T)) :
    g q / g ((q ≫ snd S T) ≫ sliceLeft x) = h q / h ((q ≫ snd S T) ≫ sliceLeft x) := by
  let y := q ≫ snd S T
  let a (z : FieldPoint S) := g (z ≫ sliceAt y) / h (z ≫ sliceAt y)
  have e (z : FieldPoint S) : (z ≫ sliceAt y) ≫ snd S T = y := by rw [at_right,lift_snd]
  have d (z : FieldPoint S) : ScalarAt a z :=
    ((r _ (e z)).1.ratio (s _ (e z)).1 (s _ (e z)).2).comp (sliceAt y)
  have b := k a d (q ≫ fst S T) x
  unfold a y at b
  rw [at_right,at_right,pair_id] at b
  rw [at_left,div_eq_div_iff (r _ (lift_snd _ _)).2 (s _ (lift_snd _ _)).2,
    mul_comm (h q)]
  exact (div_eq_div_iff (s _ rfl).2 (s _ (lift_snd _ _)).2).mp b

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.ratio_unique
