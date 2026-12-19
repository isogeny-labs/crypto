import Expansion
import ThetaClosure

noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def rootAt (x : K) (d : Datum c) := d.a.eval x
def valueAt (x : K) (d : Datum c) := d.v.eval x
def tailAt (x : K) (d : Datum c) := (d.w c).eval x

theorem root_formula (x : K) (d : Datum c) :
    rootAt c x d = d.a.coeff 0 + d.a.coeff 1 * x + x^2 := by
  have h := congrArg (Polynomial.eval x) (decode_quad c d).symm
  simp only [quad,eval_add,eval_mul,eval_C,eval_pow,eval_X] at h
  exact h

theorem root_mem (x : K) : rootAt c x ∈ datumRing c := by
  convert (datumRing c).add_mem
    ((datumRing c).add_mem (plane_sub c (horizontal_mem c 0 (by decide)))
      ((datumRing c).mul_mem (plane_sub c (horizontal_mem c 1 (by decide)))
        ((datumRing c).algebraMap_mem x))) ((datumRing c).algebraMap_mem (x^2)) using 1
  exact funext (root_formula c x)

theorem value_mem (x : K) : valueAt c x ∈ datumRing c := by
  let v := fun i d => encode c d i
  convert (datumRing c).add_mem (coord_mem v 2)
    ((datumRing c).mul_mem (coord_mem v 3) ((datumRing c).algebraMap_mem x)) using 1
  exact funext fun d => decode_eval c d x

theorem tail_reg (x : K) (d : Datum c) : Loc (datumRing c) d (tailAt c x) :=
  ((datum_regular c).mp (regular_id _ d)).w.eval 4
    (fun z => by rw [((id z).cubic c).1]; decide) (Affine.const _ _ _)

theorem eval_identity (x : K) (d : Datum c) :
    c.f.eval x - valueAt c x d ^ 2 = rootAt c x d * tailAt c x d := by
  unfold valueAt rootAt tailAt
  rw [← eval_pow,← eval_sub,d.factor,eval_mul]

theorem datum_noetherian : IsNoetherianRing (datumRing c) := by
  unfold datumRing generated
  rw [Algebra.adjoin_range_eq_range_aeval]
  let v := fun i d => encode c d i
  exact isNoetherianRing_of_surjective (MvPolynomial (Fin 7) K) _
    (MvPolynomial.aeval v).rangeRestrict.toRingHom (MvPolynomial.aeval v).rangeRestrict_surjective

variable {d : Datum c} {e t : Datum c → K}

theorem expansion_w
    (a : ∀ i, i < 2 → Expansion (datumRing c) d e t (fun z => z.a.coeff i))
    (b : Expansion (datumRing c) d e t (fun z => z.v.coeff 1))
    (n : ℕ) : Expansion (datumRing c) d e t (fun z => (z.w c).coeff n) := by
  by_cases hn : n ≥ 3
  · by_cases he : n = 3
    · subst n
      apply (Expansion.fixed _ _ _ _ c.f.leadingCoeff).change
      intro z
      rw [← (z.cubic c).1]
      exact (z.cubic c).2
    · apply (Expansion.fixed _ _ _ _ 0).change
      exact fun z => coeff_eq_zero_of_natDegree_lt (by rw [(z.cubic c).1]; omega)
  have hv : Expansion (datumRing c) d e t
      (fun z => if n = 0 then z.v.coeff 1 * z.v.coeff 1 else 0) := by
    by_cases j : n = 0
    · simp only [j,ite_true]; exact b.mul b
    · simp only [j,ite_false]; exact Expansion.fixed _ _ _ _ _
  simp_rw [coefficient_w c _ n]
  exact ((Expansion.fixed _ _ _ _ _).sub hv).sub
    (((a 0 (by decide)).mul (expansion_w a b (n+2))).add
      ((a 1 (by decide)).mul (expansion_w a b (n+1))))
termination_by 3-n

end ThetaSquare.Quintic
