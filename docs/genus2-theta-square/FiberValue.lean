import PointEquivalence
import BasisCriterion

/-! Scalar coordinates of sheaf sections at a classical point. -/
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

structure Center (M : S.left.Modules) (p : FieldPoint S) where
  patch : S.left.Opens
  mem : atPoint p ∈ patch
  vec : Sections.Sec M patch
  basis : Basis M patch vec

def center (q : FieldPoint S) : Center M q :=
  Classical.choice (show Nonempty (Center M q) from by
    obtain ⟨U,i,s,h⟩ := near_basis m (atPoint q)
    exact ⟨⟨U,i,s,h⟩⟩)

def coeff (q : FieldPoint S) {V : S.left.Opens} (i : V ≤ (center m q).patch)
    (s : Sections.Sec M V) : Sections.Ring V :=
  ((center m q).basis.iso.symm.app V i) s

theorem coeff_res (i : V ≤ (center m p).patch) (j : W ≤ V) (s : Sections.Sec M V) :
    coeff m p (j.trans i) (res M j s) = remap j (coeff m p i s) :=
  (center m p).basis.iso.symm.natural j i s

open scoped Classical in
def read (s : Sections.Sec M U) (q : FieldPoint S) : K :=
  if i : atPoint q ∈ U then
    let V := U ⊓ (center m q).patch
    openValue S.hom (toPoint S q) (show atPoint q ∈ V from ⟨i,(center m q).mem⟩)
      (coeff m q inf_le_right (res M (show V ≤ U from inf_le_left) s))
  else 0

theorem read_on (s : Sections.Sec M U) (j : atPoint p ∈ V) (k : V ≤ U)
    (i : V ≤ (center m p).patch) :
    read m s p = openValue S.hom (toPoint S p) j (coeff m p i (res M k s)) := by
  rw [read,dite_eq_left (k j)]
  let l := le_inf k i
  let h : U ⊓ (center m p).patch ≤ U := inf_le_left
  let t : U ⊓ (center m p).patch ≤ (center m p).patch := inf_le_right
  have e := openValue_restrict S.hom (toPoint S p) j l (coeff m p t (res M h s))
  refine e.symm.trans (congrArg (openValue S.hom (toPoint S p) j) ?_)
  exact (coeff_res m t l _).symm.trans (congrArg (coeff m p i) (res_res h l s))

theorem read_res (s : Sections.Sec M U) (j : atPoint p ∈ V) (k : V ≤ U) :
    read m (res M k s) p = read m s p := by
  have e : atPoint p ∈ V ⊓ (center m p).patch := ⟨j,(center m p).mem⟩
  let w : V ⊓ (center m p).patch ≤ V := inf_le_left
  rw [read_on m _ e w inf_le_right,read_on m s e (w.trans k) inf_le_right,res_res]

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.read_res
