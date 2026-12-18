import LineDifference

/-! Compute the operator induced by translating a bundle on the surface.
    Values are compared in the external family of degree-zero classes. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (times back backTimes backComp)
variable {L M N : SurfacePic h} {u v w : Axes (Points h) → Axes (Points h)}

def Induces (L : SurfacePic h) (u : Axes (Points h) → Axes (Points h)) :=
  ∀ z, back (localMap h (plusFixed h H z)) L = times (polarized h H (u z)) L

theorem inducesOrigin : Induces h H (originLine h H) id := moved h H

theorem inducesPull (m : Matches h H u v) (a : ∀ x y, u (x+y) = u x + u y) :
    Induces h H (back (localMap h m.choose) (originLine h H)) (v ∘ u) := by
  intro z
  let r := localMap h m.choose
  let s := localMap h (plusFixed h H z)
  let t := localMap h (plusFixed h H (u z))
  have e := pullEq (s.comp r) (r.comp t) (fun y => a y z) (originLine h H)
  rw [← backComp s r,← backComp r t] at e
  change back s (back r (originLine h H)) = back r (movedLine h H (u z)) at e
  rw [moved,backTimes,(matchesIff h H m.choose).mp m] at e
  exact e

theorem inducesSum (p : Induces h H L u) (q : Induces h H M v) :
    Induces h H (times L M) (fun x => u x + v x) := by
  intro z
  rw [backTimes,p z,q z,Line.interchange,polarAdd]

theorem inducesCancel (p : Induces h H L u) (q : Induces h H M v) (e : times N M = L)
    (a : ∀ z, u z = w z + v z) : Induces h H N w := by
  subst L
  intro z
  have g := p z
  rw [backTimes,q z,a z,polarAdd,Line.interchange] at g
  exact Line.cancel _ _ _ g

def copies : Nat → SurfacePic h
  | 0 => Line.neutral (productHere h)
  | n+1 => times (copies n) (originLine h H)

theorem inducesNat (n : Nat) :
    Induces h H (copies h H n) (fun z => (n:Int) • z) := by
  induction n with
  | zero =>
    exact inducesCancel h H (inducesOrigin h H) (inducesOrigin h H)
      (Line.flatLeft (productHere h) _) (fun z => by
        simp only [Int.ofNat_zero,IntModule.zero_zsmul,id,AddCommMonoid.zero_add])
  | succ n ih =>
    simp only [Int.natCast_succ,IntModule.add_zsmul,IntModule.one_zsmul]
    exact inducesSum h H ih (inducesOrigin h H)

#print axioms inducesOrigin
#print axioms inducesPull
#print axioms inducesSum
#print axioms inducesCancel
#print axioms inducesNat
end
end ThetaWitness.OrdinaryModel.Example.Geometric
