import CurveValues
import OpenValues

/-! Residue of a rational section on a scheme with a common function field. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))

theorem scalar_pull (a : K →+* Γ(X, ⊤)) :
    scalar (X.toSpecΓ ≫ Spec.map (CommRingCat.ofHom a)) = a := by
  unfold scalar
  rw [Scheme.Hom.comp_appTop,Scheme.toSpecΓ_appTop,← Scheme.ΓSpecIso_inv_naturality_assoc,
    Iso.inv_hom_id,Category.comp_id]
  rfl

end ThetaSquare.Geometric

namespace ThetaSquare.Functions
open Geometric
variable {X : TopCat} {F K : Type} [Field K] [Field F] (L : X → Subring F)
  (η : Generic X) (a : AffineCover (space L η))
  (b : K →+* ringOn L ⊤)

theorem open_const {U : Opens X} (p : Point (toField L η a b))
    (h : place _ p ∈ U) (r : K) :
    openValue _ p h (restrict L (show U ≤ ⊤ from le_top) (b r)) = r := by
  let k := toField L η a b
  have e : scalar k = b := scalar_pull (X := spaceScheme L η a) b
  have t := openValue_restrict k p h (show U ≤ ⊤ from le_top) (b r)
  have w : openValue k p (show place k p ∈ ⊤ from True.intro) (b r) = value k p (b r) :=
    DFunLike.congr_fun (openValue_top k p _) _
  exact t.trans (w.trans ((congrArg (value k p) (DFunLike.congr_fun e.symm r)).trans
    (value_scalar k p r)))

theorem open_nonzero {U : Opens X} (p : Point (toField L η a b)) (h : place _ p ∈ U)
    (s : ringOn L U) (n : openValue _ p h s ≠ 0) :
    Chart.UnitAt (L (place _ p)) (s.val ⟨_,h⟩) := by
  let k := toField L η a b
  let S := spaceScheme L η a
  let W := S.basicOpen (U := U) s
  have m : place _ p ∈ W := (openValue_ne k p h s).mpr n
  have t : IsUnit (restrict L (show W ≤ U from S.basicOpen_le s) s) :=
    S.toRingedSpace.isUnit_res_basicOpen s
  have e := t.map (readAt L W ⟨_,m⟩)
  obtain ⟨v,hv⟩ := isUnit_iff_exists_inv.mp t
  have w : s.val ⟨_,h⟩ * v.val ⟨_,m⟩ = 1 := congrArg (readAt L W ⟨_,m⟩) hv
  exact ⟨e.ne_zero,by rw [inv_eq_of_mul_eq_one_right w]; exact v.property.2 ⟨_,m⟩⟩

end ThetaSquare.Functions
