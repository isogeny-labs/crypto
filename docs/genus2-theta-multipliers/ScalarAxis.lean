import ScalarCurve

/-! Reduce the two affine coordinates of a lift using one abscissa. -/
namespace ThetaSections.Descent
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k X I : Type} [Field k] {C : Atlas.Patch k X I}
  {n m : Nat} {a b d : X → k} {f g : X → k → k}

open Addition
open ThetaWitness.OrdinaryModel (poly)
variable {q : X → X} {G : X → Prop} {A B : k} {D : CurveData A B}
  {P : X → Point A B}

def ab (P : X → Point A B) (z : X) := entry false false (P z)
def ordY (P : X → Point A B) (z : X) := entry false true (P z)

structure Axis (C : Atlas.Patch k X I) (q : X → X) (G : X → Prop)
    (D : CurveData A B) (P : X → Point A B) : Prop where
  rule : ∀ z, P (q z) = multiple D (P z) 7
  good : ∀ z, G z → Safe D (P z)
  source : ∀ z, G (q z) → C.dom z
  points : ∀ y, G y → ∃ l : Fin 49 → X, (∀ i, q (l i) = y) ∧ Function.Injective (ab P ∘ l)
  px : Atlas.Poly C (ab P)
  py : Atlas.Poly C (ordY P)

theorem Axis.lift (p : Axis C q G D P) (z : X) (h : G (q z)) : Safe D (P z) :=
  safeLift D ((p.rule z) ▸ p.good _ h)

theorem Axis.stage (p : Axis C q G D P) : Stage C q G (ab P) 48 := by
  have m := Ratio.seven A B
  have form := (Form.lift m.num).sum ((Form.lift m.den).pad.scale
    ((Atlas.Poly.const (-1)).mul p.px))
  have lead : (fun z => (1:k) + -1 * ab P z * 0) = fun _ => 1 := by
    funext z; grind
  rw [lead] at form
  refine ⟨⟨_,form,?_⟩,p.points,p.source⟩
  intro z hz
  have t := (p.good _ hz).1
  rw [p.rule] at t
  have e := (finiteRatio D (sevenRep D) (p.lift z hz).1 t).2
  unfold ab
  rw [p.rule,e]
  grind

theorem Axis.x (p : Axis C q G D P) : Reduced p.stage (ab P) :=
  Reduced.top Top.variableX

theorem ratioValue {x y u v w n d : k} (e : y*y = poly A B x)
    (m : n = w*d) (l : 2*v*y = (w+u+x)*(u-x)*(u-x)-v*v-y*y) :
    y * (2*v*d) = (n+(u+x)*d)*(u-x)*(u-x)-(v*v+poly A B x)*d := by
  rw [← e,m]
  have := congrArg (fun t => t*d) l
  grind

theorem ordinate {R : Ratio k} (r : Represents D R 6) (u v : Point A B)
    (e : v = multiple D u 7) (s : Safe D v) :
    let x := entry false false u
    let y := entry false true u
    let a := entry false false v
    let b := entry false true v
    let d := R.den x
    2*b*d ≠ 0 ∧ y*(2*b*d) = (R.num x+(a+x)*d)*(a-x)*(a-x)-(b*b+poly A B x)*d := by
  have w := safeLift D (e ▸ s)
  have six : multiple D u 6 = plus D v (opp u) := by
    rw [e,comm]
    exact back D u 7
  obtain ⟨dn,eq⟩ := finiteRatio D r w.1 w.2.2
  have f := w.2.2
  rw [six] at f eq
  cases u with
  | origin => exact False.elim w.1
  | aff x y hx =>
    cases v with
    | origin => exact False.elim s.1
    | aff a b ha =>
      exact ⟨Atlas.nonzeroMul.mpr ⟨Atlas.nonzeroMul.mpr ⟨D.two,s.2.1⟩,dn⟩,
        ratioValue hx eq (chordValue D hx ha f)⟩

theorem Axis.y (p : Axis C q G D P) : QuotientAt p.stage (ordY P) := by
  have h := (Ratio.three A B).double A B
  have u := pull p.stage p.px
  have v := pull p.stage p.py
  have x := p.x
  have n := Reduced.top (s:=p.stage) h.num
  have d := Reduced.top (s:=p.stage) h.den
  have cube := (((x.mul x).mul x).add ((literal p.stage A).mul x)).add (literal p.stage B)
  have num := (((n.add ((u.add x).mul d)).mul (u.sub x)).mul (u.sub x)).sub
    (((v.mul v).add cube).mul d)
  have den := ((literal p.stage 2).mul v).mul d
  exact ⟨_,_,num,den,fun z hz => ordinate (twiceRep D (threeRep D)) _ _ (p.rule z)
    (p.good _ hz)⟩

#print axioms Axis.lift
#print axioms Axis.stage
#print axioms Axis.x
#print axioms ratioValue
#print axioms ordinate
#print axioms Axis.y
end
end ThetaSections.Descent
