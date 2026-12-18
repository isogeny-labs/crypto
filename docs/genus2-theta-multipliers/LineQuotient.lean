import LineSecant

/-! Compare the two secants and the normalized isomorphism at each
    finite point outside the support and its inverse translate. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b) {D : DivZero a b} {A B R S T : Point a b}

def Eligible (A B P : Point a b) :=
  proper A (plus h (opp P) B) ∧ proper B (plus h (opp P) A) ∧ (diffDiv A B).coeff P = 0

theorem secantDiff (t : Eligible h A B P) (R : Point a b) :
    ∃ i j, OrderAt R (secant A (plus h (opp P) B)) i ∧
      OrderAt R (secant B (plus h (opp P) A)) j ∧
      i - j = (diffDiv A B).coeff R - (diffDiv A B).coeff (plus h P R) := by
  refine ⟨_,_,secantOrder h t.1 R,secantOrder h t.2.1 R,?_⟩
  have eq : plus h A (plus h (opp P) B) = plus h B (plus h (opp P) A) := by
    rw [← ThetaWitness.OrdinaryModel.Cubic.assoc,comm h A,comm h _ B]
  rw [eq,markShift,markShift,diffCoeff,diffCoeff]
  omega

def numerator (A B P Q : Point a b) := lineValue A (plus h (opp P) B) Q

theorem lineFormula (t : Eligible h A B P) (q : Q ≠ .origin)
    (u : (diffDiv A B).coeff Q = 0) (v : (diffDiv A B).coeff (plus h P Q) = 0) :
    (translation H h (diffDiv A B)).val P Q * numerator h B A P Q = numerator h A B P Q := by
  have o : (diffDiv A B).coeff .origin = 0 := by
    rw [diffCoeff]
    simp [mark,Ne.symm t.1.1,Ne.symm t.2.1.1]
  have e := ratioOne H h (translation H h (diffDiv A B)) P o t.2.2 (secantDiff h t)
  cases Q with
  | origin => exact False.elim (q rfl)
  | aff x y d => exact ratioAt H h _ P e d u v

#print axioms secantDiff
#print axioms lineFormula
end
end ThetaSections.Line
