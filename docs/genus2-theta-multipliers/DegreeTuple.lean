import DegreeSymmetric

/-! Equality off finitely many abscissas and exact degrees of reduced
    projective tuples. The tuple index need not be finite. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

def Almost {α : Type} (p : α → Prop) : Prop :=
  ∃ l : List α, ∀ t, t ∉ l → p t

theorem Almost.all {α : Type} {p : α → Prop} (h : ∀ t, p t) : Almost p :=
  ⟨[],fun t _ => h t⟩

theorem Almost.away {α : Type} (t : α) : Almost (fun x => x ≠ t) :=
  ⟨[t],by simp⟩

theorem Almost.and {α : Type} {p q : α → Prop} (h : Almost p) (g : Almost q) :
    Almost (fun t => p t ∧ q t) := by
  obtain ⟨l,e⟩ := h
  obtain ⟨r,d⟩ := g
  exact ⟨l++r,fun t u => ⟨e t (by simp at u; exact u.1),d t (by simp at u; exact u.2)⟩⟩

theorem Almost.mono {α : Type} {p q : α → Prop} (h : Almost p)
    (g : ∀ t, p t → q t) : Almost q := by
  obtain ⟨l,e⟩ := h
  exact ⟨l,fun t u => g t (e t u)⟩

theorem Top.vanish (l : List k) :
    ∃ f, Top l.length (1:k) f ∧ ∀ t ∈ l, f t = 0 := by
  induction l with
  | nil => exact ⟨_,Top.constant _,by simp⟩
  | cons x l ih =>
    obtain ⟨f,p,h⟩ := ih
    have m := p.times (Top.variableX.minus (Top.constant x) (by decide))
    rw [Semiring.mul_one] at m
    refine ⟨_,m,fun t u => ?_⟩
    rcases List.mem_cons.mp u with rfl|v
    · grind
    · rw [h t v,Semiring.zero_mul]

theorem Closed.fresh (H : Closed k) (l : List k) : ∃ t, t ∉ l := by
  obtain ⟨f,p,h⟩ := Top.vanish ((0:k)::l)
  have pos : 0 < ((0:k)::l).length := by simp
  obtain ⟨t,e⟩ := H.root (p.minus (Top.constant 1) pos) pos (Ne.symm Field.zero_ne_one)
  refine ⟨t,fun u => ?_⟩
  have := h t (List.mem_cons_of_mem _ u)
  exact Field.zero_ne_one (α := k) (by grind)

theorem Closed.witness {p : k → Prop} (H : Closed k) (h : Almost p) : ∃ t, p t := by
  obtain ⟨l,e⟩ := h
  obtain ⟨t,u⟩ := H.fresh l
  exact ⟨t,e t u⟩

variable {n m : Nat} {f g : k → k}

theorem Top.drop (h : Top (n+1) 0 f) : ∃ a, Top n a f := by
  induction n generalizing f with
  | zero =>
    cases h with
    | step p d =>
      cases p
      exact ⟨d,(Top.constant d).change (by intro t; grind)⟩
  | succ n ih =>
    cases h with
    | step p d =>
      obtain ⟨c,q⟩ := ih p
      exact ⟨c,q.step d⟩

theorem Top.nonzero (p : Top n a f) (nz : a ≠ 0) : Almost (fun t => f t ≠ 0) := by
  induction n generalizing f with
  | zero => cases p; exact .all fun _ => nz
  | succ n ih =>
    by_cases root : ∃ u, f u = 0
    · obtain ⟨u,r⟩ := root
      obtain ⟨g,q,h⟩ := p.divide u
      refine ((ih q).and (.away u)).mono fun t e => ?_
      have eq := h t
      have ne := nzMul (show t-u ≠ 0 by grind) e.1
      grind
    exact .all fun t e => root ⟨t,e⟩

theorem Top.either (p : Top n a f) : (∀ t, f t = 0) ∨ Almost (fun t => f t ≠ 0) := by
  induction n generalizing a f with
  | zero =>
    cases p
    by_cases h : a = 0
    · exact .inl fun _ => h
    exact .inr (.all fun _ => h)
  | succ n ih =>
    by_cases h : a = 0
    · subst a
      obtain ⟨c,q⟩ := p.drop
      exact ih q
    exact .inr (p.nonzero h)

def Poly (f : k → k) : Prop := ∃ n a, Top n a f

theorem Top.isPoly (p : Top n a f) : Poly f := ⟨_,_,p⟩

theorem Poly.times (p : Poly f) (q : Poly g) : Poly (fun t => f t * g t) := by
  obtain ⟨_,_,p⟩ := p
  obtain ⟨_,_,q⟩ := q
  exact (p.times q).isPoly

