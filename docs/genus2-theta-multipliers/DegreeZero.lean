import DegreeForms

/-! A cofinite constant abscissa forces an additive map to vanish.
    This includes constant values at finite abscissas. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

variable {P Q : Point a b} {F : Point a b → Point a b}

theorem At.sign (p : At P X Z) (q : At Q X Z) : P = Q ∨ P = opp Q := by
  cases P <;> cases Q <;> simp only [At] at p q
  · exact .inl rfl
  · grind
  · grind
  case aff.aff x y e u v f =>
    have c := (Field.of_mul_eq_zero (show (x-u)*Z = 0 by grind)).resolve_right p.1
    have d : x = u := by grind
    subst u
    rcases signs e f with rfl|rfl
    · exact .inl rfl
    · exact .inr rfl

def abscissa : Point a b → k
  | .origin => 0
  | .aff x _ _ => x

theorem Closed.pointWitness (H : Closed k) {p : Point a b → Prop} (e : Almost p) :
    ∃ P, p P := by
  obtain ⟨l,hl⟩ := e
  obtain ⟨x,hx⟩ := H.fresh (l.map abscissa)
  obtain ⟨y,f⟩ := H.square (poly a b x)
  exact ⟨.aff x y f,hl _ fun bad => hx (List.mem_map.mpr ⟨_,bad,rfl⟩)⟩

theorem Closed.pointAvoid (H : Closed k) (a b t : k) :
    Almost (fun P : Point a b => abscissa P ≠ t) := by
  obtain ⟨v,g⟩ := H.square (poly a b t)
  refine ⟨[.origin,.aff t v g,opp (.aff t v g)],?_⟩
  rintro (_|⟨x,y,e⟩) h rfl
  · simp at h
  rcases signs e g with rfl|rfl <;> simp [opp,abscissa] at h

theorem Closed.points (H : Closed k) {p : Point a b → Prop}
    (h : Almost (fun t => ∀ y e, p (.aff t y e))) : Almost p := by
  obtain ⟨l,f⟩ := h
  have away : Almost (fun P : Point a b => abscissa P ∉ l) := by
    clear f
    induction l with
    | nil => exact .all (by simp)
    | cons x l ih =>
      exact ((H.pointAvoid a b x).and ih).mono fun P e => by simpa using e
  refine (away.and (.away .origin)).mono ?_
  rintro (_|⟨x,y,e⟩) u
  · exact (u.2 rfl).elim
  exact f x u.1 y e

theorem Almost.translate {E : Type} [IntModule E] {p : E → Prop} (h : Almost p) (R : E) :
    Almost (fun P => p (P+R)) := by
  obtain ⟨l,f⟩ := h
  refine ⟨l.map (fun Q => Q-R),fun P u => f _ fun bad => ?_⟩
  exact u (List.mem_map.mpr ⟨_,bad,by grind⟩)

theorem cancelSign {E : Type} [IntModule E] {x y : E}
    (h : x+y = x ∨ x+y = -x) (t : x+x = 0) : y = 0 := by
  have n : -x = x := by
    calc
      _ = -x + (x+x) := by rw [t,AddCommMonoid.add_zero]
      _ = x := by grind
  rw [n] at h
  grind

theorem Chart.zero (H : Closed k) (h : CurveData a b) (p : Chart F 0)
    (add : ∀ P Q, F (plus h P Q) = plus h (F P) (F Q)) :
    ∀ R, F R = .origin := by
  letI := group h
  change ∀ P Q, F (P+Q) = F P + F Q at add
  have fixed {f : k → k} {c : k} (r : Top 0 c f) : ∀ t, f t = c := by
    cases r; exact fun _ => rfl
  have e : Almost (fun P => At (F P) p.x p.z) := by
    apply H.points
    refine p.agrees.mono fun t r y f => ?_
    rw [← fixed p.left t,← fixed p.right t]
    exact r y f
  have twiceZero (R : Point a b) : F R + F R = 0 := by
    obtain ⟨P,u,v,w⟩ := H.pointWitness (e.and ((e.translate R).and (e.translate (R+R))))
    have l := v.sign u
    have r := w.sign u
    change F (P+R) = F P ∨ F (P+R) = -F P at l
    change F (P+(R+R)) = F P ∨ F (P+(R+R)) = -F P at r
    rw [add] at l
    rw [add,add R R] at r
    grind
  intro R
  obtain ⟨P,u,v⟩ := H.pointWitness (e.and (e.translate R))
  have l := v.sign u
  change F (P+R) = F P ∨ F (P+R) = -F P at l
  rw [add] at l
  change F R = 0
  exact cancelSign l (twiceZero P)

#print axioms At.sign
#print axioms Closed.pointWitness
#print axioms Closed.pointAvoid
#print axioms Closed.points
#print axioms Almost.translate
#print axioms cancelSign
#print axioms Chart.zero
end
end ThetaWitness.OrdinaryModel.Cubic
