import LineCenters

/-! Regularity of the varying secants on the finite charts. -/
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

theorem goodOpp (p : Good M o s) : Good M o (fun z => opp (s z)) := by
  obtain ⟨i,p⟩ := p
  refine ⟨i,p.src,p.dom.mono fun z m => (oppositePatch i (s z)).mpr m,fun j => ?_⟩
  exact ((num p.src (sign k i j)).mul (p.coords j)).agree
    (p.dom.mono fun z m => (oppositeEntry i j (s z) m).symm)

include H in
theorem goodNear (p : Good M o s) (e : Often U) (d : U (s o)) :
    Atlas.Near M o (fun z => U (s z)) := by
  have l := p.atPatch (j:=side (s o)) (here (s o))
  have m : LocalMap M o (curve (s o)) s := ⟨l.src,l.dom,l.coords⟩
  exact m.near (shrink H e d)

include H in
theorem goodShift (p : Good M o s) (B : Point a b) :
    Good M o (fun z => plus h (opp (s z)) B) :=
  Addition.everywhere h H (goodOpp p) (Good.constant
    (p.atPatch (j:=side (s o)) (here (s o))).src B)

theorem slopeFrac (p : Good M o s) (d : proper A (s o)) :
    Frac M o (fun z => slope A (s z)) := by
  have w := p.finite d.2.1
  exact (diff w.src (w.coords true) (num w.src (entry false true A))).mul
    ((diff w.src (w.coords false) (num w.src (entry false false A))).inv d.2.2)

theorem lineFrac (p : Good M o s) (q : Good M o t) (d : proper A (s o))
    (e : t o ≠ .origin) : Frac M o (fun z => lineValue A (s z) (t z)) := by
  have m := slopeFrac p d
  have w := q.finite e
  have c := diff w.src (num w.src (entry false true A)) (m.mul (num w.src (entry false false A)))
  exact diff w.src (w.coords true) ((m.mul (w.coords false)).add c)

include H in
theorem eligibleNear (p : Good M o s) (d : Eligible h A B (s o)) :
    Atlas.Near M o (fun z => Eligible h A B (s z)) := by
  have i := goodNear H (goodShift H h p B) (oftenProper d.1.1) d.1
  have j := goodNear H (goodShift H h p A) (oftenProper d.2.1.1) d.2.1
  exact i.both (j.both (goodNear H p (supported (diffDiv A B)) d.2.2))

#print axioms goodOpp
#print axioms goodNear
#print axioms goodShift
#print axioms slopeFrac
#print axioms lineFrac
#print axioms eligibleNear
end
end ThetaSections.Line
