import PicardLocal

/-! Zeros of x−u and poles of the two line functions. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}

def mark (Q P : Point a b) : Int := if P = Q then 1 else 0

def barLine (u x _ : k) := x-u
def slantLine (m c x y : k) := y-(m*x+c)

theorem barPoly (u : k) : PlanePoly (barLine u) :=
  PlanePoly.left.sub (.const u)

theorem slantPoly (m c : k) : PlanePoly (slantLine m c) :=
  PlanePoly.right.sub (((PlanePoly.const m).times .left).sum (.const c))

theorem barRatio (a b u : k) : NonzeroRatio a b (barLine u) :=
  .poly (barPoly u) ((Generic.away a b u).mono fun x _ _ _ => by unfold barLine; grind)

theorem slantRatio (a b m c : k) : NonzeroRatio a b (slantLine m c) := by
  have p := (Top.variableX.scale m).lower (Top.constant c) (by decide)
  have l := ((cubicTop a b).minus (p.times p) (by decide)).nonzero (Ne.symm Field.zero_ne_one)
  apply NonzeroRatio.poly (slantPoly m c)
  exact Almost.mono l fun x e y u => by unfold slantLine; grind

theorem OrderAt.affUnit (p : y*y = poly a b x) (q : PlanePoly f) (e : f x y ≠ 0) :
    OrderAt (.aff x y p) f 0 := by
  refine ⟨_,_,q,.const 1,e,valueOne _,.all fun t s _ => ?_⟩
  rw [Field.zpow_zero]
  simp only [localChart,Semiring.mul_one,Semiring.one_mul]

theorem OrderAt.pole (p : PlanePoly l) (u : l 0 0 ≠ 0)
    (e : Generic a b (fun x y => f x y*(x*y⁻¹)^i = l (x*y⁻¹) y⁻¹)) :
    OrderAt (.origin : Point a b) f (-i) := by
  refine ⟨_,_,p,.const 1,u,valueOne _,(e.and (paramLive .origin)).mono fun x y _ d => ?_⟩
  have z : x*y⁻¹ ≠ 0 := d.2
  have c := Field.zpow_add z (-i) i
  rw [AddCommGroup.neg_add_cancel,Field.zpow_zero] at c
  simp only [param,localChart]
  grind

theorem barPole (a b u : k) : OrderAt (.origin : Point a b) (barLine u) (-2) := by
  refine OrderAt.pole (i:=2) ((atOPoly a b).sub
    (((PlanePoly.const u).times .left).times .left)) ?_ ?_
  · rw [atOZero]
    exact fun e => Field.zero_ne_one (α:=k) (by grind)
  refine (Generic.ordinate a b).mono fun x y e n => ?_
  have := (originEquation e n).1
  rw [show (2:Int) = ((2:Nat):Int) by decide,Field.zpow_natCast,Semiring.pow_succ,Semiring.pow_one]
  unfold barLine; grind

theorem slantPole (a b m c : k) :
    OrderAt (.origin : Point a b) (slantLine m c) (-3) := by
  have r := ((PlanePoly.const (1:k)).sub ((PlanePoly.const m).times .left)).sub
    ((PlanePoly.const c).times .right)
  refine OrderAt.pole (i:=3) ((atOPoly a b).times r) ?_ ?_
  · rw [atOZero]
    exact fun e => Field.zero_ne_one (α:=k) (by grind)
  refine (Generic.ordinate a b).mono fun x y e n => ?_
  have := (originEquation e n).2
  have := Field.mul_inv_cancel n
  rw [show (3:Int) = ((3:Nat):Int) by decide,Field.zpow_natCast,
    Semiring.pow_succ,Semiring.pow_succ,Semiring.pow_one]
  unfold slantLine; grind

def hits (x u : k) : Int := if x=u then 1 else 0

theorem barUnramified (p : y*y = poly a b x) (nz : y ≠ 0) (u : k) :
    OrderAt (.aff x y p) (barLine u) (hits x u) := by
  by_cases e : x = u
  · subst u
    refine ⟨_,_,.const 1,.const 1,valueOne _,valueOne _,.all fun t s _ => ?_⟩
    simp only [hits,ite_true,Field.zpow_one,param,ite_eq_right nz,barLine,localChart]
  rw [hits,ite_eq_right e]
  exact .affUnit p (barPoly u) (by unfold barLine; grind)

theorem barRamified (h : CurveData a b) (p : (0:k)*0 = poly a b x) :
    OrderAt (.aff x 0 p) (barLine x) 2 := by
  refine ⟨_,_,.const 1,factorPoly a x,valueOne _,slopeLive h p,.all fun t s e => ?_⟩
  have := factorDiff p e
  rw [show (2:Int) = ((2:Nat):Int) by decide,Field.zpow_natCast,Semiring.pow_succ,Semiring.pow_one]
  simp only [param,ite_true,localChart,barLine]; grind

theorem barOrder (h : CurveData a b) (p : v*v = poly a b u) (P : Point a b) :
    OrderAt P (barLine u)
      (mark (.aff u v p) P + mark (opp (.aff u v p)) P - 2*mark .origin P) := by
  cases P with
  | origin => simpa [mark,opp] using barPole a b u
  | aff x y e =>
    by_cases eq : x = u
    · subst u
      by_cases z : y = 0
      · subst y
        have t : v = 0 := by rcases signs p e with c|c <;> grind
        subst v
        simpa [mark,opp,show -(0:k)=0 by grind] using barRamified h e
      have ne : y ≠ -y := by have := nzMul h.two z; grind
      rcases signs p e with rfl|rfl
      · simpa [mark,opp,ne,hits,AddCommGroup.neg_neg] using barUnramified e z x
      · simpa [mark,opp,ne,hits,AddCommGroup.neg_neg] using barUnramified e z x
    have l := OrderAt.affUnit e (barPoly u) (by unfold barLine; grind)
    simpa [mark,opp,eq] using l

#print axioms barPoly
#print axioms slantPoly
#print axioms barRatio
#print axioms slantRatio
#print axioms OrderAt.affUnit
#print axioms OrderAt.pole
#print axioms barPole
#print axioms slantPole
#print axioms barUnramified
#print axioms barRamified
#print axioms barOrder
end
end ThetaWitness.OrdinaryModel.Cubic
