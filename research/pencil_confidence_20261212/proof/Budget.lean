import Std
namespace Budget

-- Test a strip of width n on each side of a boundary, starting
-- at the interface and moving outwards. Each step compares two labels.
def miss (v w : Bool) : Nat := if v = w then 0 else 1
def errors (a b : Bool) (l r : Nat → Bool) : Nat → Nat
  | 0 => 0
  | n+1 => errors a b l r n + miss a (l n) + miss b (r n)

theorem oscillation (a b : Bool) (diff : a ≠ b)
    (l r : Nat → Bool) (n : Nat)
    (few : errors a b l r n < n) :
    ∃ i < n, l i ≠ r i := by
  induction n with
  | zero => omega
  | succ n ih =>
    by_cases step : l n = r n
    · have lo : 1 ≤ miss a (l n) + miss b (r n) := by
        unfold miss
        grind
      rw [errors] at few
      obtain ⟨i,hi,ne⟩ := ih (by omega)
      exact ⟨i,by omega,ne⟩
    · exact ⟨n,by omega,step⟩

theorem jump (f : Int → Bool) (x y : Int) (le : x ≤ y)
    (diff : f x ≠ f y) :
    ∃ t : Int, x ≤ t ∧ t < y ∧ f t ≠ f (t+1) := by
  have aux : ∀ n : Nat, ∀ z : Int, z-x = n → f x ≠ f z →
      ∃ t : Int, x ≤ t ∧ t < z ∧ f t ≠ f (t+1) := by
    intro n
    induction n with
    | zero =>
      intro z h ne
      have : z = x := by omega
      exact False.elim (ne (congrArg f this.symm))
    | succ n ih =>
      intro z h ne
      by_cases e : f (z-1) = f z
      · obtain ⟨t,hx,hz,ht⟩ := ih (z-1) (by omega) (by grind)
        exact ⟨t,hx,by omega,ht⟩
      · exact ⟨z-1,by omega,by omega,by simpa using e⟩
  exact aux (y-x).toNat y (by omega) diff

-- The old indicator equals a on h-i and b on h+1+i for i<n.
-- Reflect at coefficient s. The new jump lies near the reflected gap.
theorem reflectedBoundary (f : Int → Bool) (a b : Bool) (diff : a ≠ b)
    (s h : Int) (n : Nat)
    (few : errors a b (fun i => f (s-h+i)) (fun i => f (s-h-1-i)) n < n) :
    ∃ t : Int, f t ≠ f (t+1) ∧ -(n : Int) < t-(s-h-1) ∧ t-(s-h-1) < n := by
  obtain ⟨i,hi,ne⟩ := oscillation a b diff _ _ n few
  obtain ⟨t,ht,lt,chg⟩ := jump f (s-h-1-i) (s-h+i) (by omega) (Ne.symm ne)
  exact ⟨t,chg,by omega,by omega⟩

variable {E : Type}

-- Exact counts of words of independent constants avoiding all
-- bridges in a family. The forbidden predicate can encode a union.
def allowed (es : List E) (forbid : E → Bool) :=
  es.filter (fun x => !(forbid x))

def good (forbid : E → Bool) (w : List E) := w.all (fun e => !(forbid e))

def tally (es : List E) (f : E → Nat) := (es.map f).sum
def total (es : List E) : Nat → (List E → Nat) → Nat
  | 0, f => f []
  | j+1, f => tally es (fun e => total es j (fun w => f (e::w)))

theorem zero (es : List E) (j : Nat) : total es j (fun _ => 0) = 0 := by
  induction j with
  | zero => rfl
  | succ j ih =>
    simp only [total, ih]
    generalize es = xs
    induction xs <;> simp_all [tally]

theorem avoid (es : List E) (f : E → Bool) (j : Nat) :
    total es j (fun w => if good f w then 1 else 0) =
    (allowed es f).length ^ j := by
  induction j with
  | zero => simp [total,good]
  | succ j ih =>
    rw [total, Nat.pow_succ]
    have step : ∀ e, total es j (fun w => if good f (e::w) then 1 else 0) =
        if f e then 0 else (allowed es f).length ^ j := by
      intro e
      cases h : f e
      · simpa [good,h] using ih
      · simp [good,h,zero]
    simp only [step]
    generalize (allowed es f).length ^ j = z
    clear ih step
    induction es with
    | nil => simp [allowed,tally]
    | cons e es ih =>
      cases h : f e <;> simp [tally,allowed,h,Nat.mul_add] at * <;> omega
end Budget
#print axioms Budget.reflectedBoundary
#print axioms Budget.avoid
