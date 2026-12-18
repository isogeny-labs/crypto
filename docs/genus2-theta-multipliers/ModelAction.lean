import ModelPower

/-! Coordinate Frobenius on a short cubic defined over the quadratic
    field. Root existence is required only for surjectivity. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section

variable {k : Type} [Field k] [IsCharP k FrobField.primeSize]
  {a b x y u v m c z : k} (ha : a^size = a) (hb : b^size = b)

include ha hb

theorem stable : y^size*y^size = poly a b (x^size) ↔ y*y = poly a b x := by
  have rhs : (poly a b x)^size = poly a b (x^size) := by
    unfold poly
    rw [FrobField.add,FrobField.add,CommSemiring.mul_pow,CommSemiring.mul_pow,
      CommSemiring.mul_pow,ha,hb]
  rw [← rhs,← CommSemiring.mul_pow]
  exact ⟨fun e => FrobField.inject e, fun e => congrArg (fun w : k => w^size) e⟩

theorem onCurve (e : y*y = poly a b x) :
    powerMap (.aff x y e) = .aff (x^size) (y^size) ((stable ha hb).mpr e) :=
  point_eq _

theorem Slice.power (s : Slice a b m c x u z) :
    Slice a b (m^size) (c^size) (x^size) (u^size) (z^size) := by
  obtain ⟨l,i,j⟩ := s
  have f := congrArg (fun t : k => t^size) l
  have g := congrArg (fun t : k => t^size) i
  have r := congrArg (fun t : k => t^size) j
  simp only [FrobField.add,FrobField.sub,CommSemiring.mul_pow,FrobField.two,ha,hb] at f g r
  exact ⟨f,g,r⟩

omit ha hb in
theorem along (e : y = m*x+c) : y^size = m^size*x^size+c^size := by
  rw [e,FrobField.add,CommSemiring.mul_pow]

theorem preserve (d : CurveData a b) (P Q : Point a b) :
    powerMap (plus d P Q) = plus d (powerMap P) (powerMap Q) := by
  cases P with
  | origin => rfl
  | aff x y p =>
    cases Q with
    | origin => rw [right]; exact (right d _).symm
    | aff u v q =>
      rw [onCurve ha hb p,onCurve ha hb q]
      by_cases h : x = u ∧ y = -v
      · have pair : x^size = u^size ∧ y^size = -(v^size) :=
          ⟨congrArg (fun w : k => w^size) h.1, by rw [h.2,FrobField.neg]⟩
        have eq : plus d (.aff x y p) (.aff u v q) = .origin :=
          (result d p q).choose_spec.1 h
        rw [eq]
        exact ((result d ((stable ha hb).mpr p) ((stable ha hb).mpr q)).choose_spec.1 pair).symm
      obtain ⟨m,c,z,l,r,s⟩ := existsSlice d p q h
      rw [slant d p q s l r,point_eq s.third,onCurve ha hb s.third,
          slant d _ _ (Slice.power ha hb s) (along l) (along r)]
      rw [← point_eq ((stable ha hb).mpr s.third),FrobField.neg,FrobField.add,CommSemiring.mul_pow]

theorem injective : Function.Injective (powerMap (a:=a) (b:=b)) := by
  intro P Q e
  cases P <;> cases Q
  · rfl
  · rw [powerMap,onCurve ha hb] at e; cases e
  · rw [onCurve ha hb,powerMap] at e; cases e
  case aff.aff x y p u v q =>
    rw [onCurve ha hb p,onCurve ha hb q] at e
    obtain ⟨hx,hy⟩ := Point.aff.inj e
    have ex : x = u := FrobField.inject hx
    have ey : y = v := FrobField.inject hy
    subst u v
    rfl

theorem onto (roots : ∀ t : k, ∃ r, r^size = t) (P : Point a b) :
    ∃ Q, powerMap Q = P := by
  cases P with
  | origin => exact ⟨.origin,rfl⟩
  | aff x y e =>
    obtain ⟨u,rfl⟩ := roots x
    obtain ⟨v,rfl⟩ := roots y
    exact ⟨.aff u v ((stable ha hb).mp e),onCurve ha hb _⟩

#print axioms stable
#print axioms onCurve
#print axioms Slice.power
#print axioms along
#print axioms preserve
#print axioms injective
#print axioms onto
end
end ThetaWitness.OrdinaryModel.Cubic
