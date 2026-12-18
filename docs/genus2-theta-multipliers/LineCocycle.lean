import LineRigid

/-! The unique normalized translations give a cocycle on geometric points.
    Joint regularity is a separate condition. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b)
  {F : Frames (curve (a:=a) (b:=b))} {u v : Point a b → k}

include H in
theorem sliceComp (p : Slice h F P u) (q : Slice h F Q v) :
    Slice h F (plus h P Q) (fun z => u (plus h Q z) * v z) := by
  refine ⟨fun z => nzMul (p.1 _) (q.1 z),fun R => ?_⟩
  have t := UnitAt.pull (C:=curve) (shiftMap H h Q R) (p.2 (plus h Q R))
  refine (t.mul (q.2 R)).eq fun z => ?_
  dsimp only [Function.comp]
  rw [ThetaWitness.OrdinaryModel.Cubic.assoc,ThetaWitness.OrdinaryModel.Cubic.assoc]
  have := Field.mul_inv_cancel (F.nz (plus h Q R) (plus h Q z))
  grind

structure Translation (h : CurveData a b) (F : Frames (curve (a:=a) (b:=b))) where
  val : Point a b → Point a b → k
  slice : ∀ P, Slice h F P (val P)
  base : ∀ P, val P .origin = 1

def translation (D : DivZero a b) : Translation h (line H D) where
  val P := choose (normalizedSlice H h D P)
  slice P := (choose_spec (normalizedSlice H h D P)).1
  base P := (choose_spec (normalizedSlice H h D P)).2

include H in
theorem cocycle (t : Translation h F) (P Q R : Point a b) :
    t.val (plus h P Q) R * t.val P Q = t.val P (plus h Q R) * t.val Q R := by
  have m := sliceRatio H h (sliceComp H h (t.slice P) (t.slice Q)) (t.slice (plus h P Q)) R
  rw [right,t.base,t.base,Field.inv_one,Semiring.mul_one,Semiring.mul_one] at m
  exact (CommSemiring.mul_comm _ _).trans m.symm

#print axioms sliceComp
#print axioms cocycle
end
end ThetaSections.Line
