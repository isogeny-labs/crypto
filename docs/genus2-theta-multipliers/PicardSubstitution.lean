import PicardClasses

/-! Pullback of rational functions by coordinate power maps.
    The parameters themselves pull back to corresponding powers. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}

theorem Almost.preimage {α : Type} {p : α → Prop} (s : Almost p)
    (u : α → α) (inj : Function.Injective u) : Almost (fun x => p (u x)) := by
  obtain ⟨l,h⟩ := s
  have q : Almost (fun x => u x ∉ l) := by
    clear h
    induction l with
    | nil => exact .all (by simp)
    | cons x l ih =>
      by_cases r : ∃ y, u y = x
      · obtain ⟨y,rfl⟩ := r
        exact (ih.and (.away y)).mono fun t e m => by
          rcases List.mem_cons.mp m with eq|w
          · exact e.2 (inj eq)
          exact e.1 w
      exact ih.mono fun t e m => by
        rcases List.mem_cons.mp m with eq|w
        · exact r ⟨_,eq⟩
        exact e w
  exact q.mono fun t v => h _ v

def substitute (n : Nat) (f : k → k → k) := fun x y => f (x^n) (y^n)

theorem PlanePoly.substitute (n : Nat) (p : PlanePoly f) : PlanePoly (substitute n f) := by
  induction p with
  | const c => exact .const _
  | left => exact PlanePoly.left.power n
  | right => exact PlanePoly.right.power n
  | sum _ _ l r => exact l.sum r
  | times _ _ l r => exact l.times r

theorem powerInv (nz : x ≠ 0) (n : Nat) : (x⁻¹)^n = (x^n)⁻¹ := by
  have e := congrArg (fun s : k => s^n) (Field.mul_inv_cancel nz)
  change (x*x⁻¹)^n = (1:k)^n at e
  rw [CommSemiring.mul_pow,Semiring.one_pow] at e
  have := Field.mul_inv_cancel (powerNonzero nz n)
  grind

theorem powerInt (x : k) (n : Nat) (i : Int) :
    (x^n)^i = x^((n:Int)*i) := by
  have pos (m : Nat) : (x^n)^(m:Int) = x^((n:Int)*(m:Int)) := by
    rw [← Int.natCast_mul,Field.zpow_natCast,Field.zpow_natCast,FrobField.nested]
  cases i with
  | ofNat m => exact pos m
  | negSucc m =>
    rw [show Int.negSucc m = -((m+1:Nat):Int) by omega,Int.mul_neg,
      Field.zpow_neg,Field.zpow_neg,pos]


variable {a' b' : k} {φ : Point a b → Point a' b'}

/-- A point map presented by raising both affine coordinates to the
    same additive power, with possibly different target coefficients. -/
structure Raises (φ : Point a b → Point a' b') (n : Nat) : Prop where
  zero : (0:k)^n = 0
  sub : ∀ x y : k, (x-y)^n = x^n-y^n
  inj : Function.Injective (fun x : k => x^n)
  origin : φ .origin = .origin
  image : ∀ {x y : k} (p : y*y = poly a b x), ∃ q, φ (.aff x y p) = .aff (x^n) (y^n) q

theorem raisesQ [IsCharP k FrobField.primeSize] (ha : a^size = a) (hb : b^size = b) :
    Raises (powerMap (a:=a) (b:=b)) size :=
  ⟨FrobField.zero,fun x y => FrobField.sub x y,FrobField.inject,rfl,fun p => ⟨_,onCurve ha hb p⟩⟩

variable (d : Raises φ n)
include d

theorem Generic.pull {p : k → k → Prop} (q : Generic a' b' p) :
    Generic a b (fun x y => p (x^n) (y^n)) :=
  Almost.mono (Almost.preimage q _ d.inj)
    fun _ h _ e => h _ (d.image e).choose

theorem NonzeroRatio.pull (q : NonzeroRatio a' b' f) : NonzeroRatio a b (substitute n f) := by
  obtain ⟨h,L,R,l,r,j,e⟩ := q
  exact ⟨Generic.pull d h,_,_,l.substitute n,r.substitute n,Generic.pull d j,e.pull d⟩

theorem valuePower (P : Point a b) (L : k → k → k) :
    valueAt P (substitute n L) = valueAt (φ P) L := by
  cases P with
  | origin => simp only [d.origin,valueAt,substitute,d.zero]
  | aff x y p => rw [(d.image p).choose_spec]; rfl

theorem chartPower (P : Point a b) (L : k → k → k) (x y : k) (nz : y ≠ 0) :
    localChart P (substitute n L) x y = localChart (φ P) L (x^n) (y^n) := by
  cases P with
  | origin => simp only [d.origin,localChart,substitute,CommSemiring.mul_pow,powerInv nz]
  | aff u v p => rw [(d.image p).choose_spec]; rfl

theorem parameterPower (P : Point a b) (x y : k) (nz : y ≠ 0) :
    param (φ P) (x^n) (y^n) = (param P x y)^n := by
  cases P with
  | origin => simp only [d.origin,param,CommSemiring.mul_pow,powerInv nz]
  | aff u v p =>
    rw [(d.image p).choose_spec]
    by_cases e : v = 0
    · simp only [param,e,d.zero,ite_true]
    simp only [param,ite_eq_right (powerNonzero e n),ite_eq_right e,d.sub]

theorem OrderAt.pull (e : OrderAt (φ P) f i) :
    OrderAt P (substitute n f) ((n:Int)*i) := by
  obtain ⟨L,R,l,r,u,v,w⟩ := e
  refine ⟨_,_,l.substitute n,r.substitute n,by rw [valuePower d]; exact u,
    by rw [valuePower d]; exact v,
    ((w.pull d).and (Generic.ordinate a b)).mono fun x y _ m => ?_⟩
  rw [chartPower d _ _ _ _ m.2,chartPower d _ _ _ _ m.2,
    ← powerInt (param P x y),← parameterPower d _ _ _ m.2]
  exact m.1

#print axioms Almost.preimage
#print axioms PlanePoly.substitute
#print axioms powerInv
#print axioms powerInt
#print axioms raisesQ
#print axioms Generic.pull
#print axioms NonzeroRatio.pull
#print axioms valuePower
#print axioms chartPower
#print axioms parameterPower
#print axioms OrderAt.pull
end
end ThetaWitness.OrdinaryModel.Cubic
