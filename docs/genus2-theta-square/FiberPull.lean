import FiberComparison

/-! Pullback of the scheme module has the pulled back point class. -/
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
open Scheme.Modules
variable (f : T ⟶ S)

theorem pull_res (i : V ≤ U) (s : Sections.Sec M U) :
    res _ (f.left.preimage_mono i) (pullSection f.left M U s) =
      pullSection f.left M V (res M i s) :=
  res_map i ((pullbackPushforwardAdjunction f.left).unit.app M) _

theorem pull_smul (r : Sections.Ring U) (s : Sections.Sec M U) :
    pullSection f.left M U (r • s) =
      (show Sections.Ring (f.left ⁻¹ᵁ U) from f.left.app U r) • pullSection f.left M U s :=
  map_smul (evalHom ((pullbackPushforwardAdjunction f.left).unit.app M) U) r _

def change (q : FieldPoint T) :=
  read (rank_pullback f.left m) (pullSection f.left M _ (center m (q ≫ f)).vec) q

theorem read_pull {q : FieldPoint T} (s : Sections.Sec M U) (h : atPoint (q ≫ f) ∈ U) :
    read (rank_pullback f.left m) (pullSection f.left M _ s) q =
      change m f q * read m s (q ≫ f) := by
  obtain ⟨V,k,l,_,b,r,e,g⟩ := expand m s h h
  have j : atPoint q ∈ f.left ⁻¹ᵁ V := b
  have d : openValue T.hom (toPoint T q) j (f.left.app V r) = read m s (q ≫ f) := by
    have a := openValue_app T.hom S.hom f.left (Over.w f) le_rfl (toPoint T q) j r
    rw [Scheme.Hom.appLE_eq_app] at a
    exact a.trans g
  let y := rank_pullback f.left m
  rw [← read_res y _ j (f.left.preimage_mono k),pull_res f k,e,pull_smul,read_smul y _ _ j,
    ← pull_res f l,read_res y _ j (f.left.preimage_mono l)]
  exact (congrArg (· * change m f q) d).trans (mul_comm _ _)

theorem class_pull : cls (rank_pullback f.left m) = PLine.along f (cls m) := by
  change (line (rank_pullback f.left m)).cl = (PLine.pull f (line m)).cl
  apply by_factor (a := change m f)
  · intro q
    exact basis_ne _ (pull_basis f.left (center m (q ≫ f)).basis) (center m (q ≫ f)).mem
  intro q
  let C := center m (q ≫ f)
  refine ⟨_,_,(read_regular m C.vec C.mem).comp f,basis_ne m C.basis C.mem,
    read_regular _ (pullSection f.left M _ C.vec) (p := q) C.mem,?_⟩
  have t : atPoint q ∈ f.left ⁻¹ᵁ C.patch := C.mem
  exact (mem_near t).mono fun p i => read_pull m f C.vec (q := p) i

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.class_pull
