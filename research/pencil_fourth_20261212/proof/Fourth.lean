import Std
namespace Fourth

variable {V C : Type}
-- Rows carry arbitrary integer multipliers, with either orientation.
structure Term (V : Type) where
  i : V
  j : V
  w : Int

def evalOn (rows : List (Term V)) (f : V → Int) : Int :=
  (rows.map (fun e => e.w * (f e.i - f e.j))).sum

def Cert (G : V → V → Prop) (s t : V) : Prop :=
  ∃ rows : List (Term V), (∀ e ∈ rows, G e.i e.j) ∧
    ∀ f : V → Int, evalOn rows f = f s - f t

theorem vanish (G : V → V → Prop) (f : V → Int)
    (flat : ∀ i j, G i j → f i = f j)
    (rows : List (Term V)) (ok : ∀ e ∈ rows, G e.i e.j) :
    evalOn rows f = 0 := by
  induction rows with
  | nil => rfl
  | cons e es ih =>
    have x := flat e.i e.j (ok e (by simp))
    have y := ih (fun a h => ok a (by simp [h]))
    simp [evalOn, x] at y ⊢
    exact y

def Trap (G : V → V → Prop) (s t : V) (r : V → V) : Prop :=
  ∃ A : V → Prop, A s ∧ ¬ A t ∧ ¬ A (r t) ∧
    ∀ i j, G i j → (A i ↔ A j) ∧ ¬ A (r i) ∧ ¬ A (r j)

-- No list of old receipts plus any part of the new matching works.
theorem obstruct (G : V → V → Prop) (s t : V) (r : V → V)
    (inv : ∀ i, r (r i) = i) (h : Trap G s t r) :
    ¬ Cert (fun i j => G i j ∨ j = r i) s t := by
  classical
  obtain ⟨A, hs, ht, hr, old⟩ := h
  let f := fun i => if A i ∨ A (r i) then (1:Int) else 0
  have flat : ∀ i j, G i j ∨ j = r i → f i = f j := by
    intro i j hij
    rcases hij with e | rfl
    · obtain ⟨a, b, c⟩ := old i j e
      simp [f, a, b, c]
    · simp [f, inv, or_comm]
  rintro ⟨rows, ok, cert⟩
  have bad := vanish _ f flat rows ok
  rw [cert f] at bad
  simp [f, hs, ht, hr] at bad

noncomputable def hits (cs : List C) (P : C → Prop) : Nat := by
  classical
  exact (cs.filter (fun c => decide (P c))).length

-- Count the forced fourth purchases, with no independence assumption
-- on the old graph, the component witness or the stopping rule.
theorem forced (G : V → V → Prop) (s t : V) (r : C → V → V)
    (inv : ∀ c i, r c (r c i) = i) (paid : C → Prop)
    (finish : ∀ c, ¬ paid c → Cert (fun i j => G i j ∨ j = r c i) s t)
    (cs : List C) :
    hits cs (fun c => Trap G s t (r c)) ≤ hits cs paid := by
  classical
  induction cs with
  | nil => simp [hits]
  | cons c cs ih =>
    have imp : Trap G s t (r c) → paid c := by
      intro h
      apply Classical.byContradiction
      intro hn
      exact obstruct G s t (r c) (inv c) h (finish c hn)
    simp only [hits, List.filter_cons] at *
    by_cases x : Trap G s t (r c)
    · simp [x, imp x, ih]
    · by_cases y : paid c <;> simp [x,y] <;> omega
end Fourth
#print axioms Fourth.vanish
#print axioms Fourth.obstruct
#print axioms Fourth.forced
