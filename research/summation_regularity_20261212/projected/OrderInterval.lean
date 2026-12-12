import ProjectiveCancellation

namespace OrderInterval

abbrev State (m : Nat) := Fin m → Nat
abbrev Chains (m : Nat) (Axis : Type) := Fin m → List Axis
abbrev Move (m : Nat) (Axis : Type) := Fin m × Axis
abbrev Weights (m : Nat) := State m → Fin m → Nat

variable {m : Nat} {Axis : Type}

def start : State m := fun _ => 0
def finish (chains : Chains m Axis) : State m := fun j => (chains j).length
def InRange (chains : Chains m Axis) (s : State m) : Prop :=
  ∀ j, s j ≤ (chains j).length

def advance (s : State m) (j : Fin m) : State m :=
  fun i => if i = j then s i + 1 else s i

def project (j : Fin m) : List (Move m Axis) → List Axis
  | [] => []
  | (i, a) :: rest => if j = i then a :: project j rest else project j rest

/-- Each chain's own projection is precisely its unconsumed suffix. -/
def Interleaving (chains : Chains m Axis) (s : State m) (order : List (Move m Axis)) : Prop :=
  ∀ j, project j order = (chains j).drop (s j)

/-- The edge consumes the next axis of the chosen chain and increments its count only. -/
inductive Path (chains : Chains m Axis) : State m → List (Move m Axis) → Prop
  | done : Path chains (finish chains) []
  | step {s : State m} {j : Fin m} {a : Axis} {tail : List (Move m Axis)} :
      (chains j)[s j]? = some a →
      Path chains (advance s j) tail →
      Path chains s ((j, a) :: tail)

private theorem drop_from_lookup {chain : List Axis} {i : Nat} {a : Axis}
    (look : chain[i]? = some a) : chain.drop i = a :: chain.drop (i + 1) := by
  simpa [look] using (List.drop_eq_getElem?_toList_append (l := chain) (i := i))

/-- An in-range count vector admits exactly the legal interleavings of its suffixes. -/
theorem path_iff_interleaving (chains : Chains m Axis) (s : State m) (order : List (Move m Axis))
    (inRange : ∀ j, s j ≤ (chains j).length) : Path chains s order ↔ Interleaving chains s order := by
  induction order generalizing s with
  | nil =>
    constructor
    · intro walk
      cases walk
      intro j
      simp [project, finish]
    · intro legal
      have final : s = finish chains := by
        funext j
        have dropped := congrArg List.length (legal j)
        simp [project, List.length_drop, finish] at *
        have bound := inRange j
        omega
      rw [final]
      exact .done
  | cons move tail ih =>
    obtain ⟨j, a⟩ := move
    constructor
    · intro walk
      cases walk with
      | step look suffix =>
        have nextRange : ∀ i, advance s j i ≤ (chains i).length := by
          intro i
          by_cases h : i = j
          · subst i
            have valid := List.getElem?_eq_some_iff.mp look
            obtain ⟨h, _⟩ := valid
            simpa [advance] using Nat.succ_le_of_lt h
          · simpa [advance, h] using inRange i
        have suffixLegal := (ih (advance s j) nextRange).mp suffix
        intro i
        by_cases h : i = j
        · subst i
          simpa [project, advance, drop_from_lookup look] using congrArg (List.cons a) (suffixLegal j)
        · simpa [project, advance, h] using suffixLegal i
    · intro legal
      have chosen : a :: project j tail = (chains j).drop (s j) := by simpa [project] using legal j
      have look : (chains j)[s j]? = some a := by
        have head := congrArg (fun xs : List Axis => xs[0]?) chosen
        simpa [List.getElem?_drop] using head.symm
      have nextRange : ∀ i, advance s j i ≤ (chains i).length := by
        intro i
        by_cases h : i = j
        · subst i
          obtain ⟨valid, _⟩ := List.getElem?_eq_some_iff.mp look
          simpa [advance] using Nat.succ_le_of_lt valid
        · simpa [advance, h] using inRange i
      refine .step look ((ih (advance s j) nextRange).mpr ?_)
      intro i
      by_cases h : i = j
      · subst i
        rw [drop_from_lookup look] at chosen
        simpa [advance] using (List.cons.inj chosen).2
      · simpa [advance, project, h] using legal i

theorem legal_paths (chains : Chains m Axis) (order : List (Move m Axis)) :
    Path chains start order ↔ ∀ j, project j order = chains j := by
  simpa [Interleaving, start] using
    path_iff_interleaving chains start order (fun _ => Nat.zero_le _)

