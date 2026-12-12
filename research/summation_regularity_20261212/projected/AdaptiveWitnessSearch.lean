import WitnessCeilingDP
import AggregateWitness

namespace AdaptiveWitnessSearch

open OrderInterval
open DirectOrderReplay (Work)

abbrev Step (m : Nat) := State m × Fin m
abbrev EdgeBounds (m : Nat) := State m → Fin m → Nat × Nat
abbrev Memo := Std.HashMap AggregateWitness.Key Nat

variable {m : Nat} {Axis : Type}

def edgeKey (edge : Step m) : AggregateWitness.Key :=
  (List.ofFn edge.1, edge.2.val)

def pathSteps (s : State m) : List (Move m Axis) → List (Step m)
  | [] => []
  | (j, _) :: rest => (s, j) :: pathSteps (advance s j) rest

theorem pathSteps_legal (chains : Chains m Axis) (s : State m) (moves : List (Move m Axis))
    (walk : Path chains s moves) (edge : Step m) (present : edge ∈ pathSteps s moves) :
    InRange chains edge.1 ∧ edge.1 edge.2 < (chains edge.2).length := by
  induction walk with
  | done => simp [pathSteps] at present
  | @step source chain axis rest lookup suffix ih =>
    rcases List.mem_cons.mp present with rfl | later
    · exact ⟨path_inRange (.step lookup suffix), (List.getElem?_eq_some_iff.mp lookup).choose⟩
    · exact ih later

def legalEdges (chains : Chains m Axis) : List (Step m) :=
  (states m (finish chains)).flatMap fun s =>
    ((List.finRange m).filter fun j => s j < (chains j).length).map fun j => (s, j)

private theorem legalEdges_contains (chains : Chains m Axis) (edge : Step m)
    (inside : InRange chains edge.1) (valid : edge.1 edge.2 < (chains edge.2).length) :
    edge ∈ legalEdges chains := by
  exact List.mem_flatMap.mpr ⟨edge.1, states_complete _ _ edge.1 inside,
    List.mem_map.mpr ⟨edge.2, List.mem_filter.mpr ⟨mem_finRange _, decide_eq_true valid⟩, rfl⟩⟩

private theorem stateKey_inj (a b : State m) (same : List.ofFn a = List.ofFn b) : a = b := by
  funext j
  have atIndex := congrArg (fun xs : List Nat => xs[j.val]?) same
  simpa [List.getElem?_ofFn, j.isLt] using atIndex

private theorem edgeKey_inj (a b : Step m) (same : edgeKey a = edgeKey b) : a = b := by
  have statesEq : a.1 = b.1 := stateKey_inj _ _ (congrArg Prod.fst same)
  have chainEq : a.2 = b.2 := Fin.ext (congrArg Prod.snd same)
  exact Prod.ext statesEq chainEq

private abbrev BoundRows := Std.HashMap (List Nat) (Array (Nat × Nat))

private def fillBounds (base : EdgeBounds m) (statesToFill : List (State m)) (rows : BoundRows) : BoundRows :=
  statesToFill.foldl (fun table s => table.insert (List.ofFn s) (Array.ofFn (base s))) rows

/-- Project the initial bounds once per state and share them across both solves and every replay step. -/
private def tabulateBounds (chains : Chains m Axis) (base : EdgeBounds m) : EdgeBounds m :=
  let rows := fillBounds base (states m (finish chains)) {}
  fun s =>
    match rows[List.ofFn s]? with
    | none => base s
    | some values => fun j => values[j.val]?.getD (0, 0)

private theorem fillBounds_sound (base : EdgeBounds m) (statesToFill : List (State m)) (rows : BoundRows)
    (known : ∀ s values, rows[List.ofFn s]? = some values → values = Array.ofFn (base s)) :
    ∀ s values, (fillBounds base statesToFill rows)[List.ofFn s]? = some values →
      values = Array.ofFn (base s) := by
  induction statesToFill generalizing rows with
  | nil => exact known
  | cons s rest ih =>
    apply ih
    intro t values found
    by_cases same : List.ofFn s = List.ofFn t
    · have eq := stateKey_inj s t same
      subst t
      simpa using found.symm
    · exact known t values (by simpa [Std.HashMap.getElem?_insert, same] using found)

