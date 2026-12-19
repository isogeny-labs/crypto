import AtInfinity

noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K)
variable {A : Coord K T} {x : T} {e : T → Datum c}

theorem regular_w (u : PolyLoc A x (fun y => (e y).a)) (v : PolyLoc A x (fun y => (e y).v))
    (n : ℕ) : Loc A x (fun y => ((e y).w c).coeff n) := by
  by_cases hn : n ≥ 3
  · by_cases he : n = 3
    · subst n
      apply (Affine.const A x c.f.leadingCoeff).change
      exact Eventually.of_forall fun y => by rw [← ((e y).cubic c).1]; exact ((e y).cubic c).2.symm
    · apply (Affine.const A x 0).change
      exact Eventually.of_forall fun y =>
        (coeff_eq_zero_of_natDegree_lt (by rw [((e y).cubic c).1]; omega)).symm
  have hv : Loc A x (fun y => if n = 0 then (e y).v.coeff 1 * (e y).v.coeff 1 else 0) := by
    by_cases j : n = 0
    · simp only [j,ite_true]; exact (v 1).mul (v 1)
    · simp only [j,ite_false]; exact Affine.const _ _ _
  simp_rw [coefficient_w c _ n]
  exact ((Affine.const A x _).sub hv).sub
    (((u 0).mul (regular_w u v (n+2))).add ((u 1).mul (regular_w u v (n+1))))
termination_by 3-n

theorem reg_from_low (a0 : Loc A x (fun y => (e y).a.coeff 0))
    (a1 : Loc A x (fun y => (e y).a.coeff 1))
    (v0 : Loc A x (fun y => (e y).v.coeff 0))
    (v1 : Loc A x (fun y => (e y).v.coeff 1)) : RegDatum c A x e := by
  have a : PolyLoc A x (fun y => (e y).a) :=
    reg_quad _ (fun _ => (decode_quad c _).symm) a0 a1
  have b : PolyLoc A x (fun y => (e y).v) :=
    (v0.C.add (v1.C.mul (PolyLoc.fixed A x X))).change
      (Eventually.of_forall fun _ => decode_lin c _)
  exact ⟨a,b,regular_w c a b⟩

theorem pivot_terms {t : K} {p q z : K[X]} (h : pivot c t * (q-p) = z) :
    q.coeff 0 = p.coeff 0 + z.coeff 0 / c.f.leadingCoeff ∧
    q.coeff 1 = p.coeff 1 + z.coeff 1 / c.f.leadingCoeff + t*(q.coeff 0-p.coeff 0) := by
  have l := lead_ne c
  rw [← h,pivot,mul_assoc,sub_mul,one_mul,mul_assoc (C t),coeff_C_mul,coeff_C_mul]
  simp [coeff_sub,coeff_C_mul,coeff_X_mul,l]
  ring

theorem reg_pivot {t : T → K} {p : K[X]} {q z : T → K[X]}
    (r : Loc A x t) (s : PolyLoc A x z)
    (h : ∀ᶠ y in around A x, pivot c (t y) * (q y - p) = z y) :
    Loc A x (fun y => (q y).coeff 0) ∧ Loc A x (fun y => (q y).coeff 1) := by
  have w (i : ℕ) := (Affine.const A x (p.coeff i)).add
    ((s i).div (Affine.const A x _) (lead_ne c))
  have a := (w 0).change (g := fun y => (q y).coeff 0)
    (h.mono fun _ e => (pivot_terms c e).1.symm)
  exact ⟨a,((w 1).add (r.mul (a.sub (Affine.const A x _)))).change
    (h.mono fun _ e => (pivot_terms c e).2.symm)⟩

end ThetaSquare.Quintic
