import Std
namespace Exposure

-- States may contain the full history. Each occurrence in next is
-- one allowed outcome. Repeated successors must retain multiplicity.
structure Rule (S : Type) where
  next : S → List S
  accept : S → Bool

variable {S : Type}

def count (r : Rule S) : Nat → S → Nat
  | 0, s => if r.accept s then 1 else 0
  | n+1, s => ((r.next s).map (count r n)).sum

-- A witness is an accepted path, carrying the product of the
-- numbers of allowed outcomes at its own successive nodes.
inductive Product (r : Rule S) : Nat → S → Nat → Prop where
  | stop {s} : r.accept s = true → Product r 0 s 1
  | step {s t n v} : t ∈ r.next s → Product r n t v →
      Product r (n+1) s ((r.next s).length * v)

theorem sumLimit (xs : List S) (f : S → Nat) (b : Nat)
    (h : ∀ t ∈ xs, f t ≤ b) :
    (xs.map f).sum ≤ xs.length * b := by
  induction xs with
  | nil => simp
  | cons a xs ih =>
    have ha := h a (by simp)
    have ht := ih (fun t m => h t (by simp [m]))
    simp only [List.map_cons, List.sum_cons, List.length_cons, Nat.add_mul, Nat.one_mul]
    omega

theorem oneLimit (xs : List S) (f : S → Nat) (u : S) (h : u ∈ xs) :
    f u ≤ (xs.map f).sum := by
  induction xs with
  | nil => simp at h
  | cons a xs ih =>
    simp only [List.map_cons, List.sum_cons]
    rcases List.mem_cons.mp h with rfl | m
    · omega
    · have := ih m
      omega

theorem positiveMax (xs : List S) (f : S → Nat)
    (h : 0 < (xs.map f).sum) :
    ∃ t ∈ xs, 0 < f t ∧ ∀ u ∈ xs, f u ≤ f t := by
  induction xs with
  | nil => simp at h
  | cons a xs ih =>
    simp only [List.map_cons, List.sum_cons] at h
    by_cases z : (xs.map f).sum = 0
    · refine ⟨a, by simp, by omega, ?_⟩
      intro u hu
      rcases List.mem_cons.mp hu with rfl | m
      · exact Nat.le_refl _
      · have le := oneLimit xs f u m
        omega
    · obtain ⟨t,mt,pt,ht⟩ := ih (by omega)
      by_cases c : f a ≤ f t
      · refine ⟨t, by simp [mt], pt, ?_⟩
        intro u hu
        rcases List.mem_cons.mp hu with rfl | m
        · exact c
        · exact ht u m
      · refine ⟨a, by simp, by omega, ?_⟩
        intro u hu
        rcases List.mem_cons.mp hu with rfl | m
        · exact Nat.le_refl _
        · exact Nat.le_trans (ht u m) (by omega)

theorem witness (r : Rule S) (n : Nat) (s : S) (h : 0 < count r n s) :
    ∃ v, Product r n s v ∧ count r n s ≤ v := by
  induction n generalizing s with
  | zero =>
    cases he : r.accept s with
    | false => simp [count, he] at h
    | true => exact ⟨1, .stop he, by simp [count, he]⟩
  | succ n ih =>
    rw [count] at h ⊢
    obtain ⟨t,m,pt,ht⟩ := positiveMax (r.next s) (count r n) h
    obtain ⟨v,w,hv⟩ := ih t pt
    exact ⟨_, .step m w, sumLimit _ _ _ (fun u mu => Nat.le_trans (ht u mu) hv)⟩

theorem exposure (r : Rule S) (n : Nat) (s : S) (b : Nat)
    (h : ∀ v, Product r n s v → v ≤ b) : count r n s ≤ b := by
  by_cases z : count r n s = 0
  · simp [z]
  obtain ⟨v,w,hv⟩ := witness r n s (Nat.pos_of_ne_zero z)
  exact Nat.le_trans hv (h v w)

end Exposure
#print axioms Exposure.witness
#print axioms Exposure.exposure