private theorem tabulateBounds_eq (chains : Chains m Axis) (base : EdgeBounds m) :
    tabulateBounds chains base = base := by
  funext s j
  let rows := fillBounds base (states m (finish chains)) {}
  have sound := fillBounds_sound base (states m (finish chains)) {} (by intro _ _ missing; simp at missing)
  change (match rows[List.ofFn s]? with
    | none => base s | some values => fun j => values[j.val]?.getD (0, 0)) j = base s j
  cases found : rows[List.ofFn s]? with
  | none => rfl
  | some values => simp [sound s values found, Array.getElem?_ofFn, j.isLt]

/-- Exact observations override the original interval at the observed edge. -/
def withMemo (base : EdgeBounds m) (memo : Memo) : EdgeBounds m := fun s =>
  let original := base s
  let counts := List.ofFn s
  fun j =>
    match memo[(counts, j.val)]? with
    | some weight => (weight, weight)
    | none => original j

private def lowerWeights (bounds : EdgeBounds m) : Weights m := fun s =>
  let row := bounds s
  fun j => (row j).1

private def upperWeights (bounds : EdgeBounds m) : Weights m := fun s =>
  let row := bounds s
  fun j => (row j).2

def uncertainty (bounds : EdgeBounds m) (e : Step m) : Nat :=
  let interval := bounds e.1 e.2
  interval.2 - interval.1

private def widest (bounds : EdgeBounds m) : List (Step m) → Option (Step m)
  | [] => none
  | edge :: rest =>
    let best := widest bounds rest
    if uncertainty bounds edge = 0 then best
    else
      match best with
      | none => some edge
      | some next => some (if uncertainty bounds next ≤ uncertainty bounds edge then edge else next)

private theorem widest_spec (bounds : EdgeBounds m) (edges : List (Step m)) :
    match widest bounds edges with
    | none => ∀ e ∈ edges, uncertainty bounds e = 0
    | some e => e ∈ edges ∧ 0 < uncertainty bounds e ∧
        ∀ other ∈ edges, uncertainty bounds other ≤ uncertainty bounds e := by
  induction edges with
  | nil => simp [widest]
  | cons head rest ih =>
    cases tail : widest bounds rest with
    | none =>
      simp only [tail] at ih
      by_cases zero : uncertainty bounds head = 0
      · simp only [widest, tail, zero, ↓reduceIte]
        intro e mem
        rcases List.mem_cons.mp mem with rfl | later
        · exact zero
        · exact ih _ later
      · simp only [widest, tail, zero, ↓reduceIte]
        refine ⟨by simp, by omega, ?_⟩
        intro e mem
        rcases List.mem_cons.mp mem with rfl | later
        · exact Nat.le_refl _
        · rw [ih _ later]
          exact Nat.zero_le _
    | some best =>
      simp only [tail] at ih
      obtain ⟨present, positive, greatest⟩ := ih
      by_cases zero : uncertainty bounds head = 0
      · simp only [widest, tail, zero, ↓reduceIte]
        refine ⟨List.mem_cons_of_mem _ present, positive, ?_⟩
        intro e mem
        rcases List.mem_cons.mp mem with rfl | later
        · omega
        · exact greatest _ later
      · by_cases larger : uncertainty bounds best ≤ uncertainty bounds head
        · simp only [widest, tail, zero, larger, ↓reduceIte]
          refine ⟨by simp, by omega, ?_⟩
          intro e mem
          rcases List.mem_cons.mp mem with rfl | later
          · exact Nat.le_refl _
          · exact Nat.le_trans (greatest _ later) larger
        · simp only [widest, tail, zero, larger, ↓reduceIte]
          refine ⟨List.mem_cons_of_mem _ present, positive, ?_⟩
          intro e mem
          rcases List.mem_cons.mp mem with rfl | later
          · omega
          · exact greatest _ later

def unresolved (chains : Chains m Axis) (bounds : EdgeBounds m) : Nat :=
  ((legalEdges chains).filter fun e => 0 < uncertainty bounds e).length

theorem unresolved_le_edges (chains : Chains m Axis) (bounds : EdgeBounds m) :
    unresolved chains bounds ≤ (legalEdges chains).length :=
  List.length_filter_le _ _

private theorem withMemo_at (base : EdgeBounds m) (memo : Memo) (e : Step m) :
    withMemo base memo e.1 e.2 =
      match memo[edgeKey e]? with
      | some weight => (weight, weight)
      | none => base e.1 e.2 := rfl

