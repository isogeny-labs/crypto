import SectionResidue
import OpenExt

/-! Residue maps for a scheme constructed in a single function field. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Functions
open Geometric
variable {X : TopCat} {F K : Type} [Field K] [Field F] (L : X → Subring F)
  (η : Generic X) (a : AffineCover (space L η))
  (b : K →+* ringOn L ⊤) {U : Opens X}

def evalAtPoint (p : Point (toField L η a b)) (h : place _ p ∈ U) :
    ringOn L U →+* K := openValue _ p h

theorem evalAt_constant (p : Point (toField L η a b)) (h : place _ p ∈ U) (r : K)
    (s : ringOn L U) (e : ∀ q : U, s.val q = (b r).val ⟨q.val,True.intro⟩) :
    evalAtPoint L η a b p h s = r := by
  have m : s = restrict L (show U ≤ ⊤ from le_top) (b r) :=
    Subtype.ext (funext e)
  rw [m]
  exact open_const L η a b p h r

theorem evalAt_unit (p : Point (toField L η a b)) {x : X} (m : place _ p = x) (h : x ∈ U)
    (s : ringOn L U) (n : evalAtPoint L η a b p (U := U) (m.symm ▸ h) s ≠ 0) :
    Chart.UnitAt (L x) (s.val ⟨_,h⟩) := by
  subst x
  exact open_nonzero L η a b p h s n

theorem evalAt_ext [IsAlgClosed K] [LocallyOfFiniteType (toField L η a b)]
    [AlgebraicGeometry.IsReduced (spaceScheme L η a)] {s t : ringOn L U}
    (e : ∀ p : Point (toField L η a b), ∀ h : place _ p ∈ U, evalAtPoint L η a b p h s =
      evalAtPoint L η a b p h t) : s = t :=
  openValue_ext (toField L η a b) (U := U) (a := s) (b := t) e

end ThetaSquare.Functions
