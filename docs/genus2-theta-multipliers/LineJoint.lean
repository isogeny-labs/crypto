import LineCocycle

/-! Regularity of the translated multiplier in arbitrary local frames. -/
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

def factor (o : X) (u v : X → Point a b) (z : X) :=
  t.val (u z) (v z) * (F.scale (u o) (u z) * F.scale (v o) (v z)) *
    (F.scale (plus h (u o) (v o)) (plus h (u z) (v z)))⁻¹

def Joint (P Q : Point a b) : Prop :=
  ∀ {X I : Type} {C : X → Patch k X I} {o : X} {u v : X → Point a b},
    Good (C o) o u → Good (C o) o v → u o = P → v o = Q → UnitAt C o (factor h t o u v)

include H in
theorem cocycleFrame (o : X) (u v w : X → Point a b) (z : X) :
    factor h t o (fun x => plus h (u x) (v x)) w z * factor h t o u v z =
    factor h t o u (fun x => plus h (v x) (w x)) z * factor h t o v w z := by
  unfold factor
  rw [ThetaWitness.OrdinaryModel.Cubic.assoc,ThetaWitness.OrdinaryModel.Cubic.assoc]
  have m := cocycle H h t (u z) (v z) (w z)
  have := Field.mul_inv_cancel (F.nz (plus h (u o) (v o)) (plus h (u z) (v z)))
  have := Field.mul_inv_cancel (F.nz (plus h (v o) (w o)) (plus h (v z) (w z)))
  grind

theorem firstFixed (P : Point a b) (g : Good (C o) o v) :
    UnitAt C o (factor h t o (fun _ => P) v) := by
  have l := g.atPatch (j:=side (v o)) (here (v o))
  have m : LocalMap (C o) o (curve (v o)) v := ⟨l.src,l.dom,l.coords⟩
  have c : UnitAt C o (fun _ => F.scale P P) := ⟨(Atlas.Poly.const _).frac l.src,F.nz _ _⟩
  exact (c.mul (UnitAt.pull m ((t.slice P).2 (v o)))).eq fun z => by
    dsimp only [Function.comp,factor]
    grind

theorem factorNZ (o : X) (u v : X → Point a b) (z : X) : factor h t o u v z ≠ 0 :=
  nzMul (nzMul ((t.slice _).1 _) (nzMul (F.nz _ _) (F.nz _ _)))
    (fun e => F.nz _ _ (Field.inv_eq_zero_iff.mp e))

theorem removeFactor {f g : X → k} (a : UnitAt C o (fun z => f z * g z))
    (b : UnitAt C o g) (n : ∀ z, g z ≠ 0) : UnitAt C o f :=
  (a.mul b.inv).eq fun z => by rw [Semiring.mul_assoc,Field.mul_inv_cancel (n z),Semiring.mul_one]

#print axioms cocycleFrame
#print axioms firstFixed
#print axioms factorNZ
#print axioms removeFactor
end
end ThetaSections.Line