private theorem memo_eq (base : EdgeBounds m) (memo : Memo) (e : Step m) (weight : Nat)
    (stored : memo[edgeKey e]? = some weight) :
    withMemo base memo e.1 e.2 = (weight, weight) := by
  rw [withMemo_at, stored]

private theorem withMemo_insert_eq (base : EdgeBounds m) (memo : Memo)
    (selected other : Step m) (weight : Nat) :
    withMemo base (memo.insert (edgeKey selected) weight) other.1 other.2 =
      if edgeKey selected = edgeKey other then (weight, weight) else withMemo base memo other.1 other.2 := by
  by_cases same : edgeKey selected = edgeKey other
  · rw [if_pos same]
    apply memo_eq
    simp [same]
  · simp only [withMemo_at, Std.HashMap.getElem?_insert, beq_iff_eq, same, ↓reduceIte]

private theorem insertion_decreases (chains : Chains m Axis) (base : EdgeBounds m) (memo : Memo)
    (selected : Step m) (present : selected ∈ legalEdges chains)
    (openEdge : 0 < uncertainty (withMemo base memo) selected) (weight : Nat) :
    unresolved chains (withMemo base (memo.insert (edgeKey selected) weight)) <
      unresolved chains (withMemo base memo) := by
  let before := (legalEdges chains).filter fun e => 0 < uncertainty (withMemo base memo) e
  have filtered : (legalEdges chains).filter
      (fun e => 0 < uncertainty (withMemo base (memo.insert (edgeKey selected) weight)) e) =
      before.filter (fun e => edgeKey selected != edgeKey e) := by
    rw [List.filter_filter]
    apply List.filter_congr
    intro e _
    by_cases same : edgeKey selected = edgeKey e
    · simp [uncertainty, withMemo_insert_eq, same]
    · simp [uncertainty, withMemo_insert_eq, same, beq_eq_false_iff_ne]
  rw [unresolved, filtered]
  apply List.length_filter_lt_length_iff_exists.mpr
  exact ⟨selected, List.mem_filter.mpr ⟨present, decide_eq_true openEdge⟩, by simp⟩

private def MemoSound (actual : Weights m) (memo : Memo) : Prop :=
  ∀ (e : Step m) weight, memo[edgeKey e]? = some weight → weight = actual e.1 e.2

private theorem insert_sound (actual : Weights m) (memo : Memo) (sound : MemoSound actual memo)
    (edge : Step m) : MemoSound actual (memo.insert (edgeKey edge) (actual edge.1 edge.2)) := by
  intro other weight found
  by_cases same : edgeKey edge = edgeKey other
  · have eq := edgeKey_inj edge other same
    subst other
    simpa using found.symm
  · exact sound other weight (by simpa [Std.HashMap.getElem?_insert, same] using found)

private theorem memo_bounds (chains : Chains m Axis) (actual : Weights m)
    (base : EdgeBounds m) (memo : Memo) (sound : MemoSound actual memo)
    (valid : Bounds chains (lowerWeights base) actual (upperWeights base)) :
    Bounds chains (lowerWeights (withMemo base memo)) actual (upperWeights (withMemo base memo)) := by
  intro s j inside legal
  change (withMemo base memo s j).1 ≤ actual s j ∧ actual s j ≤ (withMemo base memo s j).2
  cases known : memo[edgeKey (s, j)]? with
  | none =>
    rw [withMemo_at base memo (s, j), known]
    exact valid s j inside legal
  | some weight =>
    have exactValue := sound (s, j) weight known
    rw [memo_eq base memo (s, j) weight known, exactValue]
    exact ⟨Nat.le_refl _, Nat.le_refl _⟩

private theorem cost_eq_of_exact_path (bounds : EdgeBounds m) (actual : Weights m)
    (chains : Chains m Axis) (valid : Bounds chains (lowerWeights bounds) actual (upperWeights bounds))
    (s : State m) (moves : List (Move m Axis)) (walk : Path chains s moves)
    (exactEdges : ∀ e ∈ pathSteps s moves, uncertainty bounds e = 0) :
    cost (lowerWeights bounds) s moves = cost (upperWeights bounds) s moves := by
  induction walk with
  | done => rfl
  | @step source j axis rest lookup suffix ih =>
    have width := exactEdges (source, j) (by simp [pathSteps])
    have edge := valid source j (path_inRange (.step lookup suffix)) (List.getElem?_eq_some_iff.mp lookup).choose
    have same : lowerWeights bounds source j = upperWeights bounds source j := by
      simp only [lowerWeights, upperWeights, uncertainty] at edge width ⊢
      omega
    simp only [cost, same, ih (fun e member => exactEdges e (by simp [pathSteps, member]))]

