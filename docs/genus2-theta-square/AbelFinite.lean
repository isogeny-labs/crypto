import AbelWindows

/-! Finite-coordinate inverse for the Abel image in a one-point translate. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra

theorem closed_on_chart {z b : Pic c} {d : Datum c} (j : chart c b d = z)
    {A : Type} [CommRing A] [Algebra K A]
    (i : Spec (CommRingCat.of A) ⟶ scheme c) [IsOpenImmersion i]
    (a : i ≫ baseMap c = toField K A)
    {x y : A} (gen : PlaneGenerators K x y)
    {s t : Datum c → K} (r : Loc (datumRing c) d s) (u : Loc (datumRing c) d t)
    (h : ∀ᶠ e in around (datumRing c) d, ∀ p : Points c, abel c p = chart c b e →
      ∃ q : Point (toField K A),
        i (place _ q) = placeOf c p ∧ s e = asHom q x ∧ t e = asHom q y) :
    ClosedAbove c z := by
  subst z
  let D := fun w => readChart c (w+b)
  have w (v : Datum c → K) (k : Loc (datumRing c) d v) :
      JLoc c (chart c b d) (v ∘ D) :=
    local_chart c (k.change (Eventually.of_forall fun e =>
      congrArg v (read_chart c b e).symm))
  apply closed_recovery c i a gen (w s r) (w t u)
  rw [chart_near]
  simpa only [Function.comp_apply,D,read_chart] using h

theorem presents_of_value {p q : Aff c} {d : Datum c}
    (e : datumClass c d = pairSum c p q) : Presents c d p q := by
  have w := outside_datum c d
  rw [e] at w
  obtain ⟨a,g⟩ := presents_exists c p q ((out_pair c p q).mp w)
  exact datum_injective c ((g.value c).trans e.symm) ▸ g

omit [CharZero K] [IsAlgClosed K] in
theorem front_hom (p : Aff c) : asHom (fromHom (frontEval c p)) = frontEval c p := by
  apply AlgHom.ext
  intro x
  change (Spec.preimage (Spec.map (CommRingCat.ofHom (frontEval c p).toRingHom))) x = _
  rw [Spec.preimage_map]
  rfl

theorem abel_finite {z : Pic c} (n : z ≠ 0) : ClosedAbove c z := by
  obtain ⟨q,_,j⟩ := move_by_point c (Set.finite_singleton z) n.symm Set.finite_empty
  let d := readChart c (z + addr c q)
  let x := fun e : Datum c => -e.a.coeff 1 - q.val.1
  let y := fun e : Datum c => -e.v.eval (x e)
  have h := (datum_regular c).mp (regular_id (datumRing c) d)
  have r : Loc (datumRing c) d x := (h.a 1).neg.sub (Affine.const _ _ _)
  have u : Loc (datumRing c) d y :=
    ((h.v 0).add ((h.v 1).mul r)).neg.change
      (Eventually.of_forall fun e => congrArg Neg.neg (decode_eval c e (x e)).symm)
  apply closed_on_chart c (chart_read c (j z rfl)) (enterFirst c) (overFirst c)
    (front_generators c) r u
  apply Eventually.of_forall
  rintro e (_|p) w
  · have v := chart_out c (addr c q) e
    rw [← w,show abel c none = 0 from rfl,zero_add] at v
    exact (v ⟨some q,rfl⟩).elim
  have v := presents_of_value c (d := e) (p := p) (q := q) (eq_sub_iff_add_eq.mp w).symm
  have a : x e = p.val.1 := by unfold x; rw [(v.coeffs c).1]; ring
  refine ⟨fromHom (frontEval c p),place_front c p,?_,?_⟩
  · rw [front_hom,a]
    exact (Plane.eval_x _ _ _ _).symm
  · rw [front_hom,show y e = -e.v.eval (x e) from rfl,a,v.eval c,neg_neg]
    exact (Plane.eval_y _ _ _ _).symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.abel_finite
