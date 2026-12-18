import LineJoint

/-! Translate a dense family of local units across both factors. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b)
  {F : Frames (curve (a:=a) (b:=b))} (t : Translation h F)
  {X I : Type} {C : X → Patch k X I} {o : X} {u v w : X → Point a b}
open ThetaWitness.OrdinaryModel.Cubic.Addition (Good)

include H in
theorem oftenWitness (p : Often U) : ∃ R, U R := by
  obtain ⟨x,g⟩ := H.witness p
  obtain ⟨y,e⟩ := H.square (poly a b x)
  exact ⟨_,g y e⟩

theorem toPoint (P Q : Point a b) : plus h (plus h Q (opp P)) P = Q := by
  rw [ThetaWitness.OrdinaryModel.Cubic.assoc,comm h (opp P),inverse,right]

include H in
theorem oftenShift (P : Point a b) (p : Often U) : Often (fun z => U (plus h z P)) := by
  obtain ⟨Q,q⟩ := oftenWitness H p
  let R := plus h Q (opp P)
  have r : U (plus h P R) := by rw [comm h P,toPoint]; exact q
  have w := dense H h ((shiftMap H h P R).near (shrink H p r))
  exact Generic.mono w fun x y _ e => by dsimp only; rw [comm h _ P]; exact e

include H in
theorem moveFirst (S : Point a b) (p : Good (C o) o u) (q : Good (C o) o v)
    (r : UnitAt C o (factor h t o (fun z => plus h S (u z)) v)) :
    UnitAt C o (factor h t o u v) := by
  have a := firstFixed h t S (Addition.everywhere h H p q)
  have b := firstFixed h t S p
  refine removeFactor (g:=factor h t o (fun _ => S) (fun z => plus h (u z) (v z)))
    ((r.mul b).eq fun z => ?_) a (factorNZ h t _ _ _)
  exact (cocycleFrame H h t o (fun _ => S) u v z).trans (CommSemiring.mul_comm _ _)

include H in
theorem spreadFirst (p : Joint h t P Q) (R : Point a b) : Joint h t R Q := by
  intro X I C o u v g j e f
  let S := plus h P (opp R)
  have d := (g.atPatch (j:=side (u o)) (here (u o))).src
  apply moveFirst H h t S g j
  exact p (Addition.everywhere h H (Good.constant d S) g) j
    (show plus h S (u o) = P by rw [e,toPoint]) f

include H in
theorem spreadSecond (p : Often (Joint h t P)) (Q : Point a b) : Joint h t P Q := by
  obtain ⟨S,g,j⟩ := oftenWitness H (U:=fun z => Joint h t P z ∧ Joint h t P (plus h z Q))
    (Generic.and p (oftenShift H h Q p))
  intro X I C o u v l r e f
  have d := (l.atPatch (j:=side (u o)) (here (u o))).src
  have c := Good.constant d S
  have m := g (C:=C) l c e rfl
  have n := j (C:=C) l (Addition.everywhere h H c r) e (congrArg (plus h S) f)
  apply moveFirst H h t S l r
  refine removeFactor (g:=factor h t o u (fun _ => S))
    ((n.mul (firstFixed h t S r)).eq fun z => ?_) m (factorNZ h t _ _ _)
  rw [show (fun z => plus h S (u z)) = (fun z => plus h (u z) S) from funext fun z => comm h S (u z)]
  exact (cocycleFrame H h t o u (fun _ => S) v z).symm

include H in
theorem spread (p : ∃ P, Often (Joint h t P)) (R Q : Point a b) : Joint h t R Q := by
  obtain ⟨P,m⟩ := p
  exact spreadFirst H h t (spreadSecond H h t m Q) R

#print axioms oftenWitness
#print axioms toPoint
#print axioms oftenShift
#print axioms moveFirst
#print axioms spreadFirst
#print axioms spreadSecond
#print axioms spread
end
end ThetaSections.Line
