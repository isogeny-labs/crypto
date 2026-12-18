import LineShift

/-! A quotient regular at every point of the cubic is constant. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b)

include H h

theorem regularConstant (t : ∀ P : Point a b, ∃ L R, PlanePoly L ∧ PlanePoly R ∧
    valueAt P R ≠ 0 ∧ Generic a b (fun x y => f x y * localChart P R x y = localChart P L x y)) :
    ∃ c, Generic a b (fun x y => f x y = c) := by
  apply noSimplePole H h
  · intro x y e
    exact t (.aff x y e)
  obtain ⟨L,R,l,r,z,g⟩ := t .origin
  refine ⟨_,_,PlanePoly.left.times l,r,z,(g.and (Generic.ordinate a b)).mono
    fun x y _ e w s i j => ?_⟩
  have n := Field.inv_mul_cancel e.2
  have a1 : w = x*y⁻¹ := by grind
  have a2 : s = y⁻¹ := by grind
  subst w s
  have m := e.1
  simp only [localChart] at m
  rw [Semiring.mul_assoc,m]

theorem everywhereConstant {u : Point a b → k} (t : ∀ P, Frac (curve P) P u) :
    ∃ c, ∀ P, u P = c := by
  obtain ⟨c,g⟩ := regularConstant H h (f:=fun x y => u (point a b x y)) fun P => by
    obtain ⟨L,R,l,r,n,_,e⟩ := germValue H h (t P)
    exact ⟨L,R,l,r,n,e⟩
  refine ⟨c,fun P => ?_⟩
  obtain ⟨L,R,l,r,n,d,e⟩ := germValue H h (t P)
  have j := chartEq H h l ((PlanePoly.const c).times r) ((g.and e).mono fun x y _ m => by
    rw [chartMul,← m.2]
    dsimp only
    rw [m.1]
    cases P <;> rfl)
  rw [valueMul,d] at j
  have w : valueAt P (fun _ _ => c) = c := by cases P <;> rfl
  rw [w] at j
  have := Field.mul_inv_cancel n
  grind

theorem sliceRatio {F : Frames (curve (a:=a) (b:=b))} {u v : Point a b → k}
    (p : Slice h F P u) (q : Slice h F P v) (Q : Point a b) :
    u Q = (u .origin * (v .origin)⁻¹) * v Q := by
  have t : ∀ R, UnitAt curve R (fun z => u z * (v z)⁻¹) := by
    intro R
    refine ((p.2 R).mul (q.2 R).inv).eq fun z => ?_
    have := Field.mul_inv_cancel (q.1 z)
    have n := F.nz (plus h P R) (plus h P z)
    have m := Field.mul_inv_cancel (nzMul (nzMul (q.1 z) (F.nz R z))
      (show (F.scale (plus h P R) (plus h P z))⁻¹ ≠ 0 from fun e => n (Field.inv_eq_zero_iff.mp e)))
    grind
  obtain ⟨c,w⟩ := everywhereConstant H h fun R => (t R).1
  rw [w,← w Q,Semiring.mul_assoc,Field.inv_mul_cancel (q.1 Q),Semiring.mul_one]

#print axioms regularConstant
#print axioms everywhereConstant
#print axioms sliceRatio
end
end ThetaSections.Line