theorem Poly.align (p : Poly f) (q : Poly g) :
    ∃ n a b, Top n a f ∧ Top n b g := by
  obtain ⟨i,_,p⟩ := p
  obtain ⟨j,_,q⟩ := q
  exact ⟨i+j+1,_,_,p.raise (by omega),q.raise (by omega)⟩

theorem Poly.sub (p : Poly f) (q : Poly g) : Poly (fun t => f t - g t) := by
  obtain ⟨_,_,_,u,v⟩ := p.align q
  exact (u.sub v).isPoly

theorem Poly.eq (H : Closed k) (p : Poly f) (q : Poly g)
    (h : Almost (fun t => f t = g t)) : ∀ t, f t = g t := by
  obtain ⟨_,_,s⟩ := p.sub q
  rcases s.either with z|nz
  · intro t; have := z t; grind
  obtain ⟨t,u,v⟩ := H.witness (h.and nz)
  exact (v (by grind)).elim

variable {ι : Type} {F G : ι → k → k}

structure Reduced (n : Nat) (F : ι → k → k) : Prop where
  lead : ∃ i a, Top n a (F i) ∧ a ≠ 0
  bound : ∀ i, ∃ a, Top n a (F i)
  valid : ∀ t, ∃ i, F i t ≠ 0

theorem Reduced.poly (p : Reduced n F) (i : ι) : Poly (F i) := ⟨_,p.bound i⟩

/- Divide the two distinguished entries only. The full tuples stay
   fixed so their nonvanishing remains available at repeated roots. -/
theorem Reduced.divideBound (H : Closed k) (h : ∀ i, Poly (F i)) (r : ∀ i, Poly (G i))
    (ok : ∀ t, ∃ i, F i t ≠ 0) (p : Top n a f) (nz : a ≠ 0)
    (q : Top m b g) (live : ∃ t, g t ≠ 0)
    (eq : ∀ i, Almost (fun t => f t * G i t = g t * F i t)) : n ≤ m := by
  induction n generalizing m f g with
  | zero => omega
  | succ n ih =>
    obtain ⟨u,fu⟩ := H.root p (by omega) nz
    obtain ⟨i,ne⟩ := ok u
    have hu := Poly.eq H (p.isPoly.times (r i)) (q.isPoly.times (h i)) (eq i) u
    have gu := (Field.of_mul_eq_zero (show g u * F i u = 0 by grind)).resolve_right ne
    obtain ⟨t,gt⟩ := live
    cases m with
    | zero => cases q; exact (gt gu).elim
    | succ m =>
      obtain ⟨s,ps,ds⟩ := p.divide u
      obtain ⟨v,qv,dv⟩ := q.divide u
      have vt : v t ≠ 0 := by have := dv t; grind
      refine Nat.succ_le_succ (ih ps qv ⟨t,vt⟩ ?_)
      intro j
      refine ((eq j).and (.away u)).mono fun x e => ?_
      have := ds x
      have := dv x
      have c := (Field.of_mul_eq_zero
        (show (x-u)*(s x*G j x - v x*F j x) = 0 by grind)).resolve_left (by grind)
      grind

theorem Reduced.le (H : Closed k) (p : Reduced n F) (q : Reduced m G)
    (eq : ∀ i j, Almost (fun t => F i t*G j t = G i t*F j t)) : n ≤ m := by
  obtain ⟨i,a,s,nz⟩ := p.lead
  obtain ⟨b,v⟩ := q.bound i
  refine Reduced.divideBound H p.poly q.poly p.valid s nz v ?_ (eq i)
  obtain ⟨t,ft⟩ := H.witness (s.nonzero nz)
  obtain ⟨j,gt⟩ := q.valid t
  have e := Poly.eq H ((p.poly i).times (q.poly j)) ((q.poly i).times (p.poly j)) (eq i j) t
  exact ⟨t,fun bad => nzMul ft gt (by grind)⟩

theorem Reduced.unique (H : Closed k) (p : Reduced n F) (q : Reduced m G)
    (eq : ∀ i j, Almost (fun t => F i t*G j t = G i t*F j t)) : n = m :=
  Nat.le_antisymm (p.le H q eq) (q.le H p fun i j => (eq i j).mono fun _ e => e.symm)

#print axioms Almost.all
#print axioms Almost.away
#print axioms Almost.and
#print axioms Almost.mono
#print axioms Top.vanish
#print axioms Closed.fresh
#print axioms Closed.witness
#print axioms Top.drop
#print axioms Top.nonzero
#print axioms Top.either
#print axioms Top.isPoly
#print axioms Poly.times
#print axioms Poly.align
#print axioms Poly.sub
#print axioms Poly.eq
#print axioms Reduced.poly
#print axioms Reduced.divideBound
#print axioms Reduced.le
#print axioms Reduced.unique
end
end ThetaWitness.OrdinaryModel.Cubic
