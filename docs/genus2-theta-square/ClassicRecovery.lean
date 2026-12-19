import ClassicBasis

/-! The sheaf associated to a frame system has that very class. -/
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
variable [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left]

def evalAt (s : Sections.Sec L.toModule U) (i : atPoint p ∈ U) : K :=
  (show L.spaceOf U from s).val ⟨p,i⟩

def factor (p : FieldPoint S) : K :=
  L.evalAt (Fiber.center L.rank p).vec (Fiber.center L.rank p).mem

theorem eval_read (s : Sections.Sec L.toModule U) (i : atPoint p ∈ U) :
    L.evalAt s i = L.factor p * Fiber.read L.rank s p := by
  obtain ⟨V,k,l,_,j,r,e,g⟩ := Fiber.expand L.rank s i i
  have a := congrArg (fun t => L.evalAt t j) e
  change L.evalAt s i = openValue S.hom (toPoint S p) j r * L.factor p at a
  exact a.trans ((mul_comm _ _).trans (congrArg (L.factor p * ·) g))

theorem recover : Fiber.cls L.rank = L.cl := by
  symm
  apply Fiber.by_factor (a := L.factor)
  · intro q h
    obtain ⟨V,i,v⟩ := near_iff.mp (L.regular_frame q)
    have e : L.frame q q = _ := L.eval_read (L.realize _ v) i
    exact L.frame_ne _ _ (e.trans (mul_eq_zero_of_left h _))
  intro q
  obtain ⟨V,i,v⟩ := near_iff.mp (L.regular_frame q)
  let s := L.realize _ v
  refine ⟨_,_,Fiber.read_regular L.rank s i,Fiber.basis_ne L.rank
    (L.basis s fun _ => L.frame_ne _ _) i,L.frame_here q,?_⟩
  exact (mem_near i).mono fun _ h => L.eval_read s h

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.recover