/-- In a chain partition, each ordinary axis determines its chain tag. -/
theorem recover_labels {chains : Chains m Axis} (owner : Axis → Fin m)
    (assigned : ∀ j a, a ∈ chains j → owner a = j)
    {s : State m} {order : List (Move m Axis)} (walk : Path chains s order) :
    (order.map Prod.snd).map (fun a => (owner a, a)) = order := by
  induction walk with
  | done => rfl
  | @step s j a tail look _ ih =>
    have identity := assigned j a (List.mem_of_getElem? look)
    simp only [List.map_cons, identity, ih]

theorem path_inRange {chains : Chains m Axis} {s : State m} {order : List (Move m Axis)}
    (walk : Path chains s order) : InRange chains s := by
  induction walk with
  | done => intro j; exact Nat.le_refl _
  | @step s j a tail look suffix ih =>
    intro i
    by_cases h : i = j
    · subst i
      obtain ⟨valid, _⟩ := List.getElem?_eq_some_iff.mp look
      exact Nat.le_of_lt valid
    · simpa [advance, h] using ih i

def cost (weights : Weights m) (s : State m) : List (Move m Axis) → Nat
  | [] => 0
  | (j, _) :: tail => weights s j + cost weights (advance s j) tail

def Bounds (chains : Chains m Axis) (lower actual upper : Weights m) : Prop :=
  ∀ s j, InRange chains s → s j < (chains j).length →
    lower s j ≤ actual s j ∧ actual s j ≤ upper s j

theorem path_bounds {chains : Chains m Axis} {s : State m} {order : List (Move m Axis)}
    (walk : Path chains s order) {lower actual upper : Weights m}
    (bounds : Bounds chains lower actual upper) :
    cost lower s order ≤ cost actual s order ∧ cost actual s order ≤ cost upper s order := by
  induction walk with
  | done => simp [cost]
  | step look suffix ih =>
    obtain ⟨valid, _⟩ := List.getElem?_eq_some_iff.mp look
    have edge := bounds _ _ (path_inRange (.step look suffix)) valid
    exact ⟨Nat.add_le_add edge.1 ih.1, Nat.add_le_add edge.2 ih.2⟩

/-- A lower-bound table can be audited locally, without enumerating legal orders. -/
structure LowerTable (chains : Chains m Axis) (lower : Weights m) (table : State m → Nat) : Prop where
  terminal : table (finish chains) = 0
  step : ∀ s j, InRange chains s → s j < (chains j).length →
    table s ≤ lower s j + table (advance s j)

theorem lower_table_sound {chains : Chains m Axis} {s : State m} {order : List (Move m Axis)}
    (walk : Path chains s order) {lower : Weights m} {table : State m → Nat}
    (cert : LowerTable chains lower table) : table s ≤ cost lower s order := by
  induction walk with
  | done => simp [cost, cert.terminal]
  | step look suffix ih =>
    obtain ⟨valid, _⟩ := List.getElem?_eq_some_iff.mp look
    exact Nat.le_trans (cert.step _ _ (path_inRange (.step look suffix)) valid) (Nat.add_le_add_left ih _)

theorem order_interval {chains : Chains m Axis} {lower actual upper : Weights m}
    {table : State m → Nat} {witness : List (Move m Axis)}
    (bounds : Bounds chains lower actual upper) (cert : LowerTable chains lower table)
    (feasible : Path chains start witness) :
    (∀ order, Path chains start order → table start ≤ cost actual start order) ∧
      cost actual start witness ≤ cost upper start witness :=
  ⟨fun _ walk => Nat.le_trans (lower_table_sound walk cert) (path_bounds walk bounds).1,
    (path_bounds feasible bounds).2⟩

theorem matching_bounds_optimal {chains : Chains m Axis} {lower actual upper : Weights m}
    {table : State m → Nat} {witness : List (Move m Axis)}
    (bounds : Bounds chains lower actual upper) (cert : LowerTable chains lower table)
    (feasible : Path chains start witness) (agrees : table start = cost upper start witness) :
    cost actual start witness = table start ∧
      ∀ order, Path chains start order → cost actual start witness ≤ cost actual start order := by
  obtain ⟨global, attainable⟩ := order_interval bounds cert feasible
  have exactCost := Nat.le_antisymm (agrees ▸ attainable) (global witness feasible)
  exact ⟨exactCost, fun order walk => exactCost ▸ global order walk⟩


/-- A refused bucket keeps [0, children]. An accepted weight contributes to both bounds. -/
def bucketInterval (children : Nat) : Option Nat → Nat × Nat
  | none => (0, children)
  | some exactWeight => (exactWeight, exactWeight)

theorem refused_bucket (children : Nat) : bucketInterval children none = (0, children) := rfl

theorem bucket_interval_sound (children actual : Nat) (possible : actual ≤ children)
    (result : Option Nat) (certified : ∀ w, result = some w → w = actual) :
    (bucketInterval children result).1 ≤ actual ∧ actual ≤ (bucketInterval children result).2 := by
  cases result with
  | none => exact ⟨Nat.zero_le _, possible⟩
  | some w => simp [bucketInterval, certified w rfl]

