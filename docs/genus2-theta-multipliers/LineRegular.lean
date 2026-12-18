import LineVary

/-! Identify the local multiplier on a neighborhood in both variables,
    then use the cofinite extension theorem. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b) {D : DivZero a b} {A B R S T : Point a b}

variable {X I : Type} {C : X → Patch k X I} {o : X} {s t : X → Point a b}
  {M : Patch k X I}
open ThetaWitness.OrdinaryModel.Cubic.Addition (Good Has num diff)

theorem factorOff (p : (diffDiv A B).coeff (s o) = 0) (q : (diffDiv A B).coeff (t o) = 0)
    (r : (diffDiv A B).coeff (plus h (s o) (t o)) = 0) (z : X) :
    factor h (translation H h (diffDiv A B)) o s t z =
      (translation H h (diffDiv A B)).val (s z) (t z) := by
  dsimp only [factor,line]
  rw [weightOff _ p,weightOff _ q,weightOff _ r,Field.inv_one,Semiring.mul_one,
    Semiring.mul_one,Semiring.mul_one]

theorem jointAt (d : Eligible h A B P) (e : Second h A B P Q) :
    Joint h (translation H h (diffDiv A B)) P Q := by
  intro X I C o s t p q i j
  subst P Q
  have f : Frac (C o) o (fun z => numerator h A B (s z) (t z)) :=
    lineFrac (goodShift H h p B) q d.1 e.1
  have g : Frac (C o) o (fun z => numerator h B A (s z) (t z)) :=
    lineFrac (goodShift H h p A) q d.2.1 e.1
  have n := g.nonzero e.2.2.2
  have l := goodNear H q (avoidPoint .origin) e.1
  have m := goodNear H q (supported (diffDiv A B)) e.2.1
  have r := goodNear H (Addition.everywhere h H p q) (supported (diffDiv A B)) e.2.2.1
  refine ⟨(f.mul (g.inv e.2.2.2)).agree ?_,factorNZ h _ _ _ _ _⟩
  apply ((eligibleNear H h p d).both (l.both (m.both (r.both n)))).mono
  rintro z ⟨a,b,c,u,v⟩
  rw [factorOff H h d.2.2 e.2.1 e.2.2.1,← lineFormula H h a b c u,
    Semiring.mul_assoc,Field.mul_inv_cancel v,Semiring.mul_one]

theorem allSlices : OpenSlices H h := by
  intro d
  obtain ⟨A,B,p,q,r⟩ := finiteRep H h d
  obtain ⟨P,s⟩ := firstCenter H h p q
  exact ⟨diffDiv A B,r,P,Generic.mono (secondCenters H h A B P)
    fun _ _ _ e => jointAt H h s e⟩

#print axioms factorOff
#print axioms jointAt
#print axioms allSlices
end
end ThetaSections.Line
