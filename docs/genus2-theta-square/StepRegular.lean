import DatumRegular

/-! Regular coordinate changes on the full common open. -/
noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K)
variable {A : Coord K T} {x : T} {d e : T → Datum c} {p : T → Aff c} {k : T → K}

theorem regular_slope (u : RegDatum c A x d) (v : RegFinite c A x p)
    (h : Usable c (d x) (p x)) :
    ∃ k : T → K, Loc A x k ∧ ∀ᶠ y in around A x, Slope c (d y) (p y) (k y) := by
  have a := u.a.eval 3 (fun y => by rw [(d y).two]; decide) v.fst
  have b := u.v.eval 2 (fun y => Nat.lt_succ_of_le (d y).small) v.fst
  rcases h with h|h
  · exact ⟨_,(v.snd.neg.sub b).div a h,(a.ne h).mono fun _ h => slope_left c _ _ h⟩
  · have w := u.w.eval 4 (fun y => by rw [((d y).cubic c).1]; decide) v.fst
    have ne := sub_ne_zero.mpr h
    exact ⟨_,w.div (b.sub v.snd) ne,((b.sub v.snd).ne ne).mono
      fun _ h => slope_right c _ _ (sub_ne_zero.mp h)⟩

theorem step_coeff {d e : Datum c} {p : Aff c} {k : K} (s : Step c d p k e) (n : ℕ) :
    e.a.coeff n =
      (cutPoly c d k).coeff (n+1) / c.f.leadingCoeff + p.val.1 * e.a.coeff (n+1) := by
  rw [s.cut,stem,mul_assoc,sub_mul,coeff_C_mul,coeff_sub,coeff_X_mul,coeff_C_mul,
    mul_div_cancel_left₀ _ (lead_ne c),sub_add_cancel]

theorem step_regular (u : RegDatum c A x d) (v : RegFinite c A x p) (r : Loc A x k)
    (g : ∀ᶠ y in around A x, Step c (d y) (p y) (k y) (e y)) :
    RegDatum c A x e := by
  have f : PolyLoc A x (fun y => cutPoly c (d y) (k y)) :=
    u.w.sub ((((Affine.const A x 2).mul r).C.mul u.v).add ((r.pow 2).C.mul u.a))
  have next (n : ℕ) (h : Loc A x (fun y => (e y).a.coeff (n+1))) :
      Loc A x (fun y => (e y).a.coeff n) :=
    (((f (n+1)).div (Affine.const A x _) (lead_ne c)).add (v.fst.mul h)).change
      (g.mono fun _ h => (step_coeff c h n).symm)
  have l := next 1 ((Affine.const A x 1).change (Eventually.of_forall fun y => by
    have s := (e y).monic.coeff_natDegree
    rw [(e y).two] at s
    exact s.symm))
  have a : PolyLoc A x (fun y => (e y).a) :=
    reg_quad _ (fun _ => (decode_quad c _).symm) (next 0 l) l
  have b := ((r.C.mul (a.sub u.a)).sub u.v).change
    (q := fun y => (e y).v) (g.mono fun _ h => h.line.symm)
  have stemLoc : PolyLoc A x (fun y => stem c (p y)) :=
    (PolyLoc.fixed A x (C c.f.leadingCoeff)).mul ((PolyLoc.fixed A x X).sub v.fst.C)
  refine ⟨a,b,?_⟩
  exact ((stemLoc.mul u.a).add ((((Affine.const A x 2).mul r.neg).C.mul b).add
    ((r.neg.pow 2).C.mul a))).change (g.mono fun _ h => (h.residual c).symm)

end ThetaSquare.Quintic
