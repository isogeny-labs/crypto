import LineRatio

/-! Clear the common pole of the two lines on the Y chart.
    Both normalized local equations have value one at the origin. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b) {D : DivZero a b} {A B R S T : Point a b}

variable {m c n d : k}

def topLine (m c w z : k) := 1-m*w-c*z

theorem topPoly (m c : k) : PlanePoly (topLine m c) :=
  ((PlanePoly.const (1:k)).sub ((PlanePoly.const m).times .left)).sub
    ((PlanePoly.const c).times .right)

theorem topValue (m c : k) : topLine m c 0 0 = 1 := by unfold topLine; grind

theorem topEval (m c x : k) (t : y ≠ 0) :
    topLine m c (x*y⁻¹) y⁻¹ = slantLine m c x y * y⁻¹ := by
  have := Field.mul_inv_cancel t
  unfold topLine slantLine
  grind

theorem ratioOne (t : Translation h (line H D)) (P : Point a b)
    (o : D.coeff .origin = 0) (p : D.coeff P = 0)
    (ord : ∀ R, ∃ i j, OrderAt R (slantLine m c) i ∧ OrderAt R (slantLine n d) j ∧
      i - j = D.coeff R - D.coeff (plus h P R)) :
    Generic a b (fun x y => t.val P (point a b x y) * slantLine n d x y = slantLine m c x y) := by
  obtain ⟨z,e⟩ := ratioScale H h (t.slice P) (slantRatio a b m c).1 ord
  have eq := germEquation H h (offUnit H h (t.slice P) o (by rw [right]; exact p))
    ((PlanePoly.const z).times (topPoly m c)) (topPoly n d)
    ((e.and (Generic.ordinate a b)).mono fun x y _ v => by
      simp only [localChart,topEval _ _ _ v.2]
      rw [← Semiring.mul_assoc,v.1,Semiring.mul_assoc])
  rw [t.base] at eq
  simp only [valueAt,topValue,Semiring.mul_one] at eq
  rw [← eq] at e
  simpa only [Semiring.one_mul] using e

theorem ratioAt (t : Translation h (line H D)) (P : Point a b)
    (g : Generic a b (fun x y => t.val P (point a b x y) * slantLine n d x y = slantLine m c x y))
    (e : y*y = poly a b x) (u : D.coeff (.aff x y e) = 0)
    (v : D.coeff (plus h P (.aff x y e)) = 0) :
    t.val P (.aff x y e) * slantLine n d x y = slantLine m c x y :=
  germEquation H h (offUnit H h (t.slice P) u v) (slantPoly m c) (slantPoly n d) g

#print axioms topPoly
#print axioms topValue
#print axioms topEval
#print axioms ratioOne
#print axioms ratioAt
end
end ThetaSections.Line
