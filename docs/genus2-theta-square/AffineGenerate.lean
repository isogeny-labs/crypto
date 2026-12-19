import ClearLine

/-! Line sections over an affine open generate each fiber. -/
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
variable {a b : FieldPoint S → K} {U V : S.left.Opens}

theorem point_noetherian (S : OverK K) [LocallyOfFiniteType S.hom] [QuasiCompact S.hom] :
    NoetherianSpace (FieldPoint S) := by
  have : CompactSpace S.left := (quasiCompact_iff_compactSpace S.hom).mp inferInstance
  have := LocallyOfFiniteType.isLocallyNoetherian S.hom
  have : AlgebraicGeometry.IsNoetherian S.left := by constructor
  have : NoetherianSpace S.left := AlgebraicGeometry.IsNoetherian.noetherianSpace
  exact (show IsInducing (atPoint (S := S)) from ⟨rfl⟩).noetherianSpace

def pointSet {S : OverK K} (U : S.left.Opens) : Set (FieldPoint S) := {q | atPoint q ∈ U}

theorem pointSet_open (U : S.left.Opens) : IsOpen (pointSet (S := S) U) :=
  U.isOpen.preimage (at_continuous S)

theorem affine_generate [IsAlgClosed K] [LocallyOfFiniteType S.hom] [QuasiCompact S.hom]
    [AlgebraicGeometry.IsReduced S.left] (L : PLine S) (r : IsAffineOpen U) (i : atPoint p ∈ U) :
    ∃ v : FieldPoint S → K, v p ≠ 0 ∧ ∀ q, atPoint q ∈ U → L.RegularAt v q := by
  have := point_noetherian S
  obtain ⟨V,m,h⟩ := near_iff.mp (L.regular_frame p)
  obtain ⟨f,l,j⟩ := r.exists_basicOpen_le (V := V) ⟨_,m⟩ i
  obtain ⟨a,b,e⟩ := scalar_local (S := S) (U := U) f
  have nz (q : FieldPoint S) (k : atPoint q ∈ U) :
      a q ≠ 0 ↔ atPoint q ∈ S.left.basicOpen f := by
    rw [e q k]
    exact (openValue_ne _ _ _ _).symm
  let E := pointSet (S := S) U
  have t (q : FieldPoint S) (k : q ∈ E) := regular_one.mpr (b q k)
  obtain ⟨n,g⟩ := clear_open (pointSet_open U) (NoetherianSpace.isCompact E) t
    (fun q k y => h q (l ((nz q k).mp y)))
  rw [one_pow,one_mul] at g
  exact ⟨_,mul_ne_zero (pow_ne_zero n ((nz p i).mpr j)) (L.frame_ne _ _),g⟩

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.affine_generate
