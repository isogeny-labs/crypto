import LineNorm

/-! Doubling on the ordinary equation and the size of its point fibers. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y : k}

theorem halves (h : CurveData a b) (H : Closed k) (P : Point a b) :
    ∃ Q, multiple h Q 2 = P :=
  dividePoint h H (twiceRep h (oneRep h)) (Ratio.two a b) P

theorem zeroOrdinate (h : CurveData a b) (e : y*y = poly a b x)
    (d : multiple h (.aff x y e) 2 = .origin) : y = 0 := by
  letI := group h
  have eq : (Point.aff x y e : Point a b) = -Point.aff x y e := by
    change (2:Int) • Point.aff x y e = (0 : Point a b) at d
    grind
  change Point.aff x y e = opp (Point.aff x y e) at eq
  rw [opp] at eq
  have m : 2*y = 0 := by injection eq; grind
  exact (Field.of_mul_eq_zero m).resolve_left h.two

theorem capTwo (h : CurveData a b) :
    ∃ i : {P : Point a b // multiple h P 2 = .origin} → Fin 4, Function.Injective i := by
  obtain ⟨i,inj⟩ := (cubicTop a b).roots (Ne.symm Field.zero_ne_one)
  have root {x y : k} (e : y*y = poly a b x) (d : multiple h (.aff x y e) 2 = .origin) :
      poly a b x = 0 := by rw [← e,zeroOrdinate h e d,Semiring.zero_mul]
  let label : (P : Point a b) → multiple h P 2 = .origin → Fin 4
    | .origin,_ => 0
    | .aff x _ e,d => ⟨(i ⟨x,root e d⟩).val+1,by omega⟩
  refine ⟨fun P => label P.val P.property,?_⟩
  rintro ⟨P,p⟩ ⟨Q,q⟩ eq
  have w := congrArg Fin.val eq
  apply Subtype.ext
  cases P <;> cases Q <;> simp only [label,Fin.val_zero] at w
  · rfl
  · omega
  · omega
  case aff.aff x y e u v f =>
    have l : i ⟨x,root e p⟩ = i ⟨u,root f q⟩ := Fin.ext (by omega)
    have a : x = u := congrArg Subtype.val (inj l)
    have b : y = v := (zeroOrdinate h e p).trans (zeroOrdinate h f q).symm
    subst u v
    rfl

#print axioms halves
#print axioms zeroOrdinate
#print axioms capTwo
end
end ThetaWitness.OrdinaryModel.Cubic
