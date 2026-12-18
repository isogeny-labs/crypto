import PicardGerm

/-! Parameters and local values on both charts. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}

theorem PlanePoly.sub (p : PlanePoly f) (q : PlanePoly g) :
    PlanePoly (fun x y => f x y-g x y) := by
  have e : (fun x y => f x y-g x y) = (fun x y => f x y+(-1)*g x y) := by
    funext x y; grind
  rw [e]; exact p.sum ((PlanePoly.const _).times q)

def slopeFactor (a u x : k) := x*x+x*u+u*u+a

theorem factorPoly (a u : k) : PlanePoly (fun x _ => slopeFactor a u x) :=
  (((PlanePoly.left.times .left).sum (PlanePoly.left.times (.const u))).sum
    (.const (u*u))).sum (.const a)

theorem factorDiff (e : v*v = poly a b u) (p : y*y = poly a b x) :
    (x-u)*slopeFactor a u x = (y-v)*(y+v) := by
  unfold slopeFactor; unfold poly at e p; grind

theorem slopeLive (h : CurveData a b) (e : (0:k)*0 = poly a b u) :
    slopeFactor a u u ≠ 0 := by
  intro z
  unfold slopeFactor at z
  exact regular h e (m:=0) (by grind) rfl

def atO (a b w z : k) := 1-a*w*z-b*z*z

theorem atOPoly (a b : k) : PlanePoly (atO a b) :=
  ((PlanePoly.const 1).sub (((PlanePoly.const a).times .left).times .right)).sub
    (((PlanePoly.const b).times .right).times .right)

theorem atOZero (a b : k) : atO a b 0 0 = 1 := by unfold atO; grind

theorem originEquation (e : y*y = poly a b x) (nz : y ≠ 0) :
    x*y⁻¹*(x*y⁻¹)*x = atO a b (x*y⁻¹) y⁻¹ ∧
    x*y⁻¹*(x*y⁻¹)*(x*y⁻¹) = y⁻¹*atO a b (x*y⁻¹) y⁻¹ := by
  have := Field.mul_inv_cancel nz
  unfold atO
  unfold poly at e
  constructor <;> grind

theorem chartEq (H : Closed k) (h : CurveData a b) (p : PlanePoly l) (q : PlanePoly r)
    (e : Generic a b (fun x y => localChart P l x y = localChart P r x y)) :
    valueAt P l = valueAt P r := by
  cases P with
  | aff x y s =>
    exact PlanePoly.extend H h.two (cubicTop a b).isPoly
      ((cubicTop a b).nonzero (Ne.symm Field.zero_ne_one)) p q e x y s
  | origin =>
    obtain ⟨i,U,u,d,m⟩ := p.atInfinity
    obtain ⟨j,V,v,c,n⟩ := q.atInfinity
    have form : OnCurve (branch a b) (fun t w => U t w*w^j = V t w*w^i) := by
      have openSet := Almost.squarePull (Generic.and e (Generic.ordinate a b))
      refine Almost.mono (openSet.and (.away 0)) fun t a1 w bq => ?_
      have inv := Field.mul_inv_cancel a1.2
      let s := t⁻¹
      let y := w*(s*s*s)
      have pt : y*y = poly a b (s*s) := branchPoint inv bq
      have good := a1.1 s inv
      have eq : l (s*s*y⁻¹) y⁻¹ = r (s*s*y⁻¹) y⁻¹ := (good y pt).1
      have yz := Field.mul_inv_cancel (good y pt).2
      have tw : t*s = 1 := inv
      have z : w*y⁻¹ = t*t*t := by
        change w*(s*s*s)*y⁻¹ = 1 at yz
        calc
          _ = t*t*t*(w*(s*s*s)*y⁻¹) := by grind
          _ = _ := by rw [yz]; grind
      have u : w*(s*s*y⁻¹) = t := by grind
      dsimp only
      rw [m t w _ _ u z,n t w _ _ u z,eq]
      grind
    have e0 : (1:k)*1 = branch a b 0 := by rw [branchZero,Semiring.one_mul]
    have g := PlanePoly.extend H h.two (branchPoly a b) (branchLive a b)
      (u.times (PlanePoly.right.power j)) (v.times (PlanePoly.right.power i)) form 0 1 e0
    rw [d,c,Semiring.one_pow,Semiring.one_pow,Semiring.mul_one,Semiring.mul_one] at g
    exact g

theorem chartParam (P : Point a b) : ∃ L, PlanePoly L ∧ valueAt P L = 0 ∧
    ∀ x y, localChart P L x y = param P x y := by
  cases P with
  | origin => exact ⟨_,.left,rfl,fun _ _ => rfl⟩
  | aff u v p =>
    simp only [param]
    split
    · exact ⟨_,.right,by simp only [valueAt]; assumption,fun _ _ => rfl⟩
    exact ⟨_,PlanePoly.left.sub (.const u),by simp only [valueAt]; grind,fun _ _ => rfl⟩

theorem OrderAt.oneNonpos (H : Closed k) (h : CurveData a b)
    (p : OrderAt P (fun _ _ => 1) i) : i ≤ 0 := by
  by_cases hi : i ≤ 0
  · exact hi
  obtain ⟨L,R,u,v,_,nz,e⟩ := p
  obtain ⟨M,r,z,c⟩ := chartParam P
  have pos : 0 < i.toNat := by omega
  have t := chartEq (P:=P) H h v ((r.power i.toNat).times u) (e.mono fun x y _ w => by
    rw [chartMul]
    have a1 : localChart P (fun x y => M x y^i.toNat) x y = param P x y^i.toNat := by
      rw [← c]; cases P <;> rfl
    rw [a1,← Field.zpow_natCast,Int.toNat_of_nonneg (by omega)]
    grind)
  rw [valueMul] at t
  have d : valueAt P (fun x y => M x y^i.toNat) = valueAt P M^i.toNat := by cases P <;> rfl
  rw [d,z,show i.toNat = i.toNat-1+1 by omega,Semiring.pow_succ,Semiring.mul_zero,
    Semiring.zero_mul] at t
  exact (nz t).elim

theorem OrderAt.unique (H : Closed k) (h : CurveData a b)
    (p : OrderAt P f i) (q : OrderAt P f j) (nz : Live a b f) : i = j := by
  have one : Generic a b (fun x y => f x y*(f x y)⁻¹ = 1) :=
    Generic.mono nz fun _ _ _ e => Field.mul_inv_cancel e
  have l := ((p.mul (q.inv nz)).congr one).oneNonpos H h
  have r := ((q.mul (p.inv nz)).congr one).oneNonpos H h
  omega

#print axioms PlanePoly.sub
#print axioms factorPoly
#print axioms factorDiff
#print axioms slopeLive
#print axioms atOPoly
#print axioms atOZero
#print axioms originEquation
#print axioms chartEq
#print axioms chartParam
#print axioms OrderAt.oneNonpos
#print axioms OrderAt.unique
end
end ThetaWitness.OrdinaryModel.Cubic
