import PicardDivisor

/-! Degree-zero divisor classes on geometric points. Both the quotient
    relation and addition on classes precede the use of chord sums. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}
variable {D₁ D₂ : Point a b → Int}

def linearEquivalence (a b : k) : Setoid (DivZero a b) where
  r D E := Principal (fun P => D.coeff P-E.coeff P)
  iseqv := {
    refl := fun _ => Principal.zero.congr fun _ => by omega
    symm := fun h => h.neg.congr fun _ => by omega
    trans := fun l r => (l.add r).congr fun _ => by omega }

abbrev PicZero (a b : k) := Quotient (linearEquivalence a b)

def classOf (D : DivZero a b) : PicZero a b := Quotient.mk _ D

theorem classEq (D E : DivZero a b) :
    classOf D = classOf E ↔ Principal (fun R => D.coeff R-E.coeff R) :=
  ⟨Quotient.exact,fun e => Quotient.sound (s:=linearEquivalence a b) (a:=D) (b:=E) e⟩

theorem coeffExt (D E : DivZero a b) (e : ∀ R, D.coeff R = E.coeff R) :
    classOf D = classOf E :=
  (classEq D E).mpr (Principal.zero.congr fun R => by rw [e R]; omega)

def picAdd : PicZero a b → PicZero a b → PicZero a b :=
  Quotient.lift₂ (fun D E => classOf (D.join E)) (by
    intro D E F G i j
    change Principal (fun R => D.coeff R-F.coeff R) at i
    change Principal (fun R => E.coeff R-G.coeff R) at j
    apply (classEq _ _).mpr
    apply (i.add j).congr
    intro R; rw [DivZero.coeffJoin,DivZero.coeffJoin]; omega)

def picNeg : PicZero a b → PicZero a b :=
  Quotient.lift (fun D => classOf D.flip) (by
    intro D E i
    change Principal (fun R => D.coeff R-E.coeff R) at i
    apply (classEq _ _).mpr
    apply i.neg.congr
    intro R; rw [DivZero.coeffFlip,DivZero.coeffFlip]; omega)

def abel (P : Point a b) := classOf (DivZero.single P)

variable (H : Closed k) (h : CurveData a b)

def sumClass (H : Closed k) (h : CurveData a b) : PicZero a b → Point a b :=
  Quotient.lift (DivZero.total h) (fun D E => (DivZero.compare H h D E).mp)

theorem sumAbel (P : Point a b) : sumClass H h (abel P) = P := DivZero.totalSingle h P

theorem abelSum (x : PicZero a b) : abel (sumClass H h x) = x := by
  refine Quotient.inductionOn x ?_
  intro D
  exact (classEq _ _).mpr ((DivZero.compare H h _ _).mpr (DivZero.totalSingle h (D.total h)))

theorem sumAddition (u v : PicZero a b) :
    sumClass H h (picAdd u v) = plus h (sumClass H h u) (sumClass H h v) :=
  Quotient.inductionOn₂ u v (DivZero.totalJoin h)

theorem sumNegation (u : PicZero a b) :
    sumClass H h (picNeg u) = opp (sumClass H h u) :=
  Quotient.inductionOn u (DivZero.totalFlip h)

include H in
theorem abelAddition (P Q : Point a b) : abel (plus h P Q) = picAdd (abel P) (abel Q) := by
  have e := abelSum H h (picAdd (abel P) (abel Q))
  rw [sumAddition,sumAbel,sumAbel] at e
  exact e

include H h in
theorem abelNegation (P : Point a b) : abel (opp P) = picNeg (abel P) := by
  have e := abelSum H h (picNeg (abel P))
  rw [sumNegation,sumAbel] at e
  exact e

#print axioms classEq
#print axioms coeffExt
#print axioms sumAbel
#print axioms abelSum
#print axioms sumAddition
#print axioms sumNegation
#print axioms abelAddition
#print axioms abelNegation
end
end ThetaWitness.OrdinaryModel.Cubic
