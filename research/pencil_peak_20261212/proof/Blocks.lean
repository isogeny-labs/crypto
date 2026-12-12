import Std
namespace Blocks
variable {State Tape : Type}

-- A block that ends the first stream too early returns none.
def cell [DecidableEq State] (step : State → Tape → Option State)
    (pool : List Tape) (s t : State) (keep : Tape → Bool) :=
  pool.filter fun x => decide (step s x = some t) && keep x

-- Enumerate every tape sequence, rejecting mismatched transitions.
def traces [DecidableEq State] (step : State → Tape → Option State)
    (pool : List Tape) (keep : Tape → Bool) (s : State) :
    List State → List (List Tape)
  | [] => [[]]
  | t :: ts => pool.flatMap fun x =>
      if step s x = some t ∧ keep x = true then
        (traces step pool keep t ts).map (x :: ·)
      else []

-- The fiber is a rectangle, with multiplicities counted.
theorem first [DecidableEq State] (step : State → Tape → Option State)
    (pool : List Tape) (keep : Tape → Bool) (s t : State) (ts : List State) :
    (traces step pool keep s (t::ts)).length =
      (cell step pool s t keep).length * (traces step pool keep t ts).length := by
  rw [traces]
  generalize traces step pool keep t ts = rest
  unfold cell
  induction pool with
  | nil => simp
  | cons x xs ih =>
    by_cases a : step s x = some t <;> cases b : keep x <;>
      simp [a,b,ih,Nat.add_mul,Nat.add_comm]

-- A fixed missed coupon. No assumption that transitions are unbiased.
def sparse [DecidableEq State] (step : State → Tape → Option State)
    (pool : List Tape) (miss : Tape → Bool) (den : Nat)
    (s : State) : List State → Prop
  | [] => True
  | t :: ts =>
      (cell step pool s t (fun _ => true)).length ≤
        den * (cell step pool s t miss).length ∧
      sparse step pool miss den t ts

theorem miss_bound [DecidableEq State] (step : State → Tape → Option State)
    (pool : List Tape) (miss : Tape → Bool) (den : Nat)
    (s : State) (ts : List State) (h : sparse step pool miss den s ts) :
    (traces step pool (fun _ => true) s ts).length ≤
      den ^ ts.length * (traces step pool miss s ts).length := by
  induction ts generalizing s with
  | nil => simp [traces]
  | cons t ts ih =>
    rw [sparse] at h
    rw [first, first step pool miss, List.length_cons, Nat.pow_succ]
    refine Nat.le_trans (Nat.mul_le_mul h.1 (ih t h.2)) ?_
    exact Nat.le_of_eq (by ac_rfl)

def strong [DecidableEq State] (step : State → Tape → Option State)
    (pool : List Tape) (miss : Tape → Bool) (den : Nat)
    (s : State) : List State → Prop
  | [] => False
  | t :: ts =>
      den * (cell step pool s t miss).length <
        (cell step pool s t (fun _ => true)).length ∨
      strong step pool miss den t ts

theorem localize [DecidableEq State] (step : State → Tape → Option State)
    (pool : List Tape) (miss : Tape → Bool) (den : Nat)
    (s : State) (ts : List State)
    (h : den ^ ts.length * (traces step pool miss s ts).length <
      (traces step pool (fun _ => true) s ts).length) :
    strong step pool miss den s ts := by
  apply Classical.byContradiction
  intro hn
  apply Nat.not_le_of_gt h
  apply miss_bound
  clear h
  induction ts generalizing s with
  | nil => simp [sparse]
  | cons t ts ih =>
    rw [sparse]
    rw [strong] at hn
    exact ⟨Nat.le_of_not_gt (fun a => hn (.inl a)), ih t (fun b => hn (.inr b))⟩
end Blocks
#print axioms Blocks.first
#print axioms Blocks.miss_bound
#print axioms Blocks.localize
