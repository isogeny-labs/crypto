import PicardVertical

/-! Orders of oblique lines, including tangent and flex multiplicities. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}

variable {d c m z w : k}

theorem OrderAt.removeUnit (p : y*y = poly a b x)
    (q : OrderAt (.aff x y p) g i) (r : PlanePoly l) (nz : l x y ≠ 0)
    (eq : ∀ u v, v*v = poly a b u → g u v = f u v*l u v) :
    OrderAt (.aff x y p) f i := by
  obtain ⟨L,R,e,t,n,k,h⟩ := q
  refine ⟨_,_,e,r.times t,n,nzMul nz k,h.mono fun u v s j => ?_⟩
  simp only [localChart] at *
  have := eq u v s
  grind

theorem slantUnramified (h : CurveData a b) (p : y*y = poly a b x)
    (nz : y ≠ 0) (e : y = m*x+c) (s : Slice a b m c u v w) :
    OrderAt (.aff x y p) (slantLine m c) (hits x u+hits x v+hits x w) := by
  have r := PlanePoly.right.sum (((PlanePoly.const m).times .left).sum (.const c))
  refine OrderAt.removeUnit p (((barUnramified p nz u).mul (barUnramified p nz v)).mul
    (barUnramified p nz w)) r ?_ ?_
  · have := nzMul h.two nz
    grind
  intro X Y t
  have := s.eval X
  unfold barLine slantLine
  grind

theorem slantRamified (h : CurveData a b) (p : (0:k)*0 = poly a b x)
    (e : (0:k) = m*x+c) :
    OrderAt (.aff x 0 p) (slantLine m c) 1 := by
  have q := factorPoly a x
  refine ⟨_,_,q.sub ((PlanePoly.const m).times .right),q,?_,slopeLive h p,
    .all fun X Y t => ?_⟩
  · simp only [valueAt,Semiring.mul_zero]
    have := slopeLive h p
    grind
  have := factorDiff p t
  simp only [param,ite_true,localChart,slantLine,Field.zpow_one]
  grind

theorem hitsMark (p : y*y = poly a b x) (e : y = m*x+c)
    (q : t*t = poly a b u) (d : t = m*u+c) :
    mark (.aff u t q) (.aff x y p) = hits x u := by
  by_cases r : x = u
  · subst u; have eq : t = y := by grind
    rw [show Point.aff x t q = (Point.aff x y p : Point a b) by cases eq; rfl]
    simp [mark,hits]
  simp [mark,hits,r]

theorem simpleHit (h : CurveData a b) (p : (0:k)*0 = poly a b x)
    (e : (0:k) = m*x+c) (s : Slice a b m c u v w) :
    hits x u+hits x v+hits x w = 1 := by
  have t := s.eval x
  have z : (x-u)*(x-v)*(x-w) = 0 := by grind
  have c1 : x = u ∨ x = v ∨ x = w := by
    rcases Field.of_mul_eq_zero z with l|l
    · rcases Field.of_mul_eq_zero l with l|l <;> grind
    grind
  have distinct (a1 b1 c1 : k) (j : Slice a b m c a1 b1 c1) :
      ¬ (x = a1 ∧ x = b1) := by
    rintro ⟨rfl,rfl⟩
    exact regular h p (tangent j e) rfl
  have j := distinct _ _ _ s
  have z1 : Slice a b m c u w v := by
    clear distinct j c1 z t
    unfold Slice at *; grind
  have z2 : Slice a b m c v w u := by
    clear distinct j c1 z t
    unfold Slice at *; grind
  have j1 := distinct _ _ _ z1
  have j2 := distinct _ _ _ z2
  unfold hits
  split <;> split <;> split <;> grind

theorem slantOrder (h : CurveData a b) (s : Slice a b m c u v w)
    {i j o : k} (p : i*i = poly a b u) (q : j*j = poly a b v) (r : o*o = poly a b w)
    (l : i = m*u+c) (n : j = m*v+c) (ko : o = m*w+c) (P : Point a b) :
    OrderAt P (slantLine m c)
      (mark (.aff u i p) P+mark (.aff v j q) P+mark (.aff w o r) P-3*mark .origin P) := by
  cases P with
  | origin => simpa [mark] using slantPole a b m c
  | aff x y g =>
    by_cases e : y = m*x+c
    · rw [hitsMark g e p l,hitsMark g e q n,hitsMark g e r ko]
      have z : mark .origin (.aff x y g) = 0 := by simp [mark]
      rw [z,Int.mul_zero,Int.sub_zero]
      by_cases ny : y = 0
      · subst ny
        rw [simpleHit h g e s]
        exact slantRamified h g e
      exact slantUnramified h g ny e s
    have miss {t z : k} (d : z*z = poly a b t) (l : z = m*t+c) :
        mark (.aff t z d) (.aff x y g) = 0 := by
      simp only [mark]
      split
      · rename_i eq
        cases eq; contradiction
      · rfl
    rw [miss p l,miss q n,miss r ko,show mark .origin (.aff x y g) = 0 by simp [mark]]
    exact OrderAt.affUnit g (slantPoly _ _) (by unfold slantLine; grind)

#print axioms OrderAt.removeUnit
#print axioms slantUnramified
#print axioms slantRamified
#print axioms hitsMark
#print axioms simpleHit
#print axioms slantOrder
end
end ThetaWitness.OrdinaryModel.Cubic
