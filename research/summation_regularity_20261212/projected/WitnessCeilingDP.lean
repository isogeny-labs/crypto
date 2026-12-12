import OrderInterval

namespace WitnessCeilingDP

open OrderInterval

variable {m : Nat} {Axis : Type}

structure Cell (m : Nat) (Axis : Type) where
  ceiling : Nat
  order : List (Move m Axis)

private def terminal : Cell m Axis := ⟨0, []⟩

private abbrev Table (m : Nat) (Axis : Type) := Std.HashMap (List Nat) (Cell m Axis)

private def lookup (table : Table m Axis) (s : State m) : Option (Cell m Axis) :=
  table[List.ofFn s]?

private def rank (s : State m) : Nat := (List.ofFn s).sum

private theorem rank_advance (s : State m) (j : Fin m) :
    rank (advance s j) = rank s + 1 := by
  induction m with
  | zero => exact Fin.elim0 j
  | succ n ih =>
    let tail (i : Fin n) := s i.succ
    cases j using Fin.cases with
    | zero =>
      have unchanged : (fun i : Fin n => advance s 0 i.succ) = tail := by
        funext i
        simp [advance, tail, Fin.succ_ne_zero]
      simp only [rank, List.ofFn_succ, List.sum_cons, unchanged]
      change s 0 + 1 + rank tail = s 0 + rank tail + 1
      omega
    | succ j =>
      have next : (fun i : Fin n => advance s j.succ i.succ) = advance tail j := by
        funext i
        simp [advance, tail]
      have head : advance s j.succ 0 = s 0 := by simp [advance, Ne.symm (Fin.succ_ne_zero j)]
      simp only [rank, List.ofFn_succ, List.sum_cons, next, head]
      change s 0 + rank (advance tail j) = s 0 + rank tail + 1
      rw [ih tail j, Nat.add_assoc]

private theorem key_injective (a b : State m) (same : List.ofFn a = List.ofFn b) : a = b := by
  funext j
  have atIndex := congrArg (fun xs : List Nat => xs[j.val]?) same
  simpa [List.getElem?_ofFn, j.isLt] using atIndex

private theorem advance_inRange (chains : Chains m Axis) (s : State m) (j : Fin m)
    (inside : InRange chains s) (edge : s j < (chains j).length) :
    InRange chains (advance s j) := by
  intro i
  by_cases same : i = j
  · subst i
    simpa [advance] using Nat.succ_le_of_lt edge
  · simpa [advance, same] using inside i

/-- A cell uses a linked suffix from its successor. It need only add the first move. -/
private def extend (weight : Nat) (move : Move m Axis) (suffix : Cell m Axis) : Cell m Axis :=
  ⟨weight + suffix.ceiling, move :: suffix.order⟩

private def candidate (chains : Chains m Axis) (weights : Fin m → Nat) (s : State m)
    (table : Table m Axis) (j : Fin m) : Option (Cell m Axis) := do
  let axis ← (chains j)[s j]?
  let suffix ← lookup table (advance s j)
  return extend (weights j) (j, axis) suffix

private def candidates (chains : Chains m Axis) (weights : Fin m → Nat) (s : State m)
    (table : Table m Axis) : List (Cell m Axis) :=
  (List.finRange m).filterMap (candidate chains weights s table)

private def minimum : List (Cell m Axis) → Option (Cell m Axis)
  | [] => none
  | first :: rest =>
    match minimum rest with
    | none => some first
    | some best => some (if first.ceiling ≤ best.ceiling then first else best)

private theorem minimum_none (choices : List (Cell m Axis)) (empty : minimum choices = none) :
    choices = [] := by
  cases choices with
  | nil => rfl
  | cons head rest =>
    cases same : minimum rest <;> simp [minimum, same] at empty

