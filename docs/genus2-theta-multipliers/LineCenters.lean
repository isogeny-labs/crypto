import LineQuotient

/-! Choose the two finite support points and suitable centers.
    No restriction on the class, including the trivial class. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b) {D : DivZero a b} {A B R S T : Point a b}

theorem oftenBoth {V : Point a b → Prop} (p : Often U) (q : Often V) :
    Often (fun z => U z ∧ V z) := Generic.and p q

include H h in
theorem finiteRep (d : PicZero a b) :
    ∃ A B, A ≠ .origin ∧ B ≠ .origin ∧ classOf (diffDiv A B) = d := by
  let T := sumClass H h d
  obtain ⟨B,p,q⟩ := oftenWitness H (oftenBoth (avoidPoint (.origin : Point a b))
    (oftenShift H h T (avoidPoint .origin)))
  refine ⟨plus h B T,B,q,p,?_⟩
  have e : sumClass H h (classOf (diffDiv (plus h B T) B)) = T := by
    change (diffDiv (plus h B T) B).total h = T
    simp only [diffDiv,DivZero.total,chordSum,right]
    rw [comm h _ (opp B),undo]
  exact (abelSum H h _).symm.trans ((congrArg abel e).trans (abelSum H h d))

theorem oftenProper (p : A ≠ .origin) : Often (proper A) := by
  apply Generic.mono (Generic.away a b (entry false false A))
  intro x y e t
  rw [point_eq e]
  refine ⟨p,by simp,?_⟩
  change x-entry false false A ≠ 0
  grind

include H in
theorem firstCenter (p : A ≠ .origin) (q : B ≠ .origin) : ∃ P, Eligible h A B P := by
  obtain ⟨S,r,t⟩ := oftenWitness H (oftenBoth (oftenShift H h B (oftenProper p))
    (oftenShift H h A (oftenProper q)))
  have i : opp S ≠ A := fun e => t.2.1 (by rw [← e,inverse])
  have j : opp S ≠ B := fun e => r.2.1 (by rw [← e,inverse])
  refine ⟨opp S,?_⟩
  unfold Eligible
  rw [twice,diffCoeff]
  exact ⟨r,t,by simp [mark,i,j]⟩

theorem oftenLine (A B : Point a b) : Often (fun Q => lineValue A B Q ≠ 0) := by
  apply Generic.mono (slantRatio a b (slope A B) (intercept A B)).1
  intro x y e n
  rw [point_eq e]
  exact n

def Second (A B P Q : Point a b) :=
  Q ≠ .origin ∧ (diffDiv A B).coeff Q = 0 ∧ (diffDiv A B).coeff (plus h P Q) = 0 ∧
    numerator h B A P Q ≠ 0

include H in
theorem secondCenters (A B P : Point a b) : Often (Second h A B P) := by
  have e : Often (fun Q => (diffDiv A B).coeff (plus h P Q) = 0) := by
    apply Generic.mono (oftenShift H h P (supported (diffDiv A B)))
    intro x y _ m
    dsimp only
    rw [comm h P]
    exact m
  exact oftenBoth (avoidPoint .origin) (oftenBoth (supported (diffDiv A B))
    (oftenBoth e (oftenLine B (plus h (opp P) A))))

#print axioms oftenBoth
#print axioms finiteRep
#print axioms oftenProper
#print axioms firstCenter
#print axioms oftenLine
#print axioms secondCenters
end
end ThetaSections.Line
