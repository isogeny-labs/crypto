import ModelRealized

/-! The characteristic power law. Use the actual characteristic,
    without any hypothesis on Frobenius as a map of points. -/
namespace ThetaWitness.OrdinaryModel.FrobField
open Lean.Grind
attribute [local instance] Semiring.natCast
variable {k : Type} [Field k] (x y : k)

def term : Nat → Nat → k
  | 0, 0 => 1
  | 0, _+1 => 0
  | n+1, 0 => y * term n 0
  | n+1, i+1 => y * term n (i+1) + x * term n i

theorem outside (n i : Nat) (gt : n < i) : term x y n i = 0 := by
  induction n generalizing i with
  | zero => cases i with
    | zero => omega
    | succ i => rfl
  | succ n ih =>
    cases i with
    | zero => omega
    | succ i =>
      rw [term,ih (i+1) (by omega),ih i (by omega)]
      grind

theorem edge (n : Nat) : term x y n 0 = y^n ∧ term x y n n = x^n := by
  induction n with
  | zero => simp only [term,Semiring.pow_zero, and_self]
  | succ n ih =>
    rw [term,term,outside x y n (n+1) (by omega),ih.1,ih.2,
      Semiring.pow_succ,Semiring.pow_succ]
    grind

/-- Multiply each term by its exponent of x. -/
theorem weighted (n i : Nat) :
    (↑(i+1):k) * term x y (n+1) (i+1) = (↑(n+1):k) * x * term x y n i := by
  induction n generalizing i with
  | zero =>
    cases i <;> simp only [term,Semiring.natCast_succ,Semiring.natCast_zero] <;> grind
  | succ n ih =>
    cases i with
    | zero =>
      have e := ih 0
      rw [Semiring.natCast_succ 0,Semiring.natCast_zero] at e
      rw [term.eq_4 x y (n+1) 0,term.eq_3,Semiring.natCast_succ 0,Semiring.natCast_zero,
        Semiring.natCast_succ (n+1)]
      grind
    | succ i =>
      have e := ih i
      have f := ih (i+1)
      rw [Semiring.natCast_succ (i+1)] at f
      have g := term.eq_4 x y n i
      rw [term.eq_4 x y (n+1) (i+1),Semiring.natCast_succ (i+1),
        Semiring.natCast_succ (n+1)]
      clear ih
      grind

def partialSum (n : Nat) : Nat → k
  | 0 => 0
  | i+1 => partialSum n i + term x y n i

theorem recur (n i : Nat) : partialSum x y (n+1) (i+1) =
    y * partialSum x y n (i+1) + x * partialSum x y n i := by
  induction i with
  | zero => simp only [partialSum,term]; grind
  | succ i ih =>
    rw [partialSum,ih,term,partialSum.eq_2 x y n (i+1),partialSum.eq_2 x y n i]
    grind

theorem expansion (n : Nat) : partialSum x y n (n+1) = (x+y)^n := by
  induction n with
  | zero => simp only [partialSum,term,Semiring.pow_zero]; grind
  | succ n ih =>
    rw [recur,partialSum,outside x y n (n+1) (by omega),ih,
      Semiring.pow_succ]
    grind

theorem characteristic {p : Nat} [IsCharP k p] (pos : 0 < p) :
    (x+y)^p = x^p+y^p := by
  cases p with
  | zero => omega
  | succ n =>
    have inner (i : Nat) (hi : i < n) : term x y (n+1) (i+1) = 0 := by
      have e := weighted x y n i
      have nz : (↑(i+1):k) ≠ 0 := by
        rw [Ne,IsCharP.natCast_eq_zero_iff (n+1),Nat.mod_eq_of_lt (by omega)]
        omega
      rw [(IsCharP.natCast_eq_zero_iff (n+1) (n+1)).mpr (Nat.mod_self _),
        Semiring.zero_mul,Semiring.zero_mul] at e
      exact (Field.of_mul_eq_zero e).resolve_left nz
    have onlyFirst (i : Nat) (hi : i ≤ n) : partialSum x y (n+1) (i+1) = y^(n+1) := by
      induction i with
      | zero => rw [partialSum,partialSum,(edge x y (n+1)).1]; grind
      | succ i ih => rw [partialSum,ih (by omega),inner i (by omega)]; grind
    rw [← expansion,partialSum,onlyFirst n (by omega),(edge x y (n+1)).2]
    grind

theorem nested (n m : Nat) : x^(n*m) = (x^n)^m := by
  induction m with
  | zero => rw [Nat.mul_zero,Semiring.pow_zero,Semiring.pow_zero]
  | succ m ih => rw [Nat.mul_succ,Semiring.pow_add,ih,Semiring.pow_succ]

abbrev primeSize := 1638609503

theorem add [IsCharP k primeSize] : (x+y)^size = x^size + y^size := by
  rw [show size = primeSize*primeSize by decide,nested,nested x,nested y,
      characteristic x y (p:=primeSize) (by decide),characteristic _ _ (p:=primeSize) (by decide)]


variable [IsCharP k primeSize]

theorem zero : (0:k)^size = 0 := by
  have f := add (0:k) 0
  rw [AddCommMonoid.add_zero] at f
  grind

theorem neg : (-x)^size = -(x^size) := by
  have f := add (-x) x
  rw [AddCommGroup.neg_add_cancel,zero] at f
  grind

theorem sub : (x-y)^size = x^size-y^size := by
  rw [AddCommGroup.sub_eq_add_neg,add,neg,AddCommGroup.sub_eq_add_neg]

theorem two : (2:k)^size = 2 := by
  have f := add (1:k) 1
  rw [Semiring.one_pow,show (1:k)+1=2 by grind] at f
  exact f

theorem inject : Function.Injective (fun t : k => t^size) := by
  intro x y eq
  change x^size = y^size at eq
  have e : (x-y)^size = 0 := by rw [sub,eq]; grind
  by_cases ne : x-y = 0
  · grind
  have f := congrArg (fun t : k => t^size) (Field.mul_inv_cancel ne)
  change ((x-y)*(x-y)⁻¹)^size = (1:k)^size at f
  rw [CommSemiring.mul_pow,e,Semiring.zero_mul,Semiring.one_pow] at f
  have nz : (↑(1:Nat):k) ≠ 0 := by
    rw [Ne,IsCharP.natCast_eq_zero_iff primeSize]
    decide
  rw [Semiring.natCast_one] at nz
  exact (nz f.symm).elim

#print axioms outside
#print axioms edge
#print axioms weighted
#print axioms recur
#print axioms expansion
#print axioms characteristic
#print axioms nested
#print axioms add
#print axioms zero
#print axioms neg
#print axioms sub
#print axioms two
#print axioms inject
end ThetaWitness.OrdinaryModel.FrobField
