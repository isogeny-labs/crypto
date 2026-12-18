import ModelHorner

/-! Leading coefficients for the homogeneous abscissas.
    The denominator of an odd multiple is a square. Track its
    unsquared factor for the bound on geometric torsion. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

theorem Top.adjust {n m : Nat} {f : k → k} (p : Top n a f)
    (d : n = m) (e : a = b) : Top m b f := by subst m b; exact p

structure Ratio (k : Type) where
  num : k → k
  den : k → k

namespace Ratio

def start : Ratio k := ⟨fun t => t,fun _ => 1⟩
def dbl (a b : k) (r : Ratio k) : Ratio k :=
  ⟨fun t => dn a b (r.num t) (r.den t),fun t => dd a b (r.num t) (r.den t)⟩

def gap (r s : Ratio k) (t : k) := cross (r.num t) (r.den t) (s.num t) (s.den t)

def join (a b : k) (r s : Ratio k) : Ratio k :=
  ⟨fun t => jn a b t (r.num t) (r.den t) (s.num t) (s.den t),
    fun t => r.gap s t * r.gap s t⟩

structure Shape (r : Ratio k) (n : Nat) (u : k) : Prop where
  num : Top (n+1) 1 r.num
  den : Top n u r.den

theorem initial : Shape start 0 (1:k) := ⟨Top.variableX,Top.constant 1⟩

variable {r s' : Ratio k} {n m : Nat}

theorem Shape.double (p : Shape r n u) (a b : k) :
    Shape (dbl a b r) (4*n+3) (4*u) := by
  have xx := p.num.times p.num
  have zz := p.den.times p.den
  have diff := xx.minus (zz.scale a) (by omega)
  have lower := (((p.num.scale (8*b)).times zz).times p.den)
  have top := ((diff.times diff).minus lower (by omega))
  have c := ((xx.times p.num).lower ((p.num.scale a).times zz) (by omega)).lower
    ((zz.scale b).times p.den) (by omega)
  have bottom := (p.den.scale 4).times c
  exact ⟨top.adjust (by omega) (by grind),bottom.adjust (by omega) (by grind)⟩

theorem Shape.gapTop (p : Shape r n u) (q : Shape s' m v) :
    Top (n+m+1) (v-u) (r.gap s') := by
  have xw : Top (n+m+1) v (fun t => r.num t * s'.den t) :=
    (p.num.times q.den).adjust (by omega) (by grind)
  have uz : Top (n+m+1) u (fun t => s'.num t * r.den t) :=
    (q.num.times p.den).adjust (by omega) (by grind)
  exact xw.sub uz

theorem Shape.joinTop (p : Shape r n u) (q : Shape s' m v) (a b : k)
    (lead : 2*(v+u)-(v-u)*(v-u) = 1) :
    Shape (join a b r s') (2*(n+m+1)) ((v-u)*(v-u)) := by
  have d := p.gapTop q
  have den : Top (2*(n+m+1)) ((v-u)*(v-u)) (join a b r s').den :=
    (d.times d).adjust (by omega) rfl
  have zw := p.den.times q.den
  have xu := (p.num.times q.num).lower (zw.scale a) (by omega)
  have xw : Top (n+m+1) v (fun t => r.num t * s'.den t) :=
    (p.num.times q.den).adjust (by omega) (by grind)
  have uz : Top (n+m+1) u (fun t => s'.num t * r.den t) :=
    (q.num.times p.den).adjust (by omega) (by grind)
  have major := ((xu.scale 2).times (xw.sum uz)).lower
    ((zw.scale (4*b)).times zw) (by omega)
  have xden := (Top.variableX.times den).adjust
    (show 1 + 2*(n+m+1) = n+1+(m+1)+(n+m+1) by omega) rfl
  exact ⟨(major.sub xden).adjust (by omega) (by grind),den⟩

def second (a b : k) := dbl a b start
def third (a b : k) := join a b (second a b) start
def fourth (a b : k) := dbl a b (second a b)
def seventh (a b : k) := join a b (fourth a b) (third a b)

theorem two (a b : k) : Shape (second a b) 3 4 := by
  have e := initial.double a b
  rw [Semiring.mul_one] at e
  exact e

theorem three (a b : k) : Shape (third a b) 8 9 := by
  have e := (two a b).joinTop initial a b (by grind)
  rw [show ((1:k)-4)*(1-4) = 9 by grind] at e
  exact e

theorem four (a b : k) : Shape (fourth a b) 15 16 := by
  have e := (two a b).double a b
  rw [show (4:k)*4 = 16 by grind] at e
  exact e

theorem seven (a b : k) : Shape (seventh a b) 48 49 := by
  have e := (four a b).joinTop (three a b) a b (by grind)
  rw [show ((9:k)-16)*(9-16) = 49 by grind] at e
  exact e

end Ratio

#print axioms Top.adjust
#print axioms Ratio.initial
#print axioms Ratio.Shape.double
#print axioms Ratio.Shape.gapTop
#print axioms Ratio.Shape.joinTop
#print axioms Ratio.two
#print axioms Ratio.three
#print axioms Ratio.four
#print axioms Ratio.seven
end
end ThetaWitness.OrdinaryModel.Cubic
