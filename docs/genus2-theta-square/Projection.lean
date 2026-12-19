import GroupTopology
import Mathlib.RingTheory.Ideal.GoingUp

/-! Projection to the constant and linear coefficients of the monic quadratic. -/
noncomputable section
open Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def horizontal (i : Fin 2) (d : Datum c) := d.a.coeff i.val
def planeRing := generated (horizontal c)

theorem horizontal_mem (n : ℕ) (h : n < 2) :
    (fun d : Datum c => d.a.coeff n) ∈ planeRing c :=
  coord_mem (horizontal c) ⟨n,h⟩

theorem plane_sub : planeRing c ≤ datumRing c := by
  apply Algebra.adjoin_le
  rintro _ ⟨j,rfl⟩
  fin_cases j
  · exact coord_mem (fun i d => encode c d i) 0
  · exact coord_mem (fun i d => encode c d i) 1

theorem disc_mem : disc c ∈ planeRing c :=
  (planeRing c).sub_mem ((planeRing c).pow_mem (horizontal_mem c 1 (by decide)) 2)
    ((planeRing c).mul_mem ((planeRing c).algebraMap_mem 4) (horizontal_mem c 0 (by decide)))

theorem integral_plane {f : Datum c → K} (h : f ∈ planeRing c) :
    IsIntegral (planeRing c) f :=
  isIntegral_algebraMap (x := (⟨f,h⟩ : planeRing c))

theorem integral_constant (a : K) : IsIntegral (planeRing c) (fun _ : Datum c => a) :=
  integral_plane c ((planeRing c).algebraMap_mem a)

theorem integral_eval {f : Datum c → K} (h : IsIntegral (planeRing c) f) (p : K[X]) :
    IsIntegral (planeRing c) (fun d => p.eval (f d)) := by
  induction p using Polynomial.induction_on' with
  | add a b i j => simp only [eval_add]; exact i.add j
  | monomial n a => simp only [eval_monomial]; exact (integral_constant c a).mul (h.pow n)

variable [Nonempty (Datum c)]

theorem integral_root {u : Datum c → K} (h : ∀ d : Datum c, d.a.eval (u d) = 0) :
    IsIntegral (planeRing c) u := by
  let a : planeRing c := ⟨_,horizontal_mem c 0 (by decide)⟩
  let b : planeRing c := ⟨_,horizontal_mem c 1 (by decide)⟩
  refine ⟨X^2 + (C b * X + C a), (monic_X_pow _).add_of_left ?_,?_⟩
  · rw [degree_X_pow]
    apply degree_le_natDegree.trans_lt
    exact_mod_cast lt_of_le_of_lt (natDegree_add_le _ _)
      (max_lt (lt_of_le_of_lt (natDegree_C_mul_le _ _) (by simp)) (by simp) :
        max (C b * X).natDegree (C a).natDegree < 2)
  · rw [eval₂_add,eval₂_pow,eval₂_X,eval₂_add,eval₂_mul,eval₂_X,eval₂_C,eval₂_C]
    funext d
    change u d ^ 2 + (d.a.coeff 1 * u d + d.a.coeff 0) = 0
    have e := h d
    rw [← decode_quad c d] at e
    simp only [quad,eval_add,eval_mul,eval_pow,eval_C,eval_X] at e
    change d.a.coeff 0 + d.a.coeff 1 * u d + u d^2 = 0 at e
    linear_combination e

theorem integral_point (p : Datum c → Aff c)
    (r : ∀ d : Datum c, d.a.eval (p d).val.1 = 0) :
    IsIntegral (planeRing c) (fun d => (p d).val.1) ∧
    IsIntegral (planeRing c) (fun d => (p d).val.2) := by
  have a := integral_root c (u := fun d => (p d).val.1) r
  refine ⟨a,IsIntegral.of_pow zero_lt_two ?_⟩
  have e : (fun d => (p d).val.2) ^ 2 = fun d => c.f.eval (p d).val.1 :=
    funext fun d => (p d).property
  rw [e]
  exact integral_eval c a c.f

end ThetaSquare.Quintic
