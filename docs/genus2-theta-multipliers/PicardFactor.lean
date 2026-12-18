import PicardRelative

/-! Pullback of classes between conjugate equations. The order at
    every point is the characteristic, including at the origin. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}
open FrobField (primeSize)
variable {a' b' : k} [IsCharP k primeSize]

variable (H : Closed k) (ha : a^primeSize = a') (hb : b^primeSize = b')

def pre (H : Closed k) (ha : a^primeSize = a') (hb : b^primeSize = b') (P : Point a' b') :=
  (relativeOnto ha hb H P).choose

include H ha hb
theorem preEq (P : Point a' b') (Q : Point a b) :
    pre H ha hb P = Q ↔ P = relative a' b' Q := by
  have e : relative a' b' (pre H ha hb P) = P := (relativeOnto ha hb H P).choose_spec
  exact ⟨fun h => by rw [← h,e],fun h => relativeInj ha hb (e.trans h)⟩

def factorPull (H : Closed k) (ha : a^primeSize = a') (hb : b^primeSize = b') :
    PicZero a' b' → PicZero a b :=
  picPull (raisesP ha hb) (pre H ha hb) (preEq H ha hb)

theorem factorOrder (h : CurveData a b) (P : Point a b) (i : Int) :
    OrderAt P (substitute primeSize (param (relative a' b' P))) i ↔ i = p :=
  ramification (raisesP ha hb) H h P i

theorem factorNorm (h : CurveData a b) (P : Point a b) :
    factorPull H ha hb (abel (relative a' b' P)) = abel (times h P primeSize) := by
  have z : pre H ha hb .origin = .origin := (preEq H ha hb _ _).mpr rfl
  have e := imageSingle (pre H ha hb) primeSize z h (relative a' b' P)
  rw [(preEq H ha hb _ _).mpr rfl] at e
  apply (classEq (inverseImage (pre H ha hb) primeSize (.single (relative a' b' P))) _).mpr
  apply (DivZero.compare H h _ _).mpr
  rw [e,DivZero.totalSingle]

omit H in
theorem relativeOpp (P : Point a b) :
    relative a' b' (opp P) = opp (relative a' b' P) := by
  cases P with
  | origin => rfl
  | aff x y e =>
    rw [opp,relativeAff ha hb,relativeAff ha hb,opp]
    simp only [negP]

theorem factorSigned (h : CurveData a b) (P : Point a b) :
    factorPull H ha hb (abel (opp (relative a' b' P))) = abel (opp (times h P primeSize)) := by
  rw [← relativeOpp ha hb,factorNorm H ha hb h]
  letI := group h
  have e : (primeSize:Int) • (-P) = -((primeSize:Int) • P) :=
    IntModule.zsmul_neg _ _
  exact congrArg abel e

theorem factorSquare (h : CurveData a b) (ua : a'^primeSize = a) (ub : b'^primeSize = b)
    (P : Point a b) :
    factorPull H ha hb (factorPull H ua ub (abel (powerMap P))) =
      abel (times h P size) := by
  have d := relativeData ha hb H h
  rw [← relativeSquare ha hb P,factorNorm H ua ub d,← relativeTimes ha hb h d,
    factorNorm H ha hb h]
  letI := group h
  have e : (size:Int) • P = (primeSize:Int) • ((primeSize:Int) • P) := by
    rw [← IntModule.mul_zsmul]
    rfl
  exact congrArg abel e.symm

#print axioms preEq
#print axioms factorOrder
#print axioms factorNorm
#print axioms relativeOpp
#print axioms factorSigned
#print axioms factorSquare
end
end ThetaWitness.OrdinaryModel.Cubic
