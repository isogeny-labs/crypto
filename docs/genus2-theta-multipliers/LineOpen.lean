import LineSpread

/-! A sufficient condition for addition, tested on one cofinite slice
    of a representative of each degree-zero class. -/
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

def OpenSlices : Prop :=
  ∀ d : PicZero a b, ∃ D : DivZero a b, classOf D = d ∧
    ∃ P, Often (Joint h (translation H h D) P)

theorem mapGood (m : Map C curve u) (o : X) : Good (C o) o u :=
  ⟨side (u o),(m o).source,(m o).dom,(m o).coord⟩

theorem addFromSlices (p : OpenSlices H h)
    (m : Map C curve u) (n : Map C curve v) (r : Map C curve w)
    (e : ∀ z, w z = plus h (u z) (v z)) (d : PicZero a b) :
    back r (realize H d) = times (back m (realize H d)) (back n (realize H d)) := by
  obtain ⟨D,rfl,g⟩ := p d
  have eq : w = fun z => plus h (u z) (v z) := funext e
  subst w
  let t := translation H h D
  change cls (pull r (line H D)) = cls (tensor (pull m (line H D)) (pull n (line H D)))
  apply same.mpr
  refine ⟨fun z => t.val (u z) (v z),fun z => (t.slice _).1 _,fun z => ?_⟩
  exact spread H h t g _ _ (C:=C) (mapGood m z) (mapGood n z) rfl rfl

#print axioms mapGood
#print axioms addFromSlices
end
end ThetaSections.Line
