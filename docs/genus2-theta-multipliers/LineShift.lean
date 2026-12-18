import LineMove
import LineCancel

/-! Translations fix every degree-zero class. Normalize the isomorphism
    on each slice by its value over the origin. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b)

theorem shiftClass (P : Point a b) (D : PicZero a b) :
    back (shiftMap H h P) (realize H D) = realize H D := by
  let T := sumClass H h D
  have t : abel T = D := abelSum H h D
  have e := atomMove H h (shiftMap H h P) (shiftMap H h (opp P)) (undo h P) T
  have o := atomMove H h (shiftMap H h P) (shiftMap H h (opp P)) (undo h P) .origin
  rw [right,atomDiff H P,backTimes] at o
  rw [atomDiff H (plus h P T),comm h P T,abelAddition H h,t,realizeAdd,
    assoc,backTimes,backTimes,o,atomDiff H T,t] at e
  exact cancel _ _ _ e

def Slice (h : CurveData a b) (F : Frames (curve (a:=a) (b:=b))) (P : Point a b)
    (u : Point a b → k) :=
  (∀ Q, u Q ≠ 0) ∧ ∀ Q, UnitAt curve Q (fun R =>
    u R * F.scale Q R * (F.scale (plus h P Q) (plus h P R))⁻¹)

theorem normalizedSlice (D : DivZero a b) (P : Point a b) :
    ∃ u, Slice h (line H D) P u ∧ u .origin = 1 := by
  have e : cls (pull (shiftMap H h P) (line H D)) = cls (line H D) :=
    shiftClass H h P (classOf D)
  obtain ⟨f,n,t⟩ := same.mp e
  refine ⟨fun Q => (f .origin)⁻¹ * f Q, ⟨fun Q => nzMul ?_ (n Q),fun Q => ?_⟩,
    Field.inv_mul_cancel (n _)⟩
  · exact fun w => n _ (Field.inv_eq_zero_iff.mp w)
  have c : UnitAt curve Q (fun _ => f .origin) := ⟨(Atlas.Poly.const _).frac (here Q),n _⟩
  exact (c.inv.mul (t Q)).eq fun R => by simp only [pull,Semiring.mul_assoc]

#print axioms shiftClass
#print axioms normalizedSlice
end
end ThetaSections.Line
