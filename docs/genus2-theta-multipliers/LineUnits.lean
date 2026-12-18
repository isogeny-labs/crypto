import LineDense

/-! Regularity of a nonvanishing local coordinate, including its value
    at the center. Equality off a finite set alone does not fix that value. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable {F : Point a b → k}

theorem unitFrom (H : Closed k) (p : PlanePoly l) (q : PlanePoly r)
    (n : valueAt P l ≠ 0) (m : valueAt P r ≠ 0)
    (e : F P * valueAt P r = valueAt P l)
    (s : Generic a b (fun x y => F (point a b x y) * localChart P r x y =
      localChart P l x y)) : UnitAt curve P F := by
  have w := (toChart P q).frac (here P)
  have t : Atlas.Near (curve P) P (fun z => F z * evalAt P r z = evalAt P l z) := by
    refine shrink H (Generic.mono s ?_) ?_
    · intro x y d h
      dsimp only
      rw [evalAff _ _ d,evalAff _ _ d]
      exact h
    rw [centerEval,centerEval,e]
  exact ⟨⟨_,_,toChart P p,toChart P q,(w.nonzero (by rw [centerEval]; exact m)).both t⟩,
    (nonzeroMul.mp (show F P * valueAt P r ≠ 0 from fun h => n (e.symm.trans h))).1⟩

theorem unitTo (H : Closed k) (h : CurveData a b) (z : UnitAt curve P F) :
    ∃ l r, PlanePoly l ∧ PlanePoly r ∧ valueAt P l ≠ 0 ∧ valueAt P r ≠ 0 ∧
      Generic a b (fun x y => F (point a b x y)*localChart P r x y = localChart P l x y) := by
  obtain ⟨⟨L,R,u,v,t⟩,n⟩ := z
  obtain ⟨l,p,e⟩ := fromChart u
  obtain ⟨r,q,f⟩ := fromChart v
  have i := t.here
  refine ⟨_,_,p,q,?_,?_,?_⟩
  · rw [← centerEval,← e P (here P),← i.2]
    exact nonzeroMul.mpr ⟨n,i.1⟩
  · rw [← centerEval,← f P (here P)]
    exact i.1
  refine Generic.mono (Generic.and (dense H h t) (oftenDom P)) ?_
  intro x y d m
  have w := m.1.2
  rw [f _ m.2,e _ m.2,evalAff P l d,evalAff P r d] at w
  exact w

theorem genericUnit (H : Closed k) (p : PlanePoly l) (q : PlanePoly r)
    (s : Generic a b (fun x y => F (point a b x y)*r x y = l x y))
    (n : ∀ Q, F Q ≠ 0) (t : Live a b r) : Often (fun P => UnitAt curve P F) := by
  apply Generic.mono (Generic.and s t)
  intro x y e m
  have j := m.1
  rw [point_eq e] at j ⊢
  exact unitFrom H p q (P:=.aff x y e)
    (show l x y ≠ 0 by rw [← j]; exact nzMul (n _) m.2) m.2 j s

theorem ratioUnits (H : Closed k) (n : ∀ Q, F Q ≠ 0)
    (d : NonzeroRatio a b (fun x y => F (point a b x y))) :
    Often (fun P => UnitAt curve P F) := by
  obtain ⟨_,_,_,p,q,t,s⟩ := d
  exact genericUnit H p q s n t

theorem ratioChange (p : NonzeroRatio a b f) (e : Generic a b (fun x y => f x y = g x y)) :
    NonzeroRatio a b g := by
  obtain ⟨u,_,_,p,q,n,t⟩ := p
  exact ⟨(e.and u).mono fun _ _ _ m => m.1 ▸ m.2,_,_,p,q,n,
    (e.and t).mono fun _ _ _ m => by rw [← m.1]; exact m.2⟩

theorem ratioPower (p : NonzeroRatio a b f) (i : Int) :
    NonzeroRatio a b (fun x y => (f x y)^i) := by
  have pos (n : Nat) : NonzeroRatio a b (fun x y => (f x y)^n) := by
    induction n with
    | zero => simp only [Semiring.pow_zero]; exact .one
    | succ n ih => simp only [Semiring.pow_succ]; exact ih.mul p
  cases i with
  | ofNat n => simp only [show Int.ofNat n = (n:Int) from rfl,Field.zpow_natCast]; exact pos n
  | negSucc n =>
    simp only [show Int.negSucc n = -((n+1:Nat):Int) by omega,Field.zpow_neg,Field.zpow_natCast]
    exact (pos _).inv

theorem paramRatio (P : Point a b) : NonzeroRatio a b (param P) := by
  cases P with
  | origin =>
    exact (NonzeroRatio.poly .left (Generic.away a b 0)).mul
      (NonzeroRatio.poly .right (Generic.ordinate a b)).inv
  | aff x y e =>
    have n := paramLive (Point.aff x y e)
    apply NonzeroRatio.poly _ n
    simp only [param]
    split
    · exact .right
    exact PlanePoly.left.sub (.const _)

#print axioms unitFrom
#print axioms unitTo
#print axioms genericUnit
#print axioms ratioUnits
#print axioms ratioChange
#print axioms ratioPower
#print axioms paramRatio
end
end ThetaSections.Line