private theorem minimum_some (choices : List (Cell m Axis)) (best : Cell m Axis)
    (chosen : minimum choices = some best) :
    best ∈ choices ∧ ∀ alternative ∈ choices, best.ceiling ≤ alternative.ceiling := by
  induction choices generalizing best with
  | nil => simp [minimum] at chosen
  | cons first rest ih =>
    cases tail : minimum rest with
    | none =>
      have empty := minimum_none rest tail
      subst rest
      simp [minimum] at chosen
      subst best
      simp
    | some suffix =>
      have ⟨member, suffixBest⟩ := ih suffix tail
      by_cases wins : first.ceiling ≤ suffix.ceiling
      · simp [minimum, tail, wins] at chosen
        subst best
        refine ⟨by simp, ?_⟩
        intro alternative mem
        rcases List.mem_cons.mp mem with rfl | inRest
        · exact Nat.le_refl _
        · exact Nat.le_trans wins (suffixBest _ inRest)
      · simp [minimum, tail, wins] at chosen
        subst best
        refine ⟨List.mem_cons_of_mem _ member, ?_⟩
        intro alternative mem
        rcases List.mem_cons.mp mem with rfl | inRest
        · exact Nat.le_of_lt (Nat.lt_of_not_ge wins)
        · exact suffixBest _ inRest

def Optimal (chains : Chains m Axis) (weights : Weights m) (s : State m) (cell : Cell m Axis) : Prop :=
  Path chains s cell.order ∧ cost weights s cell.order = cell.ceiling ∧
    ∀ alternative, Path chains s alternative → cell.ceiling ≤ cost weights s alternative

private def ready (chains : Chains m Axis) (weights : Weights m) (table : Table m Axis)
    (pending : List (State m)) : Prop :=
  ∀ s, InRange chains s → s ∉ pending →
    ∃ cell, lookup table s = some cell ∧ Optimal chains weights s cell

private theorem bestCell_valid (chains : Chains m Axis) (weights : Weights m) (table : Table m Axis)
    (s : State m) (inside : InRange chains s)
    (suffixes : ∀ j, s j < (chains j).length →
      ∃ cell, lookup table (advance s j) = some cell ∧ Optimal chains weights (advance s j) cell) :
    Optimal chains weights s ((minimum (candidates chains (weights s) s table)).getD terminal) := by
  let choices := candidates chains (weights s) s table
  have available (j : Fin m) (a : Axis) (legal : (chains j)[s j]? = some a) :
      ∃ cell, Optimal chains weights (advance s j) cell ∧ extend (weights s j) (j, a) cell ∈ choices := by
    obtain ⟨cell, stored, optimal⟩ := suffixes j (List.getElem?_eq_some_iff.mp legal).choose
    exact ⟨cell, optimal, List.mem_filterMap.mpr ⟨j, mem_finRange j,
      by simp [candidate, legal, stored]⟩⟩
  cases selected : minimum choices with
  | none =>
    have noOptions := minimum_none choices selected
    have last : s = finish chains := by
      funext j
      apply Nat.le_antisymm (inside j)
      apply Nat.le_of_not_gt
      intro strictly
      obtain ⟨cell, _, found⟩ := available j (chains j)[s j]
        (List.getElem?_eq_getElem strictly)
      simp [noOptions] at found
    have valid : Optimal chains weights s terminal :=
      ⟨last ▸ Path.done, rfl, fun _ _ => Nat.zero_le _⟩
    simpa [choices, selected] using valid
  | some best =>
    obtain ⟨inList, cheapest⟩ := minimum_some choices best selected
    obtain ⟨j, _, found⟩ := List.mem_filterMap.mp inList
    have represented : ∃ a cell, (chains j)[s j]? = some a ∧
        lookup table (advance s j) = some cell ∧ best = extend (weights s j) (j, a) cell := by
      cases axis : (chains j)[s j]? with
      | none => simp [candidate, axis] at found
      | some a =>
        cases next : lookup table (advance s j) with
        | none => simp [candidate, axis, next] at found
        | some cell => exact ⟨a, cell, rfl, rfl, by simpa [candidate, axis, next] using found.symm⟩
    obtain ⟨a, cell, legal, stored, rfl⟩ := represented
    obtain ⟨other, same, optimalTail⟩ := suffixes j (List.getElem?_eq_some_iff.mp legal).choose
    have equal : other = cell := Option.some.inj (same.symm.trans stored)
    subst other
    have valid : Optimal chains weights s (extend (weights s j) (j, a) cell) := by
      refine ⟨.step legal optimalTail.1, by simp [extend, cost, optimalTail.2.1], ?_⟩
      intro alternative path
      cases path with
      | done =>
        have impossible := (List.getElem?_eq_some_iff.mp legal).choose
        simp [finish] at impossible
      | @step _ k b tail next suffix =>
        obtain ⟨nextCell, nextOptimal, present⟩ := available k b next
        exact Nat.le_trans (cheapest _ present)
          (Nat.add_le_add_left (nextOptimal.2.2 tail suffix) (weights s k))
    simpa [choices, selected] using valid