theorem add_bucket_bounds (otherLow otherExact otherHigh : Nat)
    (low : otherLow ≤ otherExact) (high : otherExact ≤ otherHigh)
    (children actual : Nat) (possible : actual ≤ children)
    (result : Option Nat) (certified : ∀ w, result = some w → w = actual) :
    otherLow + (bucketInterval children result).1 ≤ otherExact + actual ∧
      otherExact + actual ≤ otherHigh + (bucketInterval children result).2 := by
  obtain ⟨lo, hi⟩ := bucket_interval_sound children actual possible result certified
  exact ⟨Nat.add_le_add low lo, Nat.add_le_add high hi⟩

open CanonicalHistogram (Bins expand)
open ProjectiveBatch (Row)
open ProjectiveCancellation (DotArithmetic cancels sparseScan total pairs)

theorem accepted_projective_bucket {F : Type} [DecidableEq F] (A : DotArithmetic F)
    (scales one : Row F) (state : Nat → Row F) (k n width : Nat) (left right : Bins (Row F))
    (rawLeft : List (Row F)) (bound : Nat) (positive : 0 < bound) (select : List (Row F) → Bool)
    (leftKeys : (expand left).Perm (ProjectiveBatch.normalizeBounded A bound positive select rawLeft))
    (rightKeys : (expand right).Perm (expand (CanonicalHistogram.weighted
      (ProjectiveBatch.scalar A one) (ProjectiveCancellation.keyProduct A)
      (fun r => ProjectiveBatch.scalar A (state r)) k n)))
    (children : Nat) (guard : children = total left * total right) :
    let accepted := children - sparseScan (List.replicate width A.zero) (cancels A scales) left right
    let exactWeight := ((pairs rawLeft ((CanonicalHistogram.visits k n).map
      (fun v => CanonicalHistogram.value one (ProjectiveBatch.product A) state v.2))).filter
        (fun p => !cancels A scales p.1 p.2)).length
    bucketInterval children (some accepted) = (exactWeight, exactWeight) := by
  have exactWeight := ProjectiveCancellation.canonical_edge_support A scales one state k n width
    left right rawLeft bound positive select leftKeys rightKeys children guard
  simp [bucketInterval, exactWeight]

/-- Enumerate the rectangular state graph using its actual chain lengths. -/
def states : (count : Nat) → State count → List (State count)
  | 0, _ => [fun i => Fin.elim0 i]
  | count + 1, bounds => (List.range (bounds 0 + 1)).flatMap fun head =>
      (states count (fun i => bounds i.succ)).map fun tail => Fin.cases head tail

theorem states_complete (count : Nat) (bounds s : State count)
    (bounded : ∀ j, s j ≤ bounds j) : s ∈ states count bounds := by
  induction count with
  | zero =>
    have eq : (fun i : Fin 0 => Fin.elim0 i : State 0) = s := by
      funext i
      exact Fin.elim0 i
    simp [states, eq]
  | succ count ih =>
    rw [states, List.mem_flatMap]
    refine ⟨s 0, List.mem_range.mpr (Nat.lt_succ_of_le (bounded 0)), List.mem_map.mpr ?_⟩
    refine ⟨fun i => s i.succ, ih _ _ (fun i => bounded i.succ), ?_⟩
    funext i
    exact Fin.cases rfl (fun _ => rfl) i

theorem mem_finRange (j : Fin m) : j ∈ List.finRange m := by
  have inside : j.val < (List.finRange m).length := by simp
  simpa using (List.getElem_mem (l := List.finRange m) (n := j.val) inside)

def auditEdges (chains : Chains m Axis) (check : State m → Fin m → Bool) : Bool :=
  (states m (finish chains)).all fun s =>
    (List.finRange m).all fun j => if s j < (chains j).length then check s j else true

theorem audit_edges_sound (chains : Chains m Axis) (check : State m → Fin m → Bool)
    (audit : auditEdges chains check = true) :
    ∀ s j, InRange chains s → s j < (chains j).length → check s j = true := by
  intro s j range valid
  have inBox := states_complete m (finish chains) s range
  have checked := List.all_eq_true.mp audit s inBox
  have edge := List.all_eq_true.mp checked j (mem_finRange j)
  simpa [valid] using edge

theorem checked_lower_table (chains : Chains m Axis) (lower : Weights m)
    (table : State m → Nat) (terminal : table (finish chains) = 0)
    (audit : auditEdges chains (fun s j => decide
      (table s ≤ lower s j + table (advance s j))) = true) :
    LowerTable chains lower table :=
  ⟨terminal, fun s j range valid => of_decide_eq_true
    (audit_edges_sound chains _ audit s j range valid)⟩

