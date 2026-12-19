import InversePole
import AbelFinite

/-! The inverse coordinates are regular and recover W at the center. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
variable {p q : Aff c} {d : Datum c}

omit [IsAlgClosed K] in
theorem pole_center (h : Presents c d p q) (n : p.val.2 ≠ 0) :
    poleDen c p q d ≠ 0 ∧ AtBack c none (inverseU c p q d) (inverseV c p q d) := by
  have y : residueAt c p d ≠ 0 := by
    rw [residueAt,valueAt,h.eval c,sub_neg_eq_add,← two_mul]
    exact mul_ne_zero two_ne_zero n
  refine ⟨by simpa [poleDen,h.root c] using pow_ne_zero 2 y,Or.inl ⟨rfl,?_,?_⟩⟩
  · simp [inverseU,h.root c]
  · simp [inverseV,inverseUK,inverseU,h.root c]

omit [CharZero K] [IsAlgClosed K] in
theorem pole_regular (n : poleDen c p q d ≠ 0) :
    Loc (datumRing c) d (inverseU c p q) ∧ Loc (datumRing c) d (inverseV c p q) ∧
      ∀ᶠ e in around (datumRing c) d, poleDen c p q e ≠ 0 := by
  have g := (datum_regular c).mp (regular_id (datumRing c) d)
  have l := Affine.const (datumRing c) d c.f.leadingCoeff
  have a : Loc (datumRing c) d (rootAt c p.val.1) := global (root_mem c _)
  have b : Loc (datumRing c) d (residueAt c p) := global (residue_mem c p)
  have w : Loc (datumRing c) d (slopeOffset c p q) :=
    (g.w 2).add (Affine.const _ _ _)
  have f : Loc (datumRing c) d (poleDen c p q) := (b.pow 2).sub ((a.pow 2).mul w)
  have t : Loc (datumRing c) d (inverseU c p q) := (l.mul (a.pow 2)).div f n
  have u : Loc (datumRing c) d (inverseUK c p q) := ((l.mul a).mul b).div f n
  have r : Loc (datumRing c) d (fun e => backA c e (inverseU c p q e)) :=
    ((Affine.const _ _ 1).add ((g.a 1).mul t)).add ((g.a 0).mul (t.pow 2))
  have s : Loc (datumRing c) d (fun e => backV c e (inverseU c p q e)) :=
    (g.v 1).add ((g.v 0).mul t)
  exact ⟨t,(u.mul r).add ((t.pow 2).mul s),f.ne n⟩

theorem pole_on_image (h : Presents c d p q) (n : p.val.2 ≠ 0)
    (e : Datum c) (m : poleDen c p q e ≠ 0) (z : Points c)
    (r : abel c z = chart c (pairSum c p q) e) :
    AtBack c z (inverseU c p q e) (inverseV c p q e) := by
  have v := (eq_sub_iff_add_eq.mp r).symm
  cases z with
  | none =>
    rw [show abel c none = 0 from rfl,zero_add,← h.value c] at v
    rw [datum_injective c v]
    exact (pole_center c h n).2
  | some z =>
    have w := outside_datum c e
    rw [v] at w
    have t : datumClass c e - addr c p = addr c z + addr c q := by
      rw [v]
      change addr c z + (addr c p + addr c q) - _ = _
      abel
    have a := theta_step_out c z p q w
    obtain ⟨k,u⟩ := slope_exists c _ _ (subtract_one c (d := e) (p := p) (t.symm ▸ a))
    obtain ⟨b,g⟩ := step_exists c u
    have j : datumClass c b = pairSum c z q := by
      rw [g.value c]
      change datumClass c e + addr c (conjugate c p) = _
      rw [addr_bar,← sub_eq_add_neg,t]
      rfl
    exact pole_inverse c g (presents_of_value c j) m

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pole_on_image
