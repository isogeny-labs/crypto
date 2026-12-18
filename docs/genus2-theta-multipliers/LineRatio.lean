import LineOrders

/-! Compare the normalized translation with a ratio having the same divisor. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b) {D : DivZero a b} {A B R S T : Point a b}

variable {u : Point a b → k}

theorem offUnit (w : Slice h (line H D) P u) (p : D.coeff R = 0)
    (q : D.coeff (plus h P R) = 0) : UnitAt curve R u :=
  (w.2 R).eq fun z => by
    dsimp only [line]
    rw [weightOff D p,weightOff D q,Field.inv_one,Semiring.mul_one,Semiring.mul_one]

include H h in
theorem germEquation (w : UnitAt curve R u) (p : PlanePoly l) (q : PlanePoly r)
    (e : Generic a b (fun x y => u (point a b x y) * localChart R r x y = localChart R l x y)) :
    u R * valueAt R r = valueAt R l := by
  obtain ⟨L,M,s,t,n,d,g⟩ := germValue H h w.1
  have j := chartEq H h (P:=R) (s.times q) (t.times p) ((g.and e).mono fun x y _ m => by
    rw [chartMul,chartMul]
    have a := m.1
    dsimp only at a
    rw [← a,Semiring.mul_assoc,CommSemiring.mul_comm (localChart R M x y),
      ← Semiring.mul_assoc,m.2,CommSemiring.mul_comm])
  rw [valueMul,valueMul,d] at j
  have := Field.mul_inv_cancel n
  grind

include H h in
theorem equalOrders
    (p : ∀ R : Point a b, OrderAt R f 0) : ∃ c, Generic a b (fun x y => f x y = c) := by
  apply regularConstant H h
  intro R
  obtain ⟨L,M,s,t,_,n,e⟩ := p R
  refine ⟨L,M,s,t,n,?_⟩
  simpa only [Field.zpow_zero,Semiring.one_mul] using e

theorem ratioScale (w : Slice h (line H D) P u) (n : Live a b l)
    (ord : ∀ R, ∃ i j, OrderAt R l i ∧ OrderAt R r j ∧ i - j = D.coeff R - D.coeff (plus h P R)) :
    ∃ c, Generic a b (fun x y => u (point a b x y) * r x y = c * l x y) := by
  have m (R : Point a b) :
      OrderAt R (fun x y => u (point a b x y) * r x y * (l x y)⁻¹) 0 := by
    obtain ⟨i,j,s,t,e⟩ := ord R
    have g := ((sliceOrder H h w R).mul t).mul (s.inv n)
    rwa [show D.coeff R - D.coeff (plus h P R) + j + -i = 0 by omega] at g
  obtain ⟨c,e⟩ := equalOrders H h m
  exact ⟨c,(e.and n).mono fun x y _ v => by
    have a := v.1
    rw [← a,Semiring.mul_assoc,Field.inv_mul_cancel v.2,Semiring.mul_one]⟩

#print axioms offUnit
#print axioms germEquation
#print axioms equalOrders
#print axioms ratioScale
end
end ThetaSections.Line