private def fill (chains : Chains m Axis) (weights : Weights m) :
    List (State m) → Table m Axis → Table m Axis
  | [], table => table
  | s :: pending, table =>
    let cell := (minimum (candidates chains (weights s) s table)).getD terminal
    fill chains weights pending (table.insert (List.ofFn s) cell)

private theorem fill_ready (chains : Chains m Axis) (weights : Weights m)
    (pending : List (State m)) (table : Table m Axis)
    (ordered : pending.Pairwise (fun s t => rank t ≤ rank s))
    (valid : ready chains weights table pending) :
    ready chains weights (fill chains weights pending table) [] := by
  induction pending generalizing table with
  | nil => exact valid
  | cons s rest ih =>
    obtain ⟨behind, tailOrdered⟩ := List.pairwise_cons.mp ordered
    apply ih _ tailOrdered
    intro t inside future
    let cell := (minimum (candidates chains (weights s) s table)).getD terminal
    by_cases equal : t = s
    · subst t
      refine ⟨cell, by simp [lookup, cell], bestCell_valid chains weights table s inside ?_⟩
      intro j legal
      apply valid _ (advance_inRange chains s j inside legal)
      intro member
      rcases List.mem_cons.mp member with same | later
      · have increased := rank_advance s j
        rw [same] at increased
        omega
      · have increased := rank_advance s j
        have bounded := behind _ later
        omega
    · obtain ⟨other, stored, optimal⟩ := valid t inside (by simp [equal, future])
      have different : List.ofFn s ≠ List.ofFn t := fun eq => equal (key_injective _ _ eq.symm)
      exact ⟨other, by simpa [lookup, Std.HashMap.getElem?_insert, different] using stored, optimal⟩

private def orderedStates (chains : Chains m Axis) : List (State m) :=
  (states m (finish chains)).mergeSort (fun s t => rank t ≤ rank s)

private theorem decreasing (chains : Chains m Axis) :
    (orderedStates chains).Pairwise (fun s t => rank t ≤ rank s) := by
  unfold orderedStates
  exact (List.sorted_mergeSort
    (fun _ _ _ ab bc => by simp_all; omega)
    (fun a b => by simp; omega) _).imp (fun h => of_decide_eq_true h)

/-- Fill the count-state table once and return a lookup for all suffixes. -/
def solveAt (chains : Chains m Axis) (weights : Weights m) : State m → Cell m Axis :=
  let table := fill chains weights (orderedStates chains) {}
  fun s => (lookup table s).getD terminal

def solve (chains : Chains m Axis) (weights : Weights m) : Cell m Axis :=
  solveAt chains weights start

theorem solveAt_optimal (chains : Chains m Axis) (weights : Weights m)
    (s : State m) (inside : InRange chains s) :
    Optimal chains weights s (solveAt chains weights s) := by
  have initial : ready chains weights {} (orderedStates chains) := by
    intro t inBox absent
    exact (absent (List.mem_mergeSort.mpr (states_complete _ _ t inBox))).elim
  obtain ⟨cell, found, optimal⟩ := fill_ready chains weights _ _ (decreasing chains) initial
    s inside (by simp)
  simpa [solveAt, found] using optimal

theorem solve_optimal (chains : Chains m Axis) (weights : Weights m) :
    Optimal chains weights start (solve chains weights) :=
  solveAt_optimal chains weights start (fun _ => Nat.zero_le _)

theorem solveAt_lowerTable (chains : Chains m Axis) (weights : Weights m) :
    LowerTable chains weights (fun s => (solveAt chains weights s).ceiling) := by
  constructor
  · have opt := solveAt_optimal chains weights (finish chains) (fun _ => Nat.le_refl _)
    exact Nat.eq_zero_of_le_zero (opt.2.2 [] Path.done)
  · intro s j inside legal
    have here := solveAt_optimal chains weights s inside
    have next := solveAt_optimal chains weights (advance s j)
      (advance_inRange chains s j inside legal)
    have path := Path.step (j := j) (List.getElem?_eq_getElem legal) next.1
    simpa only [cost, next.2.1] using here.2.2 _ path

#print axioms solve_optimal

end WitnessCeilingDP
