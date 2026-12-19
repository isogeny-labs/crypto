import PointSections

/-! Classes modulo a nowhere vanishing section. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
namespace PLine
variable {L M : PLine S} {v w : FieldPoint S → K}

def neutral (S : OverK K) : Subgroup (PLine S) where
  carrier := {N | ∃ u ∈ N.globals, ∀ x, u x ≠ 0}
  one_mem' := ⟨fun _ => 1,fun _ => regular_one.mpr (scalar_const 1),fun _ => one_ne_zero⟩
  mul_mem' := by
    rintro _ _ ⟨a,h,i⟩ ⟨b,j,k⟩
    exact ⟨_,fun p => (h p).mul (j p),fun p => mul_ne_zero (i p) (k p)⟩
  inv_mem' := by
    rintro N ⟨a,h,i⟩
    refine ⟨fun x => 1 / a x,fun p => ?_,fun p => div_ne_zero one_ne_zero (i p)⟩
    rw [← one_div N]
    exact (regular_one.mpr (scalar_const 1)).div (h p) (i p)

abbrev Classes (S : OverK K) := Additive (PLine S ⧸ neutral S)

def cl (L : PLine S) : Classes S := Additive.ofMul (QuotientGroup.mk' _ L)

@[simp] theorem cl_one : cl (1 : PLine S) = 0 := rfl
@[simp] theorem cl_mul (L M : PLine S) : cl (L*M) = cl L + cl M := rfl
@[simp] theorem cl_div (L M : PLine S) : cl (L/M) = cl L - cl M := rfl
@[simp] theorem cl_inv (L : PLine S) : cl L⁻¹ = -cl L := rfl

theorem class_zero : cl L = 0 ↔ ∃ u ∈ L.globals, ∀ x, u x ≠ 0 :=
  QuotientGroup.eq_one_iff L

theorem class_equal : cl L = cl M ↔ ∃ u ∈ (L/M).globals, ∀ x, u x ≠ 0 :=
  QuotientGroup.eq_iff_div_mem

def along (f : S ⟶ T) : Classes T →+ Classes S :=
  MonoidHom.toAdditive (QuotientGroup.map _ _ (pull f) (by
    rintro N ⟨u,h,n⟩
    exact ⟨_,fun q => (h (q ≫ f)).comp f,fun q => n (q ≫ f)⟩))

theorem cl_pull (f : S ⟶ T) (N : PLine T) : cl (pull f N) = along f (cl N) := rfl

theorem all_classes (d : Classes S) : ∃ L, cl L = d :=
  QuotientGroup.mk'_surjective _ d.toMul

theorem along_comp (f : S ⟶ T) (g : T ⟶ B) (d : Classes B) :
    along f (along g d) = along (f ≫ g) d := by
  obtain ⟨N,rfl⟩ := all_classes d
  exact congrArg cl (pull_comp f g N)

theorem along_id (d : Classes S) : along (𝟙 _) d = d := by
  obtain ⟨N,rfl⟩ := all_classes d
  exact congrArg cl (pull_id N)

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.class_equal
