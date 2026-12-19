import ClassicModule

/-! Scalar-valued regular germs on all points glue in the structure sheaf. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open ThetaSquare.Sections Opposite TopCat
namespace PLine
variable (L : PLine S) {U V : S.left.Opens}
attribute [local instance] action

open scoped Classical in
def extendByZero (s : L.spaceOf U) (q : FieldPoint S) : K :=
  if i : atPoint q ∈ U then s.val ⟨q,i⟩ else 0

theorem extend_eq (s : L.spaceOf U) (q : FieldPoint S) (i : atPoint q ∈ U) :
    L.extendByZero s q = s.val ⟨q,i⟩ := dite_eq_left i

theorem extend_regular (s : L.spaceOf U) (i : atPoint p ∈ U) :
    L.RegularAt (L.extendByZero s) p := by
  obtain ⟨a,h,e⟩ := s.property p i
  apply h.congr
  filter_upwards [e,mem_near i] with q w j
  exact (w j).trans (L.extend_eq s q j).symm

theorem unit_rank (S : OverK K) : RankOne (ThetaSquare.trivial S.left) :=
  rankOne_of_local fun _ => ⟨⊤,True.intro,⟨(unit_basis ⊤).iso⟩⟩

theorem scalar_section [IsAlgClosed K] [LocallyOfFiniteType S.hom]
    [AlgebraicGeometry.IsReduced S.left] (a : FieldPoint S → K)
    (h : ∀ q, atPoint q ∈ U → ScalarAt a q) :
    ∃ r : Γ(S.left, U), ∀ q (i : atPoint q ∈ U),
      openValue S.hom (toPoint S q) i r = a q := by
  let m := unit_rank S
  let u : Sections.Sec (ThetaSquare.trivial S.left) U := (1 : Sections.Ring U)
  obtain ⟨s,b⟩ := Fiber.read_exists m (U := U) (fun q => a q * Fiber.read m u q)
    fun q i => (Fiber.read_regular m u i).scale (h q i)
  obtain ⟨r,e⟩ := (unit_basis U).here.surjective s
  refine ⟨r,fun q i => ?_⟩
  have t : r • u = s := e
  have d := b q i
  rw [← t,Fiber.read_smul m r u i] at d
  exact mul_right_cancel₀ (Fiber.basis_ne m (unit_basis U) i) d

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.scalar_section