theorem checked_edge_bounds (chains : Chains m Axis) (lower actual upper : Weights m)
    (audit : auditEdges chains (fun s j => decide (lower s j ≤ actual s j ∧ actual s j ≤ upper s j))
      = true) : Bounds chains lower actual upper :=
  fun s j range valid => of_decide_eq_true (audit_edges_sound chains _ audit s j range valid)

namespace SmallFixture

private def chains : Chains 2 Nat := fun j => if j = 0 then [0, 1] else [2]
private def a : Move 2 Nat := (0, 0)
private def b : Move 2 Nat := (0, 1)
private def c : Move 2 Nat := (1, 2)
private def winner : List (Move 2 Nat) := [a, c, b]

/-- The three marked edges are accepted. All other legal edges retain a strict interval. -/
private def weights (s : State 2) (j : Fin 2) : Nat × Nat × Nat :=
  match s 0, s 1, j.val with
  | 0, 0, 0 => (2, 2, 2)
  | 1, 0, 1 => (1, 1, 1)
  | 1, 1, 0 => (2, 2, 2)
  | 0, 0, 1 => (8, 10, 15)
  | 1, 0, 0 => (7, 8, 12)
  | 2, 0, 1 => (1, 2, 4)
  | 0, 1, 0 => (1, 2, 5)
  | _, _, _ => (0, 0, 0)

private def lower : Weights 2 := fun s j => (weights s j).1
private def actual : Weights 2 := fun s j => (weights s j).2.1
private def upper : Weights 2 := fun s j => (weights s j).2.2

private def table (s : State 2) : Nat :=
  match s 0, s 1 with
  | 0, 0 => 5
  | 0, 1 => 3
  | 1, 0 => 3
  | 1, 1 => 2
  | 2, 0 => 1
  | _, _ => 0

private def candidates : List (List (Move 2 Nat)) :=
  let moves := [a, b, c]
  moves.flatMap fun i => moves.flatMap fun j => moves.map fun k => [i, j, k]

private def legal := candidates.filter fun order => project 0 order == [0, 1] && project 1 order == [2]

#guard legal == [[a, b, c], winner, [c, a, b]]
#guard legal.map (cost lower start) == [10, 5, 11]
#guard legal.map (cost actual start) == [12, 5, 14]
#guard legal.map (cost upper start) == [18, 5, 22]

theorem optimum : cost actual start winner = 5 ∧
    ∀ order, Path chains start order → cost actual start winner ≤ cost actual start order := by
  have bounds := checked_edge_bounds chains lower actual upper (by decide)
  have cert := checked_lower_table chains lower table (by decide) (by decide)
  have legalWinner := (legal_paths chains winner).mpr (by decide)
  exact matching_bounds_optimal bounds cert legalWinner (by decide)

end SmallFixture

namespace WideFixture

-- The three ordinary axes in rank-five-multipoint belong to one certified chain.
private def chains : Chains 1 Nat := fun _ => [0, 1, 2]
private def witness : List (Move 1 Nat) := [(0, 0), (0, 1), (0, 2)]

-- Direct replay, and the control with evaluation normalization alone at cap 110,000.
private def actual : Weights 1 := fun s _ => [3984, 9516, 4368][s 0]?.getD 0
private def refusedLower : Weights 1 := fun s _ => [3984, 9516, 4017][s 0]?.getD 0
private def refusedTable (s : State 1) : Nat := [17517, 13533, 4017, 0][s 0]?.getD 0
private def acceptedTable (s : State 1) : Nat := [17868, 13884, 4368, 0][s 0]?.getD 0

theorem capped_interval :
    (∀ order, Path chains start order → 17517 ≤ cost actual start order) ∧
      cost actual start witness ≤ 17868 := by
  have bounds := checked_edge_bounds chains refusedLower actual actual (by decide)
  have cert := checked_lower_table chains refusedLower refusedTable (by decide) (by decide)
  exact order_interval bounds cert ((legal_paths chains witness).mpr (by decide))

theorem capped_optimum : cost actual start witness = 17868 ∧
    ∀ order, Path chains start order → cost actual start witness ≤ cost actual start order := by
  have bounds := checked_edge_bounds chains actual actual actual (by decide)
  have cert := checked_lower_table chains actual acceptedTable (by decide) (by decide)
  exact matching_bounds_optimal bounds cert ((legal_paths chains witness).mpr (by decide)) (by decide)

end WideFixture

#print axioms legal_paths
#print axioms recover_labels
#print axioms path_bounds
#print axioms lower_table_sound
#print axioms order_interval
#print axioms matching_bounds_optimal
#print axioms accepted_projective_bucket
#print axioms audit_edges_sound
#print axioms SmallFixture.optimum
#print axioms WideFixture.capped_interval
#print axioms WideFixture.capped_optimum

end OrderInterval
