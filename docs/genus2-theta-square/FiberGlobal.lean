import FiberTensor
import Ground

/-! The point description preserves the vector space of global sections. -/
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
variable (f : K →+* Sections.Ring (⊤ : S.left.Opens))
    (u : ∀ q : FieldPoint S, ∀ r : K, value S.hom (toPoint S q) (f r) = r)

omit [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left] in
include u in
theorem read_scale (r : K) (s : Sections.Sec M ⊤) (q : FieldPoint S) :
    read m (f r • s) q = r * read m s q := by
  rw [read_smul m _ _ (show atPoint q ∈ ⊤ from True.intro)]
  exact congrArg (· * _) ((DFunLike.congr_fun (openValue_top _ _ _) _).trans (u q r))

def globalEquiv (u : ∀ q : FieldPoint S, ∀ r : K, value S.hom (toPoint S q) (f r) = r) :
    (sectionsK f M : Type) ≃ₗ[K] (line m).globals := by
  let e : (sectionsK f M : Type) →ₗ[K] (line m).globals := {
    toFun s := ⟨read m (U := ⊤) s,fun q => read_regular _ _ True.intro⟩
    map_add' s t := Subtype.ext (funext fun _ => read_add m s t True.intro)
    map_smul' r s := Subtype.ext (funext fun q => read_scale m f u r s q) }
  refine LinearEquiv.ofBijective e ⟨?_,?_⟩
  · intro a b h
    exact read_ext m (U := ⊤) fun q _ => congrArg (fun z => z.val q) h
  intro v
  obtain ⟨s,h⟩ := read_exists m v.val (U := ⊤) fun q _ => v.property q
  exact ⟨s,Subtype.ext (funext fun q => h q True.intro)⟩

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.globalEquiv
