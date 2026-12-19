import ClassicRecovery
import ModulePic

/-! Comparison with the entire group of line bundles on a reduced
scheme locally of finite type over the field. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open ThetaSquare.Sections Opposite
namespace Fiber
variable {M N : S.left.Modules} {U V W : S.left.Opens}
variable (m : RankOne M) (n : RankOne N)
variable [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left]

theorem cls_eq : cls m = cls n ↔ Nonempty (M ≅ N) :=
  ⟨iso_of_class m n,fun ⟨e⟩ => class_of_iso m n e⟩

def realizeClass (S : OverK K) : LineClasses S.left → PLine.Classes S :=
  Quotient.lift (fun x : {M : S.left.Modules // RankOne M} => cls x.property)
    fun x y h => class_of_iso (S := S) x.property y.property
      (show Nonempty (x.val ≅ y.val) from h).some

variable (S) in
def comparison : LineClasses S.left ≃ PLine.Classes S := by
  refine Equiv.ofBijective (realizeClass S) ⟨?_,?_⟩
  · intro x y
    obtain ⟨⟨M,m⟩,rfl⟩ := Quotient.exists_rep x
    obtain ⟨⟨N,n⟩,rfl⟩ := Quotient.exists_rep y
    exact fun h => (lineClass_eq M N m n).mpr (iso_of_class (S := S) m n h)
  intro d
  obtain ⟨L,rfl⟩ := PLine.all_classes d
  exact ⟨lineClass _ L.rank,L.recover⟩

theorem comparison_eq : comparison S (lineClass M m) = cls m := rfl

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.comparison
