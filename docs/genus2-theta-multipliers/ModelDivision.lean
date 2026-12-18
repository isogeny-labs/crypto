import ModelLeading

/-! Division by an odd integer on a smooth cubic, using a monic
    numerator and a denominator of strictly lower degree. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

variable (h : CurveData a b) {r s' : Ratio k} {i j : Int}

def Represents (r : Ratio k) (i : Int) : Prop :=
  ∀ x y (p : y*y = poly a b x),
    At (multiple h (.aff x y p) i) (r.num x) (r.den x)

theorem oneRep : Represents h Ratio.start 1 := by
  intro x y p
  change At (plus h (.aff x y p) .origin) x 1
  rw [right,At]
  exact ⟨Ne.symm Field.zero_ne_one,(Semiring.mul_one _).symm⟩

theorem twiceRep (f : Represents h r i) : Represents h (Ratio.dbl a b r) (i+i) := by
  intro x y p
  rw [linear]
  exact doubleAt h (f x y p)

theorem diffMul (P : Point a b) (e : i-j = 1) :
    plus h (multiple h P i) (opp (multiple h P j)) = P := by
  letI := group h
  change i • P - j • P = P
  rw [← IntModule.sub_zsmul,e,IntModule.one_zsmul]

theorem joinRep (f : Represents h r i) (g : Represents h s' j) (e : i-j = 1) :
    Represents h (Ratio.join a b r s') (i+j) := by
  intro x y p
  rw [linear]
  exact joinAt h (f x y p) (g x y p) p (diffMul h _ e)

theorem threeRep : Represents h (Ratio.third a b) 3 :=
  joinRep h (twiceRep h (oneRep h)) (oneRep h) (by decide)

theorem sevenRep : Represents h (Ratio.seventh a b) 7 :=
  joinRep h (twiceRep h (twiceRep h (oneRep h))) (threeRep h) (by decide)

theorem signs (p : y*y = poly a b x) (q : v*v = poly a b x) :
    y = v ∨ y = -v := by
  rcases Field.of_mul_eq_zero (show (y-v)*(y+v) = 0 by grind) with f|f <;> grind

theorem At.lift {P : Point a b} (e : At P X Z) (eq : X = x*Z)
    (p : y*y = poly a b x) : P = .aff x y p ∨ P = opp (.aff x y p) := by
  cases P with
  | origin =>
    rw [At] at e
    have := e.2
    rw [eq,e.1,Semiring.mul_zero] at this
    contradiction
  | aff u v q =>
    rw [At] at e
    have l := e.2
    have ne := (Field.of_mul_eq_zero (show (u-x)*Z = 0 by grind)).resolve_right e.1
    have ux : u = x := by grind
    subst u
    rcases signs q p with f|f
    · subst v; exact .inl rfl
    · subst v; exact .inr rfl

theorem dividePoint {n : Nat} (H : Closed k) (f : Represents h r i)
    (shape : r.Shape n u) (P : Point a b) : ∃ Q, multiple h Q i = P := by
  letI := group h
  cases P with
  | origin =>
    exact ⟨.origin,IntModule.zsmul_zero i⟩
  | aff x y p =>
    have eq := shape.num.minus (shape.den.scale x) (by omega)
    obtain ⟨t,ht⟩ := H.root eq (by omega) (Ne.symm Field.zero_ne_one)
    obtain ⟨w,hw⟩ := H.square (poly a b t)
    rcases (f t w hw).lift (by grind : r.num t = x*r.den t) p with e|e
    · exact ⟨.aff t w hw,e⟩
    · refine ⟨opp (.aff t w hw),?_⟩
      change i • -Point.aff t w hw = _
      rw [IntModule.zsmul_neg]
      exact (congrArg opp e).trans (twice _)

theorem divideThree (H : Closed k) (P : Point a b) :
    ∃ Q, multiple h Q 3 = P := dividePoint h H (threeRep h) (Ratio.three a b) P

theorem divideSeven (H : Closed k) (P : Point a b) :
    ∃ Q, multiple h Q 7 = P := dividePoint h H (sevenRep h) (Ratio.seven a b) P

#print axioms oneRep
#print axioms twiceRep
#print axioms diffMul
#print axioms joinRep
#print axioms threeRep
#print axioms sevenRep
#print axioms signs
#print axioms At.lift
#print axioms dividePoint
#print axioms divideThree
#print axioms divideSeven
end
end ThetaWitness.OrdinaryModel.Cubic
