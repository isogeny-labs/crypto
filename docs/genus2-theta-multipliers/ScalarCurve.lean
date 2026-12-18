import ScalarLocal

/-! An open on which division by seven admits a uniform ordinate formula. -/
namespace ThetaWitness.OrdinaryModel.Cubic.Addition
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v m c z r t N D : k} {P Q : Point a b}

variable (d : CurveData a b)

def Safe (P : Point a b) : Prop :=
  onPatch false P ∧ onPatch true P ∧ onPatch false (multiple d P 6)

theorem finiteIff : onPatch false P ↔ P ≠ .origin := by
  cases P <;> simp [onPatch]

theorem safeIff : Safe d P ↔ P ≠ opp P ∧ multiple d P 6 ≠ .origin := by
  unfold Safe
  rw [finiteIff (P:=multiple d P 6)]
  cases P with
  | origin => simp [onPatch,opp]
  | aff x y e =>
    simp only [onPatch,opp]
    have two := d.two
    have f : y = -y → y = 0 := fun h =>
      (Field.of_mul_eq_zero (show 2*y = 0 by grind)).resolve_left two
    grind

theorem safeLift (s : Safe d (multiple d P 7)) : Safe d P := by
  letI := group d
  rw [safeIff] at s ⊢
  change (7:Int) • P ≠ -((7:Int) • P) ∧ (6:Int) • ((7:Int) • P) ≠ 0 at s
  change P ≠ -P ∧ (6:Int) • P ≠ 0
  constructor
  · intro e
    exact s.1 ((congrArg (fun x => (7:Int) • x) e).trans (IntModule.zsmul_neg _ _))
  intro e
  apply s.2
  rw [← IntModule.mul_zsmul,Int.mul_comm,IntModule.mul_zsmul,e,IntModule.zsmul_zero]

theorem chordValue (p : y*y = poly a b x) (q : v*v = poly a b u)
    (h : onPatch false (plus d (.aff u v q) (opp (.aff x y p)))) :
    2*v*y = (entry false false (plus d (.aff u v q) (opp (.aff x y p))) + u+x) *
      (u-x)*(u-x) - v*v - y*y := by
  have nv : ¬ (u = x ∧ v = - -y) := by
    rintro ⟨rfl,e⟩
    have : v = y := by grind
    clear e
    subst v
    rw [inverse] at h
    exact h
  have f : (-y)*(-y) = poly a b x := by grind
  obtain ⟨m,c,z,l,r,s⟩ := existsSlice d q f nv
  rw [opp,slant d q f s l r,point_eq s.third,entry]
  have i := s.1
  have j : m*(u-x) = v+y := by grind
  have w := congrArg (fun t => t*t) j
  grind

theorem finiteRatio {R : Ratio k} {i : Int} (p : Represents d R i)
    (h : onPatch false P) (g : onPatch false (multiple d P i)) :
    R.den (entry false false P) ≠ 0 ∧ R.num (entry false false P) =
      entry false false (multiple d P i) * R.den (entry false false P) := by
  cases P with
  | origin => exact False.elim h
  | aff x y e =>
    have m := p x y e
    cases hm : multiple d (.aff x y e) i <;> rw [hm] at m g
    · exact False.elim g
    exact m

#print axioms finiteIff
#print axioms safeIff
#print axioms safeLift
#print axioms chordValue
#print axioms finiteRatio
end
end ThetaWitness.OrdinaryModel.Cubic.Addition
