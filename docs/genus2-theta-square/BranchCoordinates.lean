import BranchProducts

/-! Polynomial coordinates obtained by clearing the denominator of a branch move. -/
noncomputable section
open Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem tail_formula (x : K) (d : Datum c) :
    tailAt c x d = (d.w c).coeff 0 + (d.w c).coeff 1 * x + (d.w c).coeff 2 * x^2 +
      c.f.leadingCoeff * x^3 := by
  have h := congrArg (Polynomial.eval x) (decode_cube c d).symm
  simp only [cube,eval_add,eval_mul,eval_C,eval_pow,eval_X] at h
  exact h

theorem tail_mem (x : K) : tailAt c x ∈ datumRing c := by
  let v := fun i d => encode c d i
  let k := (datumRing c).algebraMap_mem
  convert (datumRing c).add_mem ((datumRing c).add_mem
    ((datumRing c).add_mem (coord_mem v 4) ((datumRing c).mul_mem (coord_mem v 5) (k x)))
    ((datumRing c).mul_mem (coord_mem v 6) (k (x^2)))) (k (c.f.leadingCoeff * x^3)) using 1
  exact funext (tail_formula c x)

theorem cross_mem (p q : Aff c) : crossValue c p q ∈ datumRing c := by
  let k := (datumRing c).algebraMap_mem
  convert (datumRing c).mul_mem ((datumRing c).add_mem ((datumRing c).add_mem
    ((datumRing c).mul_mem (root_mem c p.val.1) (tail_mem c q.val.1))
    ((datumRing c).mul_mem (root_mem c q.val.1) (tail_mem c p.val.1)))
    ((datumRing c).mul_mem ((datumRing c).mul_mem (k 2) (value_mem c p.val.1))
      (value_mem c q.val.1))) (k (gap c p q)⁻¹) using 1
  exact funext fun _ => div_eq_mul_inv _ _

variable {p q : Aff c} [CharZero K] [IsAlgClosed K]

theorem reciprocal_mer (h : p.val.2 = 0) :
    rootMer c p * slide c (addr c p) (rootMer c p) = constantJ c (tangentValue c p) := by
  have g := (gen_base c).and (gen_out c (addr c p))
  obtain ⟨z,u,v⟩ := g.exists
  apply (((rep_root c p u).mul c ((rep_root c p v).slide c (addr c p))).iff_eq c
    (rep_const c z _)).mpr
  exact g.mono fun _ t => branch_reciprocal c (kPoint_step c t.1 t.2) h

theorem cross_mer (h : p.val.2 = 0) (n : p.val.1 ≠ q.val.1) :
    rootMer c p * slide c (addr c p) (rootMer c q) = embedAt c 0 ⟨_,cross_mem c p q⟩ := by
  have g := (gen_base c).and (gen_out c (addr c p))
  obtain ⟨z,u,v⟩ := g.exists
  apply (((rep_root c p u).mul c ((rep_root c q v).slide c (addr c p))).iff_eq c
    (rep_base c _ u)).mpr
  exact g.mono fun _ t => branch_cross c (kPoint_step c t.1 t.2) h n

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cross_mer
