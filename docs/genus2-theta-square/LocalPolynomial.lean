import LocalMap
import Mathlib.Algebra.Polynomial.Eval.Degree
import Mathlib.Algebra.Polynomial.BigOperators

noncomputable section
open Filter Polynomial
namespace ThetaSquare.Affine
variable {K X ι : Type} [Field K]
variable {A : Coord K X} {x : X}

theorem Loc.sum (s : Finset ι) (f : ι → X → K) (h : ∀ i ∈ s, Loc A x (f i)) :
    Loc A x (fun y => ∑ i ∈ s, f i y) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp only [Finset.sum_empty]; exact const _ _ _
  | @insert i s hi ih =>
    simp only [Finset.sum_insert hi]
    exact (h i (by simp)).add (ih fun j hj => h _ (Finset.mem_insert_of_mem hj))

def PolyLoc (A : Coord K X) (x : X) (p : X → K[X]) :=
  ∀ n, Loc A x (fun y => (p y).coeff n)

variable {p q : X → K[X]} {b : X → K}

theorem PolyLoc.fixed (A : Coord K X) (x : X) (p : K[X]) :
    PolyLoc A x (fun _ => p) := fun _ => const _ _ _

theorem Loc.C (h : Loc A x b) : PolyLoc A x (fun y => Polynomial.C (b y)) := by
  intro n
  by_cases e : n = 0
  · simpa only [e,coeff_C_zero] using h
  · simp only [coeff_C,e,ite_false]
    exact const _ _ _

theorem PolyLoc.add (h : PolyLoc A x p) (k : PolyLoc A x q) :
    PolyLoc A x (fun y => p y + q y) := by
  intro n
  simp only [coeff_add]
  exact (h n).add (k n)

theorem PolyLoc.sub (h : PolyLoc A x p) (k : PolyLoc A x q) :
    PolyLoc A x (fun y => p y - q y) := by
  intro n
  simp only [coeff_sub]
  exact (h n).sub (k n)

theorem PolyLoc.mul (h : PolyLoc A x p) (k : PolyLoc A x q) :
    PolyLoc A x (fun y => p y * q y) := by
  intro n
  simp only [coeff_mul]
  exact Loc.sum (Finset.antidiagonal n) (fun i y => (p y).coeff i.1 * (q y).coeff i.2)
    (fun _ _ => (h _).mul (k _))

theorem PolyLoc.pow (h : PolyLoc A x p) (n : ℕ) : PolyLoc A x (fun y => p y ^ n) := by
  induction n with
  | zero => simp only [pow_zero]; exact fixed _ _ _
  | succ n ih => simp only [pow_succ]; exact ih.mul h

theorem PolyLoc.eval (h : PolyLoc A x p) (n : ℕ) (hn : ∀ y, (p y).natDegree < n)
    (hb : Loc A x b) : Loc A x (fun y => (p y).eval (b y)) := by
  have k := Loc.sum (Finset.range n) (fun i y => (p y).coeff i * b y ^ i)
    (fun i _ => (h i).mul (hb.pow i))
  apply k.change
  exact Eventually.of_forall fun y => by
    conv_rhs => rw [(p y).as_sum_range_C_mul_X_pow' (hn y)]
    simp [eval_finsetSum]

theorem PolyLoc.change (h : PolyLoc A x p) (e : ∀ᶠ y in around A x, p y = q y) :
    PolyLoc A x q :=
  fun n => (h n).change (e.mono fun _ h => congrArg (fun z : K[X] => z.coeff n) h)

end ThetaSquare.Affine