structure Answer (m : Nat) (Axis : Type) where
  lower : Nat
  upper : Nat
  witness : List (Move m Axis)
  refinements : Array AggregateWitness.Measurement
  work : Work
  finalMemo : Memo

private structure Snapshot (m : Nat) (Axis : Type) where
  optimistic : WitnessCeilingDP.Cell m Axis
  pessimistic : WitnessCeilingDP.Cell m Axis

private def snapshot (chains : Chains m Axis) (bounds : EdgeBounds m) : Snapshot m Axis :=
  ⟨WitnessCeilingDP.solve chains (lowerWeights bounds), WitnessCeilingDP.solve chains (upperWeights bounds)⟩

private def Snapshot.report (step : Snapshot m Axis) (memo : Memo) (refinements : Array AggregateWitness.Measurement)
    (work : Work) : Answer m Axis :=
  ⟨step.optimistic.ceiling, step.pessimistic.ceiling, step.pessimistic.order, refinements, work, memo⟩

def Sound (chains : Chains m Axis) (actual : Weights m) (answer : Answer m Axis) : Prop :=
  (∀ order, Path chains start order → answer.lower ≤ cost actual start order) ∧
    Path chains start answer.witness ∧ cost actual start answer.witness ≤ answer.upper

private theorem snapshot_sound (chains : Chains m Axis) (actual : Weights m) (bounds : EdgeBounds m)
    (valid : Bounds chains (lowerWeights bounds) actual (upperWeights bounds))
    (memo : Memo) (refinements : Array AggregateWitness.Measurement) (work : Work) :
    Sound chains actual ((snapshot chains bounds).report memo refinements work) := by
  have lo := WitnessCeilingDP.solve_optimal chains (lowerWeights bounds)
  have hi := WitnessCeilingDP.solve_optimal chains (upperWeights bounds)
  refine ⟨fun order legal => Nat.le_trans (lo.2.2 order legal) (path_bounds legal valid).1, hi.1, ?_⟩
  change cost actual start (WitnessCeilingDP.solve chains (upperWeights bounds)).order ≤
    (WitnessCeilingDP.solve chains (upperWeights bounds)).ceiling
  rw [← hi.2.1]
  exact (path_bounds hi.1 valid).2

