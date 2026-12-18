import DegreeCompose

/-! Rational functions on the abscissa line. Removing a common root
    changes the domain of agreement by at most one input. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

variable {n : Nat} {f g X' Z' : k → k} {F : Point a b → Point a b}

theorem Chart.reduce (H : Closed k) (p : Top n x X') (q : Top n y Z')
    (h : Almost (fun t => ∀ u e, At (F (.aff t u e)) (X' t) (Z' t))) :
    ∃ d, Nonempty (Chart F d) := by
  induction n generalizing x y X' Z' with
  | zero =>
    cases p
    cases q
    by_cases l : x ≠ 0 ∨ y ≠ 0
    · exact ⟨0,⟨⟨_,_,_,_,Top.constant x,Top.constant y,l,fun _ => l,h⟩⟩⟩
    obtain ⟨t,r⟩ := H.witness h
    obtain ⟨u,e⟩ := H.square (poly a b t)
    have s := r u e
    generalize F (.aff t u e) = P at s
    cases P <;> simp only [At] at s <;> grind
  | succ n ih =>
    by_cases l : x ≠ 0 ∨ y ≠ 0
    · by_cases r : ∃ t, X' t = 0 ∧ Z' t = 0
      · obtain ⟨t,d,c⟩ := r
        obtain ⟨A,L,m⟩ := p.divide t
        obtain ⟨B,R,w⟩ := q.divide t
        refine ih L R ((h.and (.away t)).mono fun s u v e => ?_)
        have nz : s-t ≠ 0 := by grind
        have eq := Field.mul_inv_cancel nz
        have i := m s
        have j := w s
        rw [show A s = (s-t)⁻¹*X' s by grind,show B s = (s-t)⁻¹*Z' s by grind]
        exact (u.1 v e).scale (by intro bad; exact Field.zero_ne_one (α:=k) (by grind))
      exact ⟨_,⟨⟨_,_,_,_,p,q,l,by grind,h⟩⟩⟩
    have ex : x = 0 := by grind
    have ey : y = 0 := by grind
    subst x y
    obtain ⟨_,p⟩ := p.drop
    obtain ⟨_,q⟩ := q.drop
    exact ih p q h

def Fraction (f : k → k) : Prop :=
  ∃ X Z, Poly X ∧ Poly Z ∧ Almost (fun t => Z t ≠ 0 ∧ X t = f t*Z t)

theorem Poly.fraction (p : Poly f) : Fraction f :=
  ⟨_,_,p,(Top.constant 1).isPoly,.all fun _ => ⟨Ne.symm Field.zero_ne_one,
    (Semiring.mul_one _).symm⟩⟩

theorem Fraction.const (a : k) : Fraction (fun _ => a) := (Top.constant a).isPoly.fraction

theorem Fraction.times (p : Fraction f) (q : Fraction g) : Fraction (fun t => f t*g t) := by
  obtain ⟨_,_,l,r,h⟩ := p
  obtain ⟨_,_,s,t,e⟩ := q
  exact ⟨_,_,l.times s,r.times t,(h.and e).mono fun _ u => ⟨nzMul u.1.1 u.2.1,by grind⟩⟩

theorem Fraction.sub (p : Fraction f) (q : Fraction g) : Fraction (fun t => f t-g t) := by
  obtain ⟨_,_,l,r,h⟩ := p
  obtain ⟨_,_,s,t,e⟩ := q
  exact ⟨_,_,(l.times t).sub (s.times r),r.times t,
    (h.and e).mono fun _ u => ⟨nzMul u.1.1 u.2.1,by grind⟩⟩

theorem Fraction.inv (p : Fraction f) (nz : Almost (fun t => f t ≠ 0)) :
    Fraction (fun t => (f t)⁻¹) := by
  obtain ⟨X,Z,l,r,h⟩ := p
  refine ⟨_,_,r,l,(h.and nz).mono fun t e => ?_⟩
  rw [e.1.2]
  have := Field.mul_inv_cancel e.2
  exact ⟨nzMul e.2 e.1.1,by grind⟩

theorem Fraction.compare (p : Fraction f) (q : Fraction g) :
    Almost (fun t => f t = g t) ∨ Almost (fun t => f t ≠ g t) := by
  obtain ⟨X,Z,⟨_,_,s⟩,_,e⟩ := p.sub q
  rcases s.either with z|nz
  · refine .inl (e.mono fun t u => ?_)
    have := (Field.of_mul_eq_zero (show (f t-g t)*Z t = 0 by have := z t; grind)).resolve_right u.1
    grind
  exact .inr ((e.and nz).mono fun t u h => u.2 (by grind))

theorem cubicTop (a b : k) : Top 3 1 (poly a b) := by
  have t := Top.variableX (k:=k)
  exact (((((t.times t).times t).lower (t.scale a) (by decide)).lower
    (Top.constant b) (by decide)).adjust rfl (by grind))

#print axioms Chart.reduce
#print axioms Poly.fraction
#print axioms Fraction.const
#print axioms Fraction.times
#print axioms Fraction.sub
#print axioms Fraction.inv
#print axioms Fraction.compare
#print axioms cubicTop
end
end ThetaWitness.OrdinaryModel.Cubic