private theorem noChoice_closes (chains : Chains m Axis) (actual : Weights m) (bounds : EdgeBounds m)
    (valid : Bounds chains (lowerWeights bounds) actual (upperWeights bounds))
    (empty : widest bounds (pathSteps start (snapshot chains bounds).optimistic.order) = none) :
    (snapshot chains bounds).optimistic.ceiling = (snapshot chains bounds).pessimistic.ceiling := by
  let step := snapshot chains bounds
  have lo : WitnessCeilingDP.Optimal chains (lowerWeights bounds) start step.optimistic :=
    WitnessCeilingDP.solve_optimal chains _
  have hi : WitnessCeilingDP.Optimal chains (upperWeights bounds) start step.pessimistic :=
    WitnessCeilingDP.solve_optimal chains _
  have known := widest_spec bounds (pathSteps start step.optimistic.order)
  rw [empty] at known
  have same := cost_eq_of_exact_path bounds actual chains valid start step.optimistic.order lo.1 known
  have upper := hi.2.2 step.optimistic.order lo.1
  have lower := (snapshot_sound chains actual bounds valid {} #[] {})
  have all := Nat.le_trans (lower.1 _ lower.2.1) lower.2.2
  change step.optimistic.ceiling ≤ step.pessimistic.ceiling at all
  exact Nat.le_antisymm all (lo.2.1 ▸ same.symm ▸ upper)

private def searchLoop (chains : Chains m Axis) (base : EdgeBounds m) (probe : Step m → Nat × Work) :
    Nat → Memo → Array AggregateWitness.Measurement → Work → Answer m Axis
  | 0, memo, refinements, work => (snapshot chains (withMemo base memo)).report memo refinements work
  | fuel + 1, memo, refinements, work =>
    let bounds := withMemo base memo
    let step := snapshot chains bounds
    if step.optimistic.ceiling = step.pessimistic.ceiling then
      step.report memo refinements work
    else
      match widest bounds (pathSteps start step.optimistic.order) with
      | none => step.report memo refinements work
      | some edge =>
        let (value, used) := probe edge
        searchLoop chains base probe fuel (memo.insert (edgeKey edge) value)
          (refinements.push ⟨List.ofFn edge.1, edge.2.val, value⟩) (work.add used)

/-- The additional-edge budget excludes all replay used to establish the initial bounds. -/
def search (chains : Chains m Axis) (base : EdgeBounds m) (probe : Step m → Nat × Work)
    (budget : Nat) : Answer m Axis :=
  searchLoop chains (tabulateBounds chains base) probe budget {} #[] {}

private theorem chosen_edge (chains : Chains m Axis) (bounds : EdgeBounds m) (edge : Step m)
    (chosen : widest bounds (pathSteps start (snapshot chains bounds).optimistic.order) = some edge) :
    edge ∈ legalEdges chains ∧ 0 < uncertainty bounds edge := by
  have spec := widest_spec bounds (pathSteps start (snapshot chains bounds).optimistic.order)
  rw [chosen] at spec
  have lo := WitnessCeilingDP.solve_optimal chains (lowerWeights bounds)
  obtain ⟨inside, valid⟩ := pathSteps_legal chains start _ lo.1 edge spec.1
  exact ⟨legalEdges_contains chains edge inside valid, spec.2.1⟩

private theorem zero_closes (chains : Chains m Axis) (actual : Weights m) (bounds : EdgeBounds m)
    (valid : Bounds chains (lowerWeights bounds) actual (upperWeights bounds))
    (resolved : unresolved chains bounds = 0) :
    (snapshot chains bounds).optimistic.ceiling = (snapshot chains bounds).pessimistic.ceiling := by
  cases selected : widest bounds (pathSteps start (snapshot chains bounds).optimistic.order) with
  | none => exact noChoice_closes chains actual bounds valid selected
  | some edge =>
    obtain ⟨present, openEdge⟩ := chosen_edge chains bounds edge selected
    have counted : edge ∈ (legalEdges chains).filter (fun e => 0 < uncertainty bounds e) :=
      List.mem_filter.mpr ⟨present, decide_eq_true openEdge⟩
    have noEdges := List.length_eq_zero_iff.mp resolved
    rw [noEdges] at counted
    exact (List.not_mem_nil counted).elim

private theorem searchLoop_spec (chains : Chains m Axis) (actual : Weights m)
    (base : EdgeBounds m) (valid : Bounds chains (lowerWeights base) actual (upperWeights base))
    (probe : Step m → Nat × Work) (measured : ∀ edge, (probe edge).1 = actual edge.1 edge.2)
    (fuel : Nat) (memo : Memo) (known : MemoSound actual memo)
    (refinements : Array AggregateWitness.Measurement) (work : Work) :
    let answer := searchLoop chains base probe fuel memo refinements work
    Sound chains actual answer ∧ answer.refinements.size ≤ refinements.size + fuel ∧
      (unresolved chains (withMemo base memo) ≤ fuel → answer.lower = answer.upper) := by
  induction fuel generalizing memo refinements work with
  | zero =>
    let bounds := withMemo base memo
    have covered := memo_bounds chains actual base memo known valid
    refine ⟨snapshot_sound chains actual bounds covered memo refinements work, Nat.le_refl _, ?_⟩
    intro enough
    exact zero_closes chains actual bounds covered (Nat.eq_zero_of_le_zero enough)
  | succ fuel ih =>
    let bounds := withMemo base memo
    let step := snapshot chains bounds
    have covered := memo_bounds chains actual base memo known valid
    have reportSpec (closed : step.optimistic.ceiling = step.pessimistic.ceiling) :
        Sound chains actual (step.report memo refinements work) ∧
          (step.report memo refinements work).refinements.size ≤ refinements.size + (fuel + 1) ∧
          (unresolved chains bounds ≤ fuel + 1 →
            (step.report memo refinements work).lower = (step.report memo refinements work).upper) :=
      ⟨snapshot_sound chains actual bounds covered memo refinements work, Nat.le_add_right _ _, fun _ => closed⟩
    by_cases closed : step.optimistic.ceiling = step.pessimistic.ceiling
    · simp only [step, bounds] at closed
      simpa only [searchLoop, if_pos closed] using reportSpec closed
    · cases selected : widest bounds (pathSteps start step.optimistic.order) with
      | none =>
        have contradiction' := noChoice_closes chains actual bounds covered selected
        exact (closed contradiction').elim
      | some edge =>
        have paid : MemoSound actual (memo.insert (edgeKey edge) (probe edge).1) := by
          rw [measured]
          exact insert_sound actual memo known edge
        let added := refinements.push ⟨List.ofFn edge.1, edge.2.val, (probe edge).1⟩
        have recursed := ih _ paid added (work.add (probe edge).2)
        obtain ⟨present, openEdge⟩ := chosen_edge chains bounds edge selected
        have fewer := insertion_decreases chains base memo edge present openEdge (probe edge).1
        simp only [step, bounds] at closed selected
        simp only [searchLoop, if_neg closed, selected]
        refine ⟨recursed.1, ?_, ?_⟩
        · have count := recursed.2.1
          simp only [added, Array.size_push] at count
          omega
        · intro enough
          exact recursed.2.2 (by omega)

theorem search_spec (chains : Chains m Axis) (actual : Weights m) (base : EdgeBounds m)
    (valid : Bounds chains (lowerWeights base) actual (upperWeights base))
    (probe : Step m → Nat × Work) (measured : ∀ edge, (probe edge).1 = actual edge.1 edge.2)
    (budget : Nat) :
    let answer := search chains base probe budget
    Sound chains actual answer ∧ answer.refinements.size ≤ budget ∧
      (unresolved chains base ≤ budget → answer.lower = answer.upper) := by
  have fresh : MemoSound actual {} := by
    intro edge weight found
    simp at found
  have initial : withMemo base {} = base := by
    funext s j
    simp [withMemo]
  simpa only [search, tabulateBounds_eq, initial, Array.size_empty, Nat.zero_add] using
    searchLoop_spec chains actual base valid probe measured budget {} fresh #[] {}

private def FinalModel (chains : Chains m Axis) (actual : Weights m) (base : EdgeBounds m)
    (answer : Answer m Axis) : Prop :=
  let final := withMemo base answer.finalMemo
  Bounds chains (lowerWeights final) actual (upperWeights final) ∧
    answer.lower = (WitnessCeilingDP.solve chains (lowerWeights final)).ceiling ∧
    Path chains start answer.witness ∧ answer.upper = cost (upperWeights final) start answer.witness

private theorem searchLoop_finalModel (chains : Chains m Axis) (actual : Weights m)
    (base : EdgeBounds m) (valid : Bounds chains (lowerWeights base) actual (upperWeights base))
    (probe : Step m → Nat × Work) (measured : ∀ edge, (probe edge).1 = actual edge.1 edge.2)
    (fuel : Nat) (memo : Memo) (known : MemoSound actual memo)
    (refinements : Array AggregateWitness.Measurement) (work : Work) :
    FinalModel chains actual base (searchLoop chains base probe fuel memo refinements work) := by
  have report (memo : Memo) (known : MemoSound actual memo) refinements work :
      FinalModel chains actual base ((snapshot chains (withMemo base memo)).report memo refinements work) := by
    have upper := WitnessCeilingDP.solve_optimal chains (upperWeights (withMemo base memo))
    exact ⟨memo_bounds chains actual base memo known valid, rfl, upper.1, upper.2.1.symm⟩
  induction fuel generalizing memo refinements work with
  | zero => exact report memo known refinements work
  | succ fuel ih =>
    simp only [searchLoop]
    split
    · exact report memo known refinements work
    · split
      · exact report memo known refinements work
      · rename_i edge _
        apply ih
        rw [measured]
        exact insert_sound actual memo known edge

theorem search_finalModel (chains : Chains m Axis) (actual : Weights m) (base : EdgeBounds m)
    (valid : Bounds chains (lowerWeights base) actual (upperWeights base))
    (probe : Step m → Nat × Work) (measured : ∀ edge, (probe edge).1 = actual edge.1 edge.2)
    (budget : Nat) :
    let answer := search chains base probe budget
    let final := withMemo base answer.finalMemo
    Bounds chains (lowerWeights final) actual (upperWeights final) ∧
      answer.lower = (WitnessCeilingDP.solve chains (lowerWeights final)).ceiling ∧
      Path chains start answer.witness ∧ answer.upper = cost (upperWeights final) start answer.witness := by
  have fresh : MemoSound actual {} := by
    intro edge weight found
    simp at found
  simpa only [search, tabulateBounds_eq, FinalModel] using
    searchLoop_finalModel chains actual base valid probe measured budget {} fresh #[] {}

private def measurementKey (measurement : AggregateWitness.Measurement) : AggregateWitness.Key :=
  (measurement.counts, measurement.chain)

private def TraceKnown (memo : Memo) (trace : Array AggregateWitness.Measurement) : Prop :=
  (trace.toList.map measurementKey).Nodup ∧ ∀ r ∈ trace.toList, memo[measurementKey r]? = some r.weight

private theorem trace_push (base : EdgeBounds m) (memo : Memo) (edge : Step m) (weight : Nat)
    (openEdge : 0 < uncertainty (withMemo base memo) edge)
    (trace : Array AggregateWitness.Measurement) (known : TraceKnown memo trace) :
    TraceKnown (memo.insert (edgeKey edge) weight) (trace.push ⟨List.ofFn edge.1, edge.2.val, weight⟩) := by
  have missing : memo[edgeKey edge]? = none := by
    cases found : memo[edgeKey edge]? with
    | none => rfl
    | some value => simp [uncertainty, memo_eq base memo edge value found] at openEdge
  have fresh : edgeKey edge ∉ trace.toList.map measurementKey := by
    intro present
    obtain ⟨r, member, eq⟩ := List.mem_map.mp present
    have observed := known.2 r member
    rw [eq, missing] at observed
    contradiction
  constructor
  · simp only [Array.push_toList, List.map_append, List.map_cons, List.map_nil, List.Nodup,
      List.pairwise_append, List.pairwise_singleton, true_and, List.mem_singleton, forall_eq]
    refine ⟨known.1, ?_⟩
    intro x mem
    intro eq
    change x = edgeKey edge at eq
    exact fresh (eq ▸ mem)
  · intro r mem
    simp only [Array.push_toList, List.mem_append, List.mem_singleton] at mem
    rcases mem with earlier | rfl
    · have recorded := known.2 r earlier
      have unequal : edgeKey edge ≠ measurementKey r := by
        intro eq
        rw [← eq, missing] at recorded
        contradiction
      simpa [Std.HashMap.getElem?_insert, unequal] using recorded
    · exact Std.HashMap.getElem?_insert_self

private theorem searchLoop_distinct (chains : Chains m Axis) (base : EdgeBounds m)
    (probe : Step m → Nat × Work) (fuel : Nat) (memo : Memo)
    (trace : Array AggregateWitness.Measurement) (work : Work) (known : TraceKnown memo trace) :
    ((searchLoop chains base probe fuel memo trace work).refinements.toList.map measurementKey).Nodup := by
  induction fuel generalizing memo trace work with
  | zero => exact known.1
  | succ fuel ih =>
    let bounds := withMemo base memo
    let step := snapshot chains bounds
    by_cases closed : step.optimistic.ceiling = step.pessimistic.ceiling
    · simpa [searchLoop, step, bounds, closed, Snapshot.report] using known.1
    · cases chosen : widest bounds (pathSteps start step.optimistic.order) with
      | none =>
        simpa [searchLoop, step, bounds, closed, chosen, Snapshot.report] using known.1
      | some edge =>
        have spec := widest_spec bounds (pathSteps start step.optimistic.order)
        rw [chosen] at spec
        have next := trace_push base memo edge (probe edge).1 spec.2.1 trace known
        simpa [searchLoop, step, bounds, closed, chosen] using ih _ _ _ next

theorem search_distinct (chains : Chains m Axis) (base : EdgeBounds m) (probe : Step m → Nat × Work)
    (budget : Nat) :
    ((search chains base probe budget).refinements.toList.map fun r => (r.counts, r.chain)).Nodup := by
  exact searchLoop_distinct chains (tabulateBounds chains base) probe budget {} #[] {} (by simp [TraceKnown])

theorem search_closes (chains : Chains m Axis) (actual : Weights m) (base : EdgeBounds m)
    (valid : Bounds chains (lowerWeights base) actual (upperWeights base))
    (probe : Step m → Nat × Work) (measured : ∀ edge, (probe edge).1 = actual edge.1 edge.2)
    (budget : Nat) (enough : (legalEdges chains).length ≤ budget) :
    (search chains base probe budget).lower = (search chains base probe budget).upper :=
  (search_spec chains actual base valid probe measured budget).2.2
    (Nat.le_trans (unresolved_le_edges chains base) enough)

#print axioms search_spec
#print axioms search_closes
#print axioms search_distinct

end AdaptiveWitnessSearch
