import Lean.Data.Json
import OrderInterval
import DirectOrderReplay
import PrefixOrderReplay
import CacheBudgetFrontier
import AggregateWitness
import AdaptiveWitnessSearch

namespace CheckOrderCertificate

open OrderInterval
open StructuralCertificateBounds (StateBounds containsInterval stateBounds)

structure Edge where
  chain : Nat
  lower : Nat
  upper : Nat
  deriving Lean.FromJson, Lean.ToJson

structure Row where
  counts : List Nat
  floor : Nat
  edges : List Edge
  deriving Lean.FromJson, Lean.ToJson

structure Wire where
  schema : Nat
  chains : List (List Nat)
  rows : List Row
  witness : List Nat
  lower : Nat
  upper : Nat
  deriving Lean.FromJson, Lean.ToJson

structure ReplayRow where
  counts : List Nat
  weights : List Nat
  deriving Lean.FromJson, Lean.ToJson

structure Replay where
  schema : Nat
  chains : List (List Nat)
  rows : List ReplayRow
  deriving Lean.FromJson, Lean.ToJson

structure InputReview where
  lower : Nat
  upper : Nat
  replay : Replay
  work : DirectOrderReplay.Work
  deriving Lean.ToJson

structure PrefixInputReview where
  lower : Nat
  upper : Nat
  replay : Replay
  work : PrefixOrderReplay.Work
  maxCoefficientEntries : Nat
  maxCoefficientSlots : Nat
  maxPowerEntries : Nat
  deriving Lean.ToJson

structure StructuralReview where
  lower : Nat
  upper : Nat
  modulus : Nat
  assumesFieldResidues : Bool := true
  checkedStates : Nat := 0
  checkedEdges : Nat := 0
  termVisits : Nat := 0
  peakBuckets : Nat := 0
  deriving Lean.ToJson

structure HybridReplayRow where
  counts : List Nat
  chains : List Nat
  weights : List Nat
  deriving Lean.ToJson

structure HybridRowReview where
  structuralEdges : Nat := 0
  peakBuckets : Nat := 0
  replay : Option HybridReplayRow := none
  work : DirectOrderReplay.Work := {}

structure HybridReview where
  lower : Nat
  upper : Nat
  modulus : Nat
  assumesFieldResidues : Bool := true
  structuralStates : Nat := 0
  structuralEdges : Nat := 0
  structuralTermVisits : Nat := 0
  peakBuckets : Nat := 0
  replayedEdges : Nat := 0
  replayedRows : Array HybridReplayRow := #[]
  work : DirectOrderReplay.Work := {}
  deriving Lean.ToJson

structure Graph (m : Nat) where
  chains : Chains m Nat
  lower : Weights m
  upper : Weights m
  table : State m → Nat
  witness : List (Move m Nat)
  lowerClaim : Nat
  upperClaim : Nat

def checks (g : Graph m) : List (Bool × String) :=
  [(decide (g.table (finish g.chains) = 0), "terminal floor must be zero"),
   (auditEdges g.chains (fun s j => decide (g.lower s j ≤ g.upper s j)), "an edge interval is reversed"),
   (auditEdges g.chains
       (fun s j => decide (g.table s ≤ g.lower s j + g.table (advance s j))),
     "a lower-table inequality failed"),
   (decide (g.lowerClaim = g.table start), "claimed lower bound differs from the starting floor"),
   ((List.finRange m).all (fun j => project j g.witness == g.chains j), "witness is not a legal chain interleaving"),
   (decide (g.upperClaim = cost g.upper start g.witness), "claimed upper bound differs from the witness cost"),
   (decide (g.lowerClaim ≤ g.upperClaim), "claimed interval is reversed")]

/-- The checks establish the interval whenever the supplied edges bound the actual weights. -/
theorem checks_sound (g : Graph m) (ok : (checks g).all Prod.fst = true) (actual : Weights m)
    (evidence : Bounds g.chains g.lower actual g.upper) :
    (∀ order, Path g.chains start order → g.lowerClaim ≤ cost actual start order) ∧
      Path g.chains start g.witness ∧ cost actual start g.witness ≤ g.upperClaim := by
  simp only [checks, List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true] at ok
  obtain ⟨terminal, _, audit, low, legal, high, _⟩ := ok
  have table := checked_lower_table g.chains g.lower g.table (of_decide_eq_true terminal) audit
  have witness : Path g.chains start g.witness := (legal_paths g.chains g.witness).mpr (fun j =>
    beq_iff_eq.mp (List.all_eq_true.mp legal j (mem_finRange j)))
  obtain ⟨floor, ceiling⟩ := order_interval evidence table witness
  exact ⟨fun order walk => (of_decide_eq_true low).symm ▸ floor order walk,
    witness, (of_decide_eq_true high).symm ▸ ceiling⟩

def checkGraph (g : Graph m) : Except String Unit :=
  match (checks g).find? (fun entry => !entry.1) with
  | none => .ok ()
  | some (_, message) => .error message

private theorem checkGraph_flags (g : Graph m) (ok : checkGraph g = .ok ()) :
    (checks g).all Prod.fst = true := by
  unfold checkGraph at ok
  split at ok
  · rename_i _ noneFound
    apply List.all_eq_true.mpr
    intro entry mem
    cases h : entry.1 with
    | true => rfl
    | false =>
      have noFalse := List.find?_eq_none.mp noneFound entry mem
      simp [h] at noFalse
  · contradiction

private theorem checkedWitness (g : Graph m) (ok : checkGraph g = .ok ()) :
    Path g.chains start g.witness := by
  have flags := checkGraph_flags g ok
  simp only [checks, List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true] at flags
  exact (legal_paths g.chains g.witness).mpr (fun j =>
    beq_iff_eq.mp (List.all_eq_true.mp flags.2.2.2.2.1 j (mem_finRange j)))

theorem checkGraph_sound (g : Graph m) (ok : checkGraph g = .ok ()) (actual : Weights m)
    (evidence : Bounds g.chains g.lower actual g.upper) :
    (∀ order, Path g.chains start order → g.lowerClaim ≤ cost actual start order) ∧
      Path g.chains start g.witness ∧ cost actual start g.witness ≤ g.upperClaim :=
  checks_sound g (checkGraph_flags g ok) actual evidence

/-- The source state and selected chain at each step of an order. -/
abbrev witnessSteps (s : State m) (moves : List (Move m Nat)) : List (State m × Fin m) :=
  AdaptiveWitnessSearch.pathSteps s moves

theorem witnessCost_le (s : State m) (moves : List (Move m Nat)) (actual upper : Weights m)
    (bounds : ∀ t j, (t, j) ∈ witnessSteps s moves → actual t j ≤ upper t j) :
    cost actual s moves ≤ cost upper s moves := by
  induction moves generalizing s with
  | nil => simp [cost]
  | cons move rest ih =>
    obtain ⟨j, a⟩ := move
    apply Nat.add_le_add
    · exact bounds s j (by simp [witnessSteps, AdaptiveWitnessSearch.pathSteps])
    · exact ih (advance s j) (fun t k mem => bounds t k (by simp [witnessSteps, AdaptiveWitnessSearch.pathSteps, mem]))

theorem witnessSteps_legal (g : Graph m) (s : State m) (moves : List (Move m Nat))
    (walk : Path g.chains s moves) (t : State m) (j : Fin m)
    (present : (t, j) ∈ witnessSteps s moves) :
    InRange g.chains t ∧ t j < (g.chains j).length :=
  AdaptiveWitnessSearch.pathSteps_legal g.chains s moves walk (t, j) present

private theorem checkGraph_lower_sound (g : Graph m) (ok : checkGraph g = .ok ()) (actual : Weights m)
    (lowerNeeds : ∀ s j, InRange g.chains s → s j < (g.chains j).length →
      g.table s - g.table (advance s j) ≤ actual s j) :
    ∀ order, Path g.chains start order → g.lowerClaim ≤ cost actual start order := by
  have flags := checkGraph_flags g ok
  simp only [checks, List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true] at flags
  obtain ⟨terminal, _, _, low, _, _, _⟩ := flags
  have table : LowerTable g.chains actual g.table := ⟨of_decide_eq_true terminal, by
    intro s j inside legalEdge
    have needed := lowerNeeds s j inside legalEdge
    omega⟩
  exact fun _ walk => (of_decide_eq_true low).symm ▸ lower_table_sound walk table

theorem checkGraph_total_sound (g : Graph m) (ok : checkGraph g = .ok ()) (actual : Weights m)
    (lowerNeeds : ∀ s j, InRange g.chains s → s j < (g.chains j).length →
      g.table s - g.table (advance s j) ≤ actual s j)
    (upper : cost actual start g.witness ≤ g.upperClaim) :
    (∀ order, Path g.chains start order → g.lowerClaim ≤ cost actual start order) ∧
      Path g.chains start g.witness ∧ cost actual start g.witness ≤ g.upperClaim :=
  ⟨checkGraph_lower_sound g ok actual lowerNeeds, checkedWitness g ok, upper⟩

theorem checkGraph_witness_sound (g : Graph m) (ok : checkGraph g = .ok ()) (actual : Weights m)
    (lowerNeeds : ∀ s j, InRange g.chains s → s j < (g.chains j).length →
      g.table s - g.table (advance s j) ≤ actual s j)
    (upperNeeds : ∀ s j, (s, j) ∈ witnessSteps start g.witness → actual s j ≤ g.upper s j) :
    (∀ order, Path g.chains start order → g.lowerClaim ≤ cost actual start order) ∧
      Path g.chains start g.witness ∧ cost actual start g.witness ≤ g.upperClaim := by
  have flags := checkGraph_flags g ok
  simp only [checks, List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true] at flags
  obtain ⟨_, _, _, _, _, high, _⟩ := flags
  exact checkGraph_total_sound g ok actual lowerNeeds
    ((of_decide_eq_true high).symm ▸ witnessCost_le start g.witness actual g.upper upperNeeds)

private theorem exactWitness (g : Graph m) (actual : Weights m) (matching : g.lowerClaim = g.upperClaim)
    (bounds : (∀ order, Path g.chains start order → g.lowerClaim ≤ cost actual start order) ∧
      Path g.chains start g.witness ∧ cost actual start g.witness ≤ g.upperClaim) :
    cost actual start g.witness = g.lowerClaim ∧
      ∀ order, Path g.chains start order → cost actual start g.witness ≤ cost actual start order := by
  obtain ⟨floor, legal, ceiling⟩ := bounds
  have attained := Nat.le_antisymm (matching ▸ ceiling) (floor g.witness legal)
  exact ⟨attained, fun order walk => attained ▸ floor order walk⟩

theorem checked_exact (g : Graph m) (ok : checkGraph g = .ok ()) (actual : Weights m)
    (evidence : Bounds g.chains g.lower actual g.upper) (matchesBounds : g.lowerClaim = g.upperClaim) :
    cost actual start g.witness = g.lowerClaim ∧
      ∀ order, Path g.chains start order → cost actual start g.witness ≤ cost actual start order := by
  obtain ⟨floor, legal, ceiling⟩ := checkGraph_sound g ok actual evidence
  have attained := Nat.le_antisymm (matchesBounds ▸ ceiling) (floor g.witness legal)
  exact ⟨attained, fun order path => attained ▸ floor order path⟩

def rowFor (rows : Std.HashMap (List Nat) Row) (s : State m) : Option Row :=
  rows[List.ofFn s]?

def decode (wire : Wire) : Except String (Graph wire.chains.length) := do
  unless wire.schema == 1 do throw "unsupported certificate schema"
  let allAxes := wire.chains.flatten
  unless allAxes.eraseDups.length == allAxes.length do throw "an axis occurs in more than one chain position"
  let chainArray := wire.chains.toArray
  let chains (j : Fin wire.chains.length) := chainArray[j.val]!
  let lengths := wire.chains.map List.length
  unless wire.rows.length == lengths.foldl (fun product n => product * (n + 1)) 1 do
    throw "row count differs from the size of the chain graph"
  let expected := (states wire.chains.length (finish chains)).map (fun s => List.ofFn s)
  unless wire.rows.map Row.counts == expected do throw "count rows must cover the graph in lexicographic order"
  for row in wire.rows do
    let choices := (List.range lengths.length).filter (fun j => row.counts[j]! < lengths[j]!)
    unless row.edges.map Edge.chain == choices do throw s!"missing, duplicate, or invalid edge at {row.counts}"
  let rows := Std.HashMap.ofList (wire.rows.map fun row => (row.counts, row))
  let owner := Std.HashMap.ofList ((wire.chains.zipIdx).flatMap
    (fun (chain, index) => chain.map fun axis => (axis, index)))
  let witness ← wire.witness.mapM fun axis => do
    let some j := owner[axis]? | throw s!"witness axis {axis} is outside the chain partition"
    if bounded : j < wire.chains.length then pure (⟨j, bounded⟩, axis)
    else throw "invalid witness chain"
  let edge (s : State wire.chains.length) (j : Fin wire.chains.length) :=
    (rowFor rows s).bind (fun row => row.edges.find? (fun e => e.chain == j.val))
  return {
    chains, witness
    lower := fun s j => ((edge s j).map Edge.lower).getD 0
    upper := fun s j => ((edge s j).map Edge.upper).getD 0
    table := fun s => ((rowFor rows s).map Row.floor).getD 0
    lowerClaim := wire.lower
    upperClaim := wire.upper
  }

def checkReplay (wire : Wire) (replay : Replay) : Except String Unit := do
  unless replay.schema == 1 && replay.chains == wire.chains do throw "replay schema or chains differ"
  unless replay.rows.length == wire.rows.length do throw "replay row count differs"
  for (row, measured) in wire.rows.zip replay.rows do
    unless row.counts == measured.counts && row.edges.length == measured.weights.length do
      throw s!"replay shape differs at {row.counts}"
    for (edge, actual) in row.edges.zip measured.weights do
      unless edge.lower ≤ actual && actual ≤ edge.upper do
        throw s!"replay weight {actual} outside [{edge.lower}, {edge.upper}] at {row.counts}, chain {edge.chain}"

private def powerAxes (chains : List (List Nat)) : List Nat :=
  -- The last axis of a single chain is assigned only at the terminal state.
  match chains with
  | [chain] => chain.dropLast
  | _ => chains.flatten

def checkInput (wire : Wire) (input : DirectOrderReplay.Input)
    (powerLimit : Option Nat := none) : Except String InputReview := do
  checkGraph (← decode wire)
  let poly ← DirectOrderReplay.prepare input wire.chains
  let cache := powerLimit.map (DirectOrderReplay.buildPowerTable poly (powerAxes wire.chains))
  let inserted := (cache.map Std.HashMap.size).getD 0
  let mut rows : Array ReplayRow := #[]
  let mut work : DirectOrderReplay.Work := {powerEvaluations := inserted, maxPowerEntries := inserted}
  for row in wire.rows do
    let (weights, rowWork) := DirectOrderReplay.replayRow poly wire.chains row.counts
      (row.edges.map Edge.chain) cache
    rows := rows.push ⟨row.counts, weights⟩
    work := work.add rowWork
  let replay : Replay := ⟨1, wire.chains, rows.toList⟩
  checkReplay wire replay
  return ⟨wire.lower, wire.upper, replay, work⟩

def checkPrefixInput (wire : Wire) (input : DirectOrderReplay.Input) (limit : Nat) (prune : Bool)
    (powerLimit : Option Nat := none) :
    Except String PrefixInputReview := do
  checkGraph (← decode wire)
  let poly ← DirectOrderReplay.prepare input wire.chains
  let mut rows : Array ReplayRow := #[]
  let powers := powerLimit.map (DirectOrderReplay.buildPowerTable poly (powerAxes wire.chains))
  let preloaded := (powers.map Std.HashMap.size).getD 0
  let mut work : PrefixOrderReplay.Work := {powerEvaluations := preloaded}
  let mut cache : PrefixOrderReplay.Cache := {}
  for row in wire.rows do
    let result := PrefixOrderReplay.replayRow poly wire.chains row.counts (row.edges.map Edge.chain)
      limit cache prune powers
    rows := rows.push ⟨row.counts, result.weights⟩
    work := work.add result.work
    cache := result.cache
  let replay : Replay := ⟨1, wire.chains, rows.toList⟩
  checkReplay wire replay
  return ⟨wire.lower, wire.upper, replay, work, cache.entries, cache.slots, preloaded⟩

def checkStructuralInput (wire : Wire) (input : DirectOrderReplay.Input) :
    Except String StructuralReview := do
  checkGraph (← decode wire)
  let poly ← DirectOrderReplay.prepare input wire.chains
  let termsPerState := if poly.domains.any (·.isEmpty) then 0 else poly.terms.length
  let mut review : StructuralReview := {lower := wire.lower, upper := wire.upper, modulus := poly.modulus}
  for row in wire.rows do
    unless row.edges.isEmpty do
      let state := StructuralCertificateBounds.stateBounds poly wire.chains row.counts
      for edge in row.edges do
        let (lower, upper) := state.interval edge.chain
        unless StructuralCertificateBounds.containsInterval (edge.lower, edge.upper) (lower, upper) do
          throw s!"edge at {row.counts}, chain {edge.chain}: [{edge.lower}, {edge.upper}] does not contain structural interval [{lower}, {upper}]"
      review := { review with
        checkedStates := review.checkedStates + 1
        checkedEdges := review.checkedEdges + row.edges.length
        termVisits := review.termVisits + termsPerState
        peakBuckets := max review.peakBuckets state.support.2 }
  return review

def Edge.interval (edge : Edge) : Nat × Nat := (edge.lower, edge.upper)

def needsReplay (state : StateBounds) (edge : Edge) : Bool :=
  !containsInterval edge.interval (state.interval edge.chain)

def residualEdges (state : StateBounds) (row : Row) : List Edge :=
  row.edges.filter (needsReplay state)

private def plannedReplayChains (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : Row) : List Nat :=
  if row.edges.isEmpty then []
  else (residualEdges (stateBounds poly chains row.counts) row).map Edge.chain

def hybridLookupBins (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) : CachedReplayBudget.LookupBins :=
  rows.flatMap fun row => CachedReplayBudget.rowLookupBins poly chains row.counts
    (plannedReplayChains poly chains row)

private theorem hybridLookupBins_cons (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : Row) (rest : List Row) :
    hybridLookupBins poly chains (row :: rest) =
      CachedReplayBudget.rowLookupBins poly chains row.counts (plannedReplayChains poly chains row) ++
        hybridLookupBins poly chains rest := rfl

theorem hybridLookupFrequency (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (key : CachedReplayBudget.PowerKey) :
    RankedPowerCache.frequency (RankedPowerCache.profile (hybridLookupBins poly chains rows)) key =
      (rows.flatMap fun row => CachedReplayBudget.replayLookupKeys poly chains row.counts
        (plannedReplayChains poly chains row)).count key := by
  rw [RankedPowerCache.frequency_correct]
  induction rows with
  | nil => rfl
  | cons row rest ih =>
    simp [hybridLookupBins_cons, List.flatMap_cons, CanonicalHistogram.massAt_append, List.count_append,
      CachedReplayBudget.rowLookupBins_frequency, ih]

private theorem hybridLookupBins_cost (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (table : DirectOrderReplay.PowerTable) :
    CachedReplayBudget.scoreBins (CachedReplayBudget.missKey table) (hybridLookupBins poly chains rows) =
      CanonicalRankMarginals.sumMap (fun row =>
        (DirectOrderReplay.replayRow poly chains row.counts (plannedReplayChains poly chains row)
          (some table)).2.powerEvaluations) rows := by
  induction rows with
  | nil => rfl
  | cons row rest ih =>
    simp [hybridLookupBins_cons, CachedReplayBudget.scoreBins_append,
      CachedReplayBudget.rowLookupBins_misses, CachedReplayBudget.rowMisses_correct, ih]

def rankedHybridPlan (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (capacity : Nat) : CachedReplayBudget.PowerPlan :=
  if capacity == 0 then {}
  else RankedPowerCache.plan (RankedPowerCache.profile (hybridLookupBins poly chains rows)) capacity

theorem rankedHybridPlan_eq (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (capacity : Nat) :
    rankedHybridPlan poly chains rows capacity =
      RankedPowerCache.plan (RankedPowerCache.profile (hybridLookupBins poly chains rows)) capacity := by
  cases capacity with
  | zero => rfl
  | succ n => simp [rankedHybridPlan]

theorem rankedHybridPlan_bound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (capacity : Nat) :
    (rankedHybridPlan poly chains rows capacity).size ≤ capacity := by
  rw [rankedHybridPlan_eq]
  exact RankedPowerCache.plan_bound _ _

/-- Rank by savings on the same edge subset the hybrid reviewer replays. -/
theorem rankedHybridPlan_optimal (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (capacity : Nat) (other : DirectOrderReplay.PowerTable)
    (fits : other.size ≤ capacity) :
    let cost (table : DirectOrderReplay.PowerTable) :=
      table.size + CanonicalRankMarginals.sumMap (fun row =>
        (DirectOrderReplay.replayRow poly chains row.counts (plannedReplayChains poly chains row)
          (some table)).2.powerEvaluations) rows
    cost (CachedReplayBudget.materialize poly.modulus (rankedHybridPlan poly chains rows capacity)) ≤ cost other := by
  dsimp only
  rw [rankedHybridPlan_eq, ← hybridLookupBins_cost, ← hybridLookupBins_cost]
  exact RankedPowerCache.materializedCost_best _ _ _ other fits

def hybridFrontier (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (capacity : Nat) : CacheBudgetFrontier.Frontier :=
  CacheBudgetFrontier.frontier (hybridLookupBins poly chains rows) capacity

/-- Count the preload and exactly the powers performed on the replayed edge subsets. -/
def hybridPowerCost (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (table : DirectOrderReplay.PowerTable) : Nat :=
  table.size + CanonicalRankMarginals.sumMap (fun row =>
    (DirectOrderReplay.replayRow poly chains row.counts (plannedReplayChains poly chains row)
      (some table)).2.powerEvaluations) rows

theorem hybridPowerCost_eq (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (table : DirectOrderReplay.PowerTable) :
    hybridPowerCost poly chains rows table =
      RankedPowerCache.staticCost (hybridLookupBins poly chains rows) table.keys := by
  rw [RankedPowerCache.powerTableCost, hybridLookupBins_cost]
  rfl

theorem hybridFrontier_at (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (limit entries : Nat) (within : entries ≤ limit) :
    let curve := hybridFrontier poly chains rows limit
    curve.powers[min entries curve.ranked.length]? =
      some (hybridPowerCost poly chains rows (CachedReplayBudget.materialize poly.modulus (curve.plan entries))) := by
  dsimp only [hybridFrontier]
  rw [CacheBudgetFrontier.frontierPlan_eq _ _ _ within, hybridPowerCost, ← hybridLookupBins_cost,
    RankedPowerCache.materializedCost_eq]
  exact CacheBudgetFrontier.frontier_at _ _ _ within

theorem hybridFrontier_infeasible (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (limit budget : Nat)
    (rejected : (hybridFrontier poly chains rows limit).select budget = none)
    (other : DirectOrderReplay.PowerTable) (allowed : other.size ≤ limit) :
    budget < hybridPowerCost poly chains rows other := by
  rw [hybridPowerCost_eq]
  exact CacheBudgetFrontier.selection_infeasible _ limit budget rejected other.keys
    ((Std.HashMap.distinct_keys (m := other)).imp (fun h => by simpa using h))
    (by simpa only [Std.HashMap.length_keys] using allowed)

theorem hybridFrontier_minimal (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List Row) (limit budget entries : Nat)
    (selected : (hybridFrontier poly chains rows limit).select budget = some entries)
    (other : DirectOrderReplay.PowerTable) (allowed : other.size ≤ limit)
    (feasible : hybridPowerCost poly chains rows other ≤ budget) :
    entries ≤ other.size := by
  rw [hybridPowerCost_eq] at feasible
  rw [← Std.HashMap.length_keys]
  exact CacheBudgetFrontier.selection_minimal _ limit budget entries selected other.keys
    ((Std.HashMap.distinct_keys (m := other)).imp (fun h => by simpa using h))
    (by simpa only [Std.HashMap.length_keys] using allowed) feasible

def replayAccepts (edge : Edge) (weight : Option Nat) : Bool :=
  match weight with
  | none => false
  | some actual => containsInterval edge.interval (actual, actual)

private def rowPowerCost (state : StateBounds) (poly : DirectOrderReplay.Polynomial)
    (chains : List (List Nat)) (depths edges : List Nat) (cache : Option DirectOrderReplay.PowerTable) : Nat :=
  match cache with
  | none => state.replayPowers poly chains depths edges.isEmpty
  | some table => CachedReplayBudget.rowMisses poly chains depths edges table

private theorem rowPowerCost_correct (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (depths edges : List Nat) (cache : Option DirectOrderReplay.PowerTable) :
    rowPowerCost (stateBounds poly chains depths) poly chains depths edges cache =
      (DirectOrderReplay.replayRow poly chains depths edges cache).2.powerEvaluations := by
  cases cache with
  | none => exact StructuralCertificateBounds.replayPowers_correct poly chains depths edges
  | some table => exact CachedReplayBudget.rowMisses_correct poly chains depths edges table

private def rowReplayRecord (counts chainIds weights : List Nat) : Option HybridReplayRow :=
  if chainIds.isEmpty then none else some ⟨counts, chainIds, weights⟩

def checkHybridRow (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat)) (row : Row)
    (remaining : Option Nat := none) (cache : Option DirectOrderReplay.PowerTable := none) :
    Except String HybridRowReview :=
  if row.edges.isEmpty then .ok {}
  else
    let state := stateBounds poly chains row.counts
    let residual := residualEdges state row
    let chainIds := residual.map Edge.chain
    if remaining.any (fun limit => limit < rowPowerCost state poly chains row.counts chainIds cache) then
      let required := rowPowerCost state poly chains row.counts chainIds cache
      .error s!"hybrid power budget exhausted at {row.counts}, chains {chainIds}: requires {required}, remaining {remaining.getD 0}"
    else
      let (weights, work) := DirectOrderReplay.replayRow poly chains row.counts chainIds cache
      let lookup := weights.toArray
      match residual.zipIdx.find? (fun entry => !replayAccepts entry.1 lookup[entry.2]?) with
      | some (edge, slot) => .error (s!"hybrid replay weight {lookup[slot]?.getD 0} outside [{edge.lower}, {edge.upper}] at {row.counts}, chain {edge.chain}")
      | none => .ok {
          structuralEdges := row.edges.length - residual.length
          peakBuckets := state.support.2
          replay := rowReplayRecord row.counts chainIds weights
          work }

theorem checkHybridRow_budget_exhausted (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : Row) (limit : Nat) (cache : Option DirectOrderReplay.PowerTable) (active : row.edges.isEmpty = false) :
    let state := stateBounds poly chains row.counts
    let chainIds := (residualEdges state row).map Edge.chain
    let required := rowPowerCost state poly chains row.counts chainIds cache
    limit < required →
      checkHybridRow poly chains row (some limit) cache =
        .error s!"hybrid power budget exhausted at {row.counts}, chains {chainIds}: requires {required}, remaining {limit}" := by
  dsimp only
  intro insufficient
  simp [checkHybridRow, active, insufficient]

theorem checkHybridRow_power_le (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : Row) (limit : Nat) (cache : Option DirectOrderReplay.PowerTable) (result : HybridRowReview)
    (accepted : checkHybridRow poly chains row (some limit) cache = .ok result) :
    result.work.powerEvaluations ≤ limit := by
  unfold checkHybridRow at accepted
  split at accepted
  · cases accepted
    exact Nat.zero_le _
  · simp only [rowPowerCost_correct, Option.any_some, decide_eq_true_eq] at accepted
    split at accepted
    · contradiction
    · rename_i within
      split at accepted
      · contradiction
      · cases accepted
        exact Nat.le_of_not_gt within

private theorem checkHybridRow_outputs (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : Row) (remaining : Option Nat) (cache : Option DirectOrderReplay.PowerTable)
    (result : HybridRowReview) (accepted : checkHybridRow poly chains row remaining cache = .ok result) :
    let selected := plannedReplayChains poly chains row
    let replay := DirectOrderReplay.replayRow poly chains row.counts selected cache
    result.work = replay.2 ∧ result.replay = rowReplayRecord row.counts selected replay.1 := by
  by_cases terminal : row.edges.isEmpty = true
  · simp [checkHybridRow, terminal] at accepted
    cases accepted
    simp [plannedReplayChains, terminal, DirectOrderReplay.replayRow, rowReplayRecord]
  · let edges := residualEdges (stateBounds poly chains row.counts) row
    let weights := (DirectOrderReplay.replayRow poly chains row.counts (edges.map Edge.chain) cache).1
    have splitBudget : remaining.any (fun limit =>
        limit < rowPowerCost (stateBounds poly chains row.counts) poly chains row.counts
          (edges.map Edge.chain) cache) = false := by
      by_cases insufficient : remaining.any (fun limit =>
          limit < rowPowerCost (stateBounds poly chains row.counts) poly chains row.counts
            (edges.map Edge.chain) cache) = true
      · simp [checkHybridRow, terminal, edges, insufficient] at accepted
      · simpa using insufficient
    cases failure : edges.zipIdx.find? (fun entry => !replayAccepts entry.1 weights.toArray[entry.2]?) with
    | none =>
      simp only [weights, edges] at failure splitBudget
      simp only [checkHybridRow, terminal, ↓reduceIte, splitBudget, Bool.false_eq_true, failure,
        Except.ok.injEq] at accepted
      subst result
      simp [plannedReplayChains, terminal]
    | some rejected =>
      cases rejected
      simp [weights, edges] at failure splitBudget
      simp [checkHybridRow, terminal, splitBudget, failure] at accepted

private theorem checkHybridRow_cost (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : Row) (remaining : Option Nat) (cache : Option DirectOrderReplay.PowerTable)
    (result : HybridRowReview) (accepted : checkHybridRow poly chains row remaining cache = .ok result) :
    result.work.powerEvaluations =
      (DirectOrderReplay.replayRow poly chains row.counts (plannedReplayChains poly chains row)
        cache).2.powerEvaluations :=
  congrArg DirectOrderReplay.Work.powerEvaluations
    (checkHybridRow_outputs poly chains row remaining cache result accepted).1

private def ExactReplay (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : HybridReplayRow) : Prop :=
  ∀ (slot chain weight : Nat), row.chains[slot]? = some chain → row.weights[slot]? = some weight →
    weight = DirectOrderReplay.canonicalEdgeWork poly chains row.counts chain

private theorem checkHybridRow_record_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : Row) (remaining : Option Nat) (cache : Option DirectOrderReplay.PowerTable)
    (sound : DirectOrderReplay.CacheSound poly.modulus cache)
    (result : HybridRowReview) (accepted : checkHybridRow poly chains row remaining cache = .ok result)
    (replay : HybridReplayRow) (stored : result.replay = some replay) :
    ExactReplay poly chains replay := by
  have shape := (checkHybridRow_outputs poly chains row remaining cache result accepted).2
  rw [shape] at stored
  simp only [rowReplayRecord] at stored
  split at stored
  · contradiction
  · cases stored
    intro slot chain weight edge observed
    have exactWeight := DirectOrderReplay.replayRowWith_correct poly chains row.counts
      (plannedReplayChains poly chains row) slot chain edge cache sound
    simpa [observed] using exactWeight

theorem replay_subset_weight (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (counts full selected : List Nat) (i j chain : Nat)
    (inFull : full[i]? = some chain) (inSubset : selected[j]? = some chain)
    (cache : Option DirectOrderReplay.PowerTable) (sound : DirectOrderReplay.CacheSound poly.modulus cache) :
    (DirectOrderReplay.replayRow poly chains counts selected cache).1[j]?.getD 0 =
      (DirectOrderReplay.replayRow poly chains counts full).1[i]?.getD 0 := by
  rw [DirectOrderReplay.replayRowWith_correct _ _ _ _ _ _ inSubset cache sound,
    DirectOrderReplay.replayRow_correct _ _ _ _ _ _ inFull]

theorem checkHybridRow_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : Row) (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (remaining : Option Nat) (cache : Option DirectOrderReplay.PowerTable)
    (sound : DirectOrderReplay.CacheSound poly.modulus cache) (result : HybridRowReview)
    (ok : checkHybridRow poly chains row remaining cache = .ok result)
    (slot : Nat) (edge : Edge) (atSlot : row.edges[slot]? = some edge) :
    let actual := (DirectOrderReplay.replayRow poly chains row.counts (row.edges.map Edge.chain)).1[slot]?.getD 0
    edge.lower ≤ actual ∧ actual ≤ edge.upper := by
  have nonempty : row.edges.isEmpty = false := by cases h : row.edges <;> simp_all
  have mapped : (row.edges.map Edge.chain)[slot]? = some edge.chain := by simp [atSlot]
  let state := stateBounds poly chains row.counts
  let residual := residualEdges state row
  let weights := (DirectOrderReplay.replayRow poly chains row.counts (residual.map Edge.chain) cache).1
  by_cases structural : containsInterval edge.interval (state.interval edge.chain) = true
  · exact StructuralCertificateBounds.review_edge_sound poly chains row.counts (row.edges.map Edge.chain)
      slot edge.chain mapped field edge.interval structural
  · have inResidual : edge ∈ residual := by
      refine List.mem_filter.mpr ⟨List.mem_of_getElem? atSlot, ?_⟩
      simp [needsReplay, structural]
    obtain ⟨idx, atIdx⟩ := List.mem_iff_getElem?.mp inResidual
    have inSubset : (residual.map Edge.chain)[idx]? = some edge.chain := by simp [atIdx]
    have tagged : (edge, idx) ∈ residual.zipIdx := by
      apply List.mem_of_getElem? (i := idx)
      simp [List.getElem?_zipIdx, atIdx]
    have noFailure :
        residual.zipIdx.find? (fun entry => !replayAccepts entry.1 weights.toArray[entry.2]?) = none := by
      cases found : residual.zipIdx.find? (fun entry => !replayAccepts entry.1 weights.toArray[entry.2]?) with
      | none => rfl
      | some hit =>
        cases hit
        simp [weights, residual, state] at found
        simp only [checkHybridRow, nonempty, Bool.false_eq_true, ↓reduceIte] at ok
        split at ok
        · contradiction
        · simp [found] at ok
    have accepted := List.find?_eq_none.mp noFailure (edge, idx) tagged
    change ¬(!replayAccepts edge weights.toArray[idx]?) = true at accepted
    have exactWeight := replay_subset_weight poly chains row.counts (row.edges.map Edge.chain)
      (residual.map Edge.chain) slot idx edge.chain mapped inSubset cache sound
    change weights[idx]?.getD 0 = _ at exactWeight
    rw [← exactWeight]
    cases actual : weights[idx]? with
    | none => simp [actual, replayAccepts] at accepted
    | some w => simpa [actual, replayAccepts, containsInterval, Edge.interval] using accepted

private def recordHybridRow (termsPerState : Nat) (row : Row) (evidence : HybridRowReview)
    (review : HybridReview) : HybridReview :=
  let summary := { review with
    structuralStates := review.structuralStates + if row.edges.isEmpty then 0 else 1
    structuralEdges := review.structuralEdges + evidence.structuralEdges
    structuralTermVisits := review.structuralTermVisits + if row.edges.isEmpty then 0 else termsPerState
    peakBuckets := max review.peakBuckets evidence.peakBuckets
    work := review.work.add evidence.work }
  match evidence.replay with
  | none => summary
  | some replay => { summary with
      replayedEdges := summary.replayedEdges + replay.chains.length
      replayedRows := summary.replayedRows.push replay }

private theorem recordHybridRow_power (termsPerState : Nat) (row : Row) (evidence : HybridRowReview)
    (review : HybridReview) :
    (recordHybridRow termsPerState row evidence review).work.powerEvaluations =
      review.work.powerEvaluations + evidence.work.powerEvaluations := by
  cases stored : evidence.replay <;> simp [recordHybridRow, stored, DirectOrderReplay.Work.add]

private def verifyHybridRows (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (termsPerState : Nat) (budget : Option Nat) (cache : Option DirectOrderReplay.PowerTable) :
    List Row → HybridReview → Except String HybridReview
  | [], review => .ok review
  | row :: rest, review => do
    let remaining := budget.map (· - review.work.powerEvaluations)
    let evidence ← checkHybridRow poly chains row remaining cache
    verifyHybridRows poly chains termsPerState budget cache rest (recordHybridRow termsPerState row evidence review)

private theorem verifyHybridRows_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (termsPerState : Nat) (budget : Option Nat) (cache : Option DirectOrderReplay.PowerTable)
    (sound : DirectOrderReplay.CacheSound poly.modulus cache) (rows : List Row) (prior result : HybridReview)
    (ok : verifyHybridRows poly chains termsPerState budget cache rows prior = .ok result)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (row : Row) (member : row ∈ rows) (slot : Nat) (edge : Edge)
    (atSlot : row.edges[slot]? = some edge) :
    let actual := (DirectOrderReplay.replayRow poly chains row.counts (row.edges.map Edge.chain)).1[slot]?.getD 0
    edge.lower ≤ actual ∧ actual ≤ edge.upper := by
  induction rows generalizing prior with
  | nil => simp at member
  | cons first rest ih =>
    simp only [verifyHybridRows, bind, Except.bind] at ok
    cases firstResult : checkHybridRow poly chains first (budget.map (· - prior.work.powerEvaluations)) cache with
    | error msg => simp [firstResult] at ok
    | ok evidence =>
      simp only [firstResult] at ok
      rcases List.mem_cons.mp member with rfl | inRest
      · exact checkHybridRow_sound poly chains row field _ cache sound evidence firstResult slot edge atSlot
      · exact ih _ ok inRest

private theorem verifyHybridRows_records_sound (poly : DirectOrderReplay.Polynomial)
    (chains : List (List Nat)) (termsPerState : Nat) (budget : Option Nat)
    (cache : Option DirectOrderReplay.PowerTable) (sound : DirectOrderReplay.CacheSound poly.modulus cache)
    (rows : List Row) (prior result : HybridReview)
    (accepted : verifyHybridRows poly chains termsPerState budget cache rows prior = .ok result)
    (known : ∀ replay ∈ prior.replayedRows.toList, ExactReplay poly chains replay) :
    ∀ replay ∈ result.replayedRows.toList, ExactReplay poly chains replay := by
  induction rows generalizing prior with
  | nil => cases accepted; exact known
  | cons row rest ih =>
    simp only [verifyHybridRows, bind, Except.bind] at accepted
    cases first : checkHybridRow poly chains row (budget.map (· - prior.work.powerEvaluations)) cache with
    | error message => simp [first] at accepted
    | ok evidence =>
      simp only [first] at accepted
      apply ih _ accepted
      intro replay present
      cases recorded : evidence.replay with
      | none => exact known replay (by simpa [recordHybridRow, recorded] using present)
      | some measured =>
        simp only [recordHybridRow, recorded, Array.push_toList, List.mem_append,
          List.mem_singleton] at present
        rcases present with old | rfl
        · exact known replay old
        · exact checkHybridRow_record_sound poly chains row _ cache sound evidence first replay recorded

private theorem verifyHybridRows_budget (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (termsPerState limit : Nat) (cache : Option DirectOrderReplay.PowerTable)
    (rows : List Row) (prior result : HybridReview)
    (initial : prior.work.powerEvaluations ≤ limit)
    (ok : verifyHybridRows poly chains termsPerState (some limit) cache rows prior = .ok result) :
    result.work.powerEvaluations ≤ limit := by
  induction rows generalizing prior with
  | nil => cases ok; exact initial
  | cons first rest ih =>
    simp only [verifyHybridRows, bind, Except.bind] at ok
    dsimp only [Option.map] at ok
    cases firstResult : checkHybridRow poly chains first (some (limit - prior.work.powerEvaluations)) cache with
    | error msg => simp [firstResult] at ok
    | ok evidence =>
      simp only [firstResult] at ok
      apply ih _ _ ok
      rw [recordHybridRow_power]
      have spent := checkHybridRow_power_le poly chains first _ cache evidence firstResult
      omega

private theorem verifyHybridRows_cost (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (termsPerState : Nat) (budget : Option Nat) (cache : Option DirectOrderReplay.PowerTable)
    (rows : List Row) (prior result : HybridReview)
    (ok : verifyHybridRows poly chains termsPerState budget cache rows prior = .ok result) :
    result.work.powerEvaluations = prior.work.powerEvaluations +
      CanonicalRankMarginals.sumMap (fun row =>
        (DirectOrderReplay.replayRow poly chains row.counts (plannedReplayChains poly chains row)
          cache).2.powerEvaluations) rows := by
  induction rows generalizing prior with
  | nil => cases ok; simp
  | cons row rest ih =>
    simp only [verifyHybridRows, bind, Except.bind] at ok
    cases first : checkHybridRow poly chains row (budget.map (· - prior.work.powerEvaluations)) cache with
    | error message => simp [first] at ok
    | ok evidence =>
      simp only [first] at ok
      rw [ih _ ok, recordHybridRow_power, checkHybridRow_cost poly chains row _ cache evidence first]
      simp [Nat.add_assoc]

private def hybridPowerPlan (wire : Wire) (poly : DirectOrderReplay.Polynomial)
    (powerLimit : Option Nat) (ranked : Bool) : Option CachedReplayBudget.PowerPlan :=
  powerLimit.map fun capacity =>
    if ranked then rankedHybridPlan poly wire.chains wire.rows capacity
    else CachedReplayBudget.planPowers poly (powerAxes wire.chains) capacity

private def prepareHybridCache (modulus : Nat) (budget : Option Nat)
    (plan : Option CachedReplayBudget.PowerPlan) : Except String (Option DirectOrderReplay.PowerTable × Nat) :=
  let preload := (plan.map Std.HashMap.size).getD 0
  if budget.any (fun limit => limit < preload) then
    .error s!"hybrid power budget exhausted during cache preload: requires {preload}, remaining {budget.getD 0}"
  else
    .ok (plan.map (CachedReplayBudget.materialize modulus), preload)

private theorem preparedCache_sound (modulus : Nat) (budget : Option Nat)
    (plan : Option CachedReplayBudget.PowerPlan) (cache : Option DirectOrderReplay.PowerTable) (preload : Nat)
    (ready : prepareHybridCache modulus budget plan = .ok (cache, preload)) :
    DirectOrderReplay.CacheSound modulus cache := by
  dsimp only [prepareHybridCache] at ready
  split at ready
  · contradiction
  · cases ready
    cases plan <;> simp [DirectOrderReplay.CacheSound, CachedReplayBudget.materialize_sound]

private theorem preparedCache_budget (modulus limit : Nat)
    (plan : Option CachedReplayBudget.PowerPlan) (cache : Option DirectOrderReplay.PowerTable) (preload : Nat)
    (ready : prepareHybridCache modulus (some limit) plan = .ok (cache, preload)) :
    preload ≤ limit := by
  unfold prepareHybridCache at ready
  simp only [Option.any_some, decide_eq_true_eq] at ready
  split at ready
  · contradiction
  · rename_i fits
    cases ready
    exact Nat.le_of_not_gt fits

private def verifyHybridPlan (wire : Wire) (poly : DirectOrderReplay.Polynomial)
    (budget : Option Nat) (plan : Option CachedReplayBudget.PowerPlan) : Except String HybridReview := do
  let (cache, preload) ← prepareHybridCache poly.modulus budget plan
  let termsPerState := if poly.domains.any (·.isEmpty) then 0 else poly.terms.length
  let initial : HybridReview := {
    lower := wire.lower
    upper := wire.upper
    modulus := poly.modulus
    work := {powerEvaluations := preload, maxPowerEntries := preload} }
  verifyHybridRows poly wire.chains termsPerState budget cache wire.rows initial

private def withCheckedGraphInput (wire : Wire) (input : DirectOrderReplay.Input)
    (run : Graph wire.chains.length → DirectOrderReplay.Polynomial → Except String α) : Except String α := do
  let graph ← decode wire
  checkGraph graph
  let poly ← DirectOrderReplay.prepare input wire.chains
  run graph poly

private def withCheckedInput (wire : Wire) (input : DirectOrderReplay.Input)
    (run : DirectOrderReplay.Polynomial → Except String α) : Except String α :=
  withCheckedGraphInput wire input fun _ poly => run poly

private theorem withCheckedInput_accepted (wire : Wire) (input : DirectOrderReplay.Input)
    (poly : DirectOrderReplay.Polynomial) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (run : DirectOrderReplay.Polynomial → Except String α) (result : α)
    (accepted : withCheckedInput wire input run = .ok result) : run poly = .ok result := by
  cases decoded : decode wire with
  | error message => simp [withCheckedInput, withCheckedGraphInput, decoded, bind, Except.bind] at accepted
  | ok graph =>
    cases verified : checkGraph graph with
    | error message => simp [withCheckedInput, withCheckedGraphInput, decoded, verified, bind, Except.bind] at accepted
    | ok _ => simpa [withCheckedInput, withCheckedGraphInput, decoded, verified, prepared, bind, Except.bind] using accepted

def checkHybridInput (wire : Wire) (input : DirectOrderReplay.Input)
    (budget : Option Nat := none) (powerLimit : Option Nat := none) (ranked : Bool := false) :
    Except String HybridReview :=
  withCheckedInput wire input fun poly =>
    verifyHybridPlan wire poly budget (hybridPowerPlan wire poly powerLimit ranked)

private theorem verifyHybridPlan_sound (wire : Wire) (poly : DirectOrderReplay.Polynomial)
    (budget : Option Nat) (plan : Option CachedReplayBudget.PowerPlan)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (review : HybridReview) (accepted : verifyHybridPlan wire poly budget plan = .ok review)
    (row : Row) (member : row ∈ wire.rows) (slot : Nat) (edge : Edge)
    (atSlot : row.edges[slot]? = some edge) :
    let actual := (DirectOrderReplay.replayRow poly wire.chains row.counts (row.edges.map Edge.chain)).1[slot]?.getD 0
    edge.lower ≤ actual ∧ actual ≤ edge.upper := by
  cases ready : prepareHybridCache poly.modulus budget plan with
  | error msg => simp [verifyHybridPlan, ready, bind, Except.bind] at accepted
  | ok selected =>
    obtain ⟨cache, preload⟩ := selected
    simp only [verifyHybridPlan, ready, bind, Except.bind] at accepted
    exact verifyHybridRows_sound poly wire.chains _ budget cache
      (preparedCache_sound poly.modulus budget plan cache preload ready)
      wire.rows _ review accepted field row member slot edge atSlot

private theorem verifyHybridPlan_records_sound (wire : Wire) (poly : DirectOrderReplay.Polynomial)
    (budget : Option Nat) (plan : Option CachedReplayBudget.PowerPlan) (review : HybridReview)
    (accepted : verifyHybridPlan wire poly budget plan = .ok review) :
    ∀ replay ∈ review.replayedRows.toList, ExactReplay poly wire.chains replay := by
  cases ready : prepareHybridCache poly.modulus budget plan with
  | error msg => simp [verifyHybridPlan, ready, bind, Except.bind] at accepted
  | ok selected =>
    obtain ⟨cache, preload⟩ := selected
    simp only [verifyHybridPlan, ready, bind, Except.bind] at accepted
    exact verifyHybridRows_records_sound poly wire.chains _ budget cache
      (preparedCache_sound poly.modulus budget plan cache preload ready) wire.rows _ review accepted
      (by simp)

private theorem verifyHybridPlan_budget (wire : Wire) (poly : DirectOrderReplay.Polynomial)
    (limit : Nat) (plan : Option CachedReplayBudget.PowerPlan) (review : HybridReview)
    (accepted : verifyHybridPlan wire poly (some limit) plan = .ok review) :
    review.work.powerEvaluations ≤ limit := by
  cases ready : prepareHybridCache poly.modulus (some limit) plan with
  | error msg => simp [verifyHybridPlan, ready, bind, Except.bind] at accepted
  | ok selected =>
    obtain ⟨cache, preload⟩ := selected
    simp only [verifyHybridPlan, ready, bind, Except.bind] at accepted
    refine verifyHybridRows_budget poly wire.chains _ limit cache wire.rows _ review ?_ accepted
    exact preparedCache_budget poly.modulus limit plan cache preload ready

theorem checkHybridInput_sound (wire : Wire) (input : DirectOrderReplay.Input) (budget powerLimit : Option Nat) (ranked : Bool)
    (poly : DirectOrderReplay.Polynomial) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (review : HybridReview) (accepted : checkHybridInput wire input budget powerLimit ranked = .ok review)
    (row : Row) (member : row ∈ wire.rows) (slot : Nat) (edge : Edge)
    (atSlot : row.edges[slot]? = some edge) :
    let actual := (DirectOrderReplay.replayRow poly wire.chains row.counts (row.edges.map Edge.chain)).1[slot]?.getD 0
    edge.lower ≤ actual ∧ actual ≤ edge.upper :=
  verifyHybridPlan_sound wire poly budget _ field review
    (withCheckedInput_accepted wire input poly prepared _ review accepted) row member slot edge atSlot

theorem checkHybridInput_budget (wire : Wire) (input : DirectOrderReplay.Input) (limit : Nat)
    (powerLimit : Option Nat) (ranked : Bool) (review : HybridReview)
    (accepted : checkHybridInput wire input (some limit) powerLimit ranked = .ok review) :
    review.work.powerEvaluations ≤ limit := by
  cases prepared : DirectOrderReplay.prepare input wire.chains with
  | ok poly =>
    exact verifyHybridPlan_budget wire poly limit _ review
      (withCheckedInput_accepted wire input poly prepared _ review accepted)
  | error message =>
    cases decoded : decode wire with
    | error msg => simp [checkHybridInput, withCheckedInput, withCheckedGraphInput, decoded, bind, Except.bind] at accepted
    | ok graph =>
      cases verified : checkGraph graph <;>
        simp [checkHybridInput, withCheckedInput, withCheckedGraphInput, decoded, verified, prepared, bind, Except.bind] at accepted

structure HybridPreflight where
  capacityLimit : Nat
  powerBudget : Nat
  frontier : List Nat
  minimumPowers : Nat
  selectedCapacity : Option Nat
  selectedPowers : Option Nat
  deriving Lean.ToJson

private def preflightReport (curve : CacheBudgetFrontier.Frontier) (budget capacity : Nat) :
    HybridPreflight :=
  let selected := curve.select budget
  ⟨capacity, budget, curve.powers, curve.minimumPowers, selected,
    selected.bind fun entries => curve.powers[entries]?⟩

def checkHybridPreflight (wire : Wire) (input : DirectOrderReplay.Input)
    (budget capacity : Nat) : Except String HybridPreflight :=
  withCheckedInput wire input fun poly =>
    .ok (preflightReport (hybridFrontier poly wire.chains wire.rows capacity) budget capacity)

private def verifyAutomaticHybrid (wire : Wire) (poly : DirectOrderReplay.Polynomial)
    (budget capacity : Nat) : Except String HybridReview :=
  let curve := hybridFrontier poly wire.chains wire.rows capacity
  curve.withPlan budget fun plan => verifyHybridPlan wire poly (some budget) (some plan)

def checkAutomaticHybrid (wire : Wire) (input : DirectOrderReplay.Input)
    (budget capacity : Nat) : Except String HybridReview :=
  withCheckedInput wire input fun poly => verifyAutomaticHybrid wire poly budget capacity

theorem checkAutomaticHybrid_rejected (wire : Wire) (input : DirectOrderReplay.Input)
    (poly : DirectOrderReplay.Polynomial) (graph : Graph wire.chains.length)
    (decoded : decode wire = .ok graph) (verified : checkGraph graph = .ok ())
    (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (budget capacity : Nat)
    (rejected : (hybridFrontier poly wire.chains wire.rows capacity).select budget = none) :
    checkAutomaticHybrid wire input budget capacity = .error
      s!"hybrid power budget infeasible: minimum {(hybridFrontier poly wire.chains wire.rows capacity).minimumPowers}, budget {budget}" := by
  simp [checkAutomaticHybrid, withCheckedInput, withCheckedGraphInput, decoded, verified, prepared, bind, Except.bind,
    verifyAutomaticHybrid, CacheBudgetFrontier.noPlan_noRun _ _ _ rejected]

private theorem verifyAutomaticHybrid_sound (wire : Wire) (poly : DirectOrderReplay.Polynomial)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (budget capacity : Nat)
    (review : HybridReview) (ok : verifyAutomaticHybrid wire poly budget capacity = .ok review)
    (row : Row) (member : row ∈ wire.rows) (slot : Nat) (edge : Edge)
    (atSlot : row.edges[slot]? = some edge) :
    let actual := (DirectOrderReplay.replayRow poly wire.chains row.counts (row.edges.map Edge.chain)).1[slot]?.getD 0
    edge.lower ≤ actual ∧ actual ≤ edge.upper := by
  let curve := hybridFrontier poly wire.chains wire.rows capacity
  cases selected : curve.select budget with
  | none => simp [verifyAutomaticHybrid, curve, CacheBudgetFrontier.Frontier.withPlan, selected] at ok
  | some entries =>
    apply verifyHybridPlan_sound wire poly (some budget) (some (curve.plan entries)) field review _ row member slot edge atSlot
    simpa [verifyAutomaticHybrid, curve, CacheBudgetFrontier.Frontier.withPlan, selected] using ok

theorem checkAutomaticHybrid_sound (wire : Wire) (input : DirectOrderReplay.Input)
    (poly : DirectOrderReplay.Polynomial) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (budget capacity : Nat)
    (review : HybridReview) (accepted : checkAutomaticHybrid wire input budget capacity = .ok review)
    (row : Row) (member : row ∈ wire.rows) (slot : Nat) (edge : Edge)
    (atSlot : row.edges[slot]? = some edge) :
    let actual := (DirectOrderReplay.replayRow poly wire.chains row.counts (row.edges.map Edge.chain)).1[slot]?.getD 0
    edge.lower ≤ actual ∧ actual ≤ edge.upper :=
  verifyAutomaticHybrid_sound wire poly field budget capacity review
    (withCheckedInput_accepted wire input poly prepared _ review accepted) row member slot edge atSlot

theorem checkAutomaticHybrid_cost (wire : Wire) (input : DirectOrderReplay.Input)
    (poly : DirectOrderReplay.Polynomial) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (budget capacity entries : Nat)
    (selected : (hybridFrontier poly wire.chains wire.rows capacity).select budget = some entries)
    (review : HybridReview) (accepted : checkAutomaticHybrid wire input budget capacity = .ok review) :
    let curve := hybridFrontier poly wire.chains wire.rows capacity
    curve.powers[entries]? = some review.work.powerEvaluations ∧ review.work.powerEvaluations ≤ budget := by
  let bins := hybridLookupBins poly wire.chains wire.rows
  let curve := hybridFrontier poly wire.chains wire.rows capacity
  let plan := curve.plan entries
  let table := CachedReplayBudget.materialize poly.modulus plan
  have within := CacheBudgetFrontier.selection_fits bins capacity budget entries selected
  have allowed := Nat.le_trans within.1 (CacheBudgetFrontier.frontier_bound bins capacity)
  have exactCost := hybridFrontier_at poly wire.chains wire.rows capacity entries allowed
  change curve.powers[min entries curve.ranked.length]? = some (hybridPowerCost poly wire.chains wire.rows table) at exactCost
  have below : entries ≤ curve.ranked.length := within.1
  rw [Nat.min_eq_left below] at exactCost
  have fits : hybridPowerCost poly wire.chains wire.rows table ≤ budget := by
    rw [hybridPowerCost, ← hybridLookupBins_cost]
    change table.size + CachedReplayBudget.scoreBins (CachedReplayBudget.missKey table) bins ≤ budget
    rw [show table = CachedReplayBudget.materialize poly.modulus (RankedPowerCache.plan (RankedPowerCache.profile bins) entries)
      from congrArg (CachedReplayBudget.materialize poly.modulus) (CacheBudgetFrontier.frontierPlan_eq bins capacity entries allowed),
      RankedPowerCache.materializedCost_eq]
    exact within.2
  have preload : plan.size ≤ budget := by
    rw [← CachedReplayBudget.materialize_size poly.modulus plan]
    exact Nat.le_trans (Nat.le_add_right _ _) fits
  have ready : prepareHybridCache poly.modulus (some budget) (some plan) = .ok (some table, plan.size) := by
    simp [prepareHybridCache, Nat.not_lt_of_ge preload, table]
  have ok := withCheckedInput_accepted wire input poly prepared _ review accepted
  have checked : verifyHybridPlan wire poly (some budget) (some plan) = .ok review := by
    simpa [checkAutomaticHybrid, verifyAutomaticHybrid, curve, plan, CacheBudgetFrontier.Frontier.withPlan, selected] using ok
  simp only [verifyHybridPlan, ready, bind, Except.bind] at checked
  have measured := verifyHybridRows_cost poly wire.chains _ (some budget) (some table) wire.rows _ review checked
  change review.work.powerEvaluations = plan.size + _ at measured
  rw [← CachedReplayBudget.materialize_size poly.modulus plan] at measured
  change review.work.powerEvaluations = hybridPowerCost poly wire.chains wire.rows table at measured
  exact ⟨measured ▸ exactCost, measured ▸ fits⟩

private abbrev WitnessKeys := Std.HashSet (List Nat × Nat)

private def witnessKeys (g : Graph m) : WitnessKeys :=
  Std.HashSet.ofList ((witnessSteps start g.witness).map fun (source, chain) => (List.ofFn source, chain.val))

private theorem witnessKey_present (g : Graph m) (s : State m) (j : Fin m)
    (present : (s, j) ∈ witnessSteps start g.witness) :
    (witnessKeys g).contains (List.ofFn s, j.val) = true := by
  unfold witnessKeys
  rw [Std.HashSet.contains_ofList, List.contains_iff_mem]
  exact List.mem_map.mpr ⟨(s, j), present, rfl⟩

private def witnessCeiling (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (counts : List Nat) : Nat → Nat :=
  if poly.domains.any (·.isEmpty) then fun _ => 0
  else
    let visits := (CanonicalVisitCounts.replaySlices poly chains counts).map StructuralCertificateBounds.sliceVisits
    fun edge => StructuralCertificateBounds.childVisits visits edge * poly.terms.length

private theorem distinct_length_le {α : Type} [DecidableEq α] (items : List α) :
    (DirectOrderReplay.distinct items).length ≤ items.length := by
  induction items with
  | nil => simp [DirectOrderReplay.distinct]
  | cons head tail ih =>
    by_cases seen : head ∈ DirectOrderReplay.distinct tail <;>
      simp [DirectOrderReplay.distinct, seen] <;> omega

theorem witnessCeiling_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (counts : List Nat) (edge : Nat) :
    ((stateBounds poly chains counts).interval edge).2 ≤ witnessCeiling poly chains counts edge := by
  by_cases empty : poly.domains.any (·.isEmpty) = true
  · simp [witnessCeiling, stateBounds, StateBounds.interval, empty]
  · have total := distinct_length_le
      ((StructuralEdgeBounds.replayTerms poly chains counts).map DirectOrderReplay.PreparedTerm.bucket)
    simp only [List.length_map, StructuralEdgeBounds.replayTerms, DirectOrderReplay.projectTerms] at total
    simp only [witnessCeiling, stateBounds, StateBounds.interval, empty, ↓reduceIte,
      StructuralCertificateBounds.classifyReplay_correct, StructuralCertificateBounds.counts_correct]
    apply Nat.mul_le_mul_left
    simpa only [StructuralEdgeBounds.projectedBuckets, StructuralEdgeBounds.replayTerms,
      DirectOrderReplay.projectTerms, List.length_map] using total

private def witnessObligation (g : Graph m) (keys : WitnessKeys) (ceiling : Nat → Nat)
    (s : State m) (j : Fin m) : Edge :=
  ⟨j.val, g.table s - g.table (advance s j),
    if keys.contains (List.ofFn s, j.val) then g.upper s j else ceiling j.val⟩

private def witnessRow (g : Graph m) (keys : WitnessKeys) (poly : DirectOrderReplay.Polynomial)
    (chains : List (List Nat)) (s : State m) : Row :=
  let counts := List.ofFn s
  let choices := (List.finRange m).filter fun j => s j < (g.chains j).length
  let edges := if choices.isEmpty then [] else
    let ceiling := witnessCeiling poly chains counts
    choices.map (witnessObligation g keys ceiling s)
  ⟨counts, g.table s, edges⟩

/-- Use the structural ceiling where there is no individual upper obligation. -/
private def obligationWire (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (keys : WitnessKeys) : Wire :=
  { wire with rows := (states wire.chains.length (finish g.chains)).map (witnessRow g keys poly wire.chains) }

private def witnessWire (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) : Wire :=
  obligationWire wire g poly (witnessKeys g)

structure WitnessReview where
  evidenceScope : String := "global-order-interval"
  review : HybridReview
  deriving Lean.ToJson

private def verifyObligations (obligations : Wire) (poly : DirectOrderReplay.Polynomial)
    (limits : Option (Nat × Nat)) : Except String HybridReview :=
  match limits with
  | none => verifyHybridPlan obligations poly none none
  | some (budget, capacity) => verifyAutomaticHybrid obligations poly budget capacity

private def verifyWitness (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (limits : Option (Nat × Nat)) : Except String HybridReview :=
  verifyObligations (witnessWire wire g poly) poly limits

def checkWitnessInput (wire : Wire) (input : DirectOrderReplay.Input)
    (limits : Option (Nat × Nat) := none) : Except String WitnessReview :=
  withCheckedGraphInput wire input fun g poly => do
    let review ← verifyWitness wire g poly limits
    return {review}

def checkWitnessPreflight (wire : Wire) (input : DirectOrderReplay.Input)
    (budget capacity : Nat) : Except String HybridPreflight :=
  withCheckedGraphInput wire input fun g poly =>
    let obligations := witnessWire wire g poly
    .ok (preflightReport (hybridFrontier poly obligations.chains obligations.rows capacity) budget capacity)

private theorem verifyObligation_slot (obligations : Wire)
    (poly : DirectOrderReplay.Polynomial) (limits : Option (Nat × Nat))
    (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (review : HybridReview) (accepted : verifyObligations obligations poly limits = .ok review)
    (row : Row) (member : row ∈ obligations.rows) (slot : Nat) (edge : Edge)
    (atSlot : row.edges[slot]? = some edge) :
    let actual := DirectOrderReplay.canonicalEdgeWork poly obligations.chains row.counts edge.chain
    edge.lower ≤ actual ∧ actual ≤ edge.upper := by
  have mapped : (row.edges.map Edge.chain)[slot]? = some edge.chain := by simp [atSlot]
  rw [← DirectOrderReplay.replayRow_correct poly obligations.chains row.counts _ slot edge.chain mapped]
  cases limits with
  | none =>
    exact verifyHybridPlan_sound obligations poly none none field review accepted row member slot edge atSlot
  | some pair =>
    obtain ⟨budget, capacity⟩ := pair
    exact verifyAutomaticHybrid_sound obligations poly field budget capacity review accepted row member slot edge atSlot

private theorem verifyObligation_edge (wire : Wire) (g : Graph wire.chains.length) (keys : WitnessKeys)
    (poly : DirectOrderReplay.Polynomial) (limits : Option (Nat × Nat))
    (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (review : HybridReview) (accepted : verifyObligations (obligationWire wire g poly keys) poly limits = .ok review)
    (s : State wire.chains.length) (j : Fin wire.chains.length)
    (inside : InRange g.chains s) (legal : s j < (g.chains j).length) :
    let obligation := witnessObligation g keys (witnessCeiling poly wire.chains (List.ofFn s)) s j
    let actual := DirectOrderReplay.canonicalEdgeWork poly wire.chains (List.ofFn s) j.val
    obligation.lower ≤ actual ∧ actual ≤ obligation.upper := by
  let row := witnessRow g keys poly wire.chains s
  let edge := witnessObligation g keys (witnessCeiling poly wire.chains (List.ofFn s)) s j
  have rowMember : row ∈ (obligationWire wire g poly keys).rows := by
    exact List.mem_map.mpr ⟨s, states_complete _ _ s inside, rfl⟩
  let choices := (List.finRange wire.chains.length).filter fun k => s k < (g.chains k).length
  have chosen : j ∈ choices := List.mem_filter.mpr ⟨mem_finRange j, decide_eq_true legal⟩
  have active : choices.isEmpty = false := by
    cases h : choices with
    | nil => simp [h] at chosen
    | cons => rfl
  have edgeMember : edge ∈ row.edges := by
    change edge ∈ (if choices.isEmpty then [] else
      choices.map (witnessObligation g keys (witnessCeiling poly wire.chains (List.ofFn s)) s))
    simp only [active, Bool.false_eq_true, ↓reduceIte]
    exact List.mem_map.mpr ⟨j, chosen, rfl⟩
  obtain ⟨slot, atSlot⟩ := List.mem_iff_getElem?.mp edgeMember
  exact verifyObligation_slot (obligationWire wire g poly keys) poly limits field review accepted row rowMember slot edge atSlot

theorem checkWitnessInput_sound (wire : Wire) (input : DirectOrderReplay.Input) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (decoded : decode wire = .ok g)
    (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (limits : Option (Nat × Nat)) (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (result : WitnessReview) (accepted : checkWitnessInput wire input limits = .ok result) :
    let actual (s : State wire.chains.length) (j : Fin wire.chains.length) :=
      DirectOrderReplay.canonicalEdgeWork poly wire.chains (List.ofFn s) j.val
    (∀ order, Path g.chains start order → g.lowerClaim ≤ cost actual start order) ∧
      Path g.chains start g.witness ∧ cost actual start g.witness ≤ g.upperClaim := by
  cases checked : checkGraph g with
  | error message => simp [checkWitnessInput, withCheckedGraphInput, decoded, checked, bind, Except.bind] at accepted
  | ok unitValue =>
    have ok : checkGraph g = .ok () := by cases unitValue; exact checked
    have rows : verifyWitness wire g poly limits = .ok result.review := by
      cases verified : verifyWitness wire g poly limits with
      | error message =>
        simp [checkWitnessInput, withCheckedGraphInput, decoded, checked, prepared, verified, bind, Except.bind, pure, Except.pure] at accepted
      | ok review =>
        have wrapped : {review := review : WitnessReview} = result := by
          simpa [checkWitnessInput, withCheckedGraphInput, decoded, checked, prepared, verified, bind, Except.bind, pure, Except.pure]
            using accepted
        rw [← wrapped]
    apply checkGraph_witness_sound g ok
    · intro s j inside legal
      exact (verifyObligation_edge wire g (witnessKeys g) poly limits field result.review rows s j inside legal).1
    · intro s j present
      obtain ⟨inside, legal⟩ := witnessSteps_legal g start g.witness (checkedWitness g ok) s j present
      have high := (verifyObligation_edge wire g (witnessKeys g) poly limits field result.review rows s j inside legal).2
      simpa [witnessObligation, witnessKey_present g s j present] using high

theorem checkWitnessInput_exact (wire : Wire) (input : DirectOrderReplay.Input) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (decoded : decode wire = .ok g)
    (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (limits : Option (Nat × Nat)) (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (result : WitnessReview) (accepted : checkWitnessInput wire input limits = .ok result)
    (matching : g.lowerClaim = g.upperClaim) :
    let actual (s : State wire.chains.length) (j : Fin wire.chains.length) :=
      DirectOrderReplay.canonicalEdgeWork poly wire.chains (List.ofFn s) j.val
    cost actual start g.witness = g.lowerClaim ∧
      ∀ order, Path g.chains start order → cost actual start g.witness ≤ cost actual start order :=
  exactWitness g _ matching (checkWitnessInput_sound wire input g poly decoded prepared limits field result accepted)

private def keyOfStep (step : State m × Fin m) : AggregateWitness.Key :=
  (List.ofFn step.1, step.2.val)

private def keyActual (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (key : AggregateWitness.Key) : Nat :=
  DirectOrderReplay.canonicalEdgeWork poly chains key.1 key.2

private def measureWitnessEdge (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (key : AggregateWitness.Key) : Nat × DirectOrderReplay.Work :=
  let (weights, work) := DirectOrderReplay.replayRow poly chains key.1 [key.2]
  (weights[0]?.getD 0, work)

private theorem measureWitnessEdge_exact (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (key : AggregateWitness.Key) :
    (measureWitnessEdge poly chains key).1 = keyActual poly chains key :=
  DirectOrderReplay.replayRow_correct poly chains key.1 [key.2] 0 key.2 rfl

private def recordedChainWeight (row : HybridReplayRow) (chain : Nat) : Option Nat := do
  let slot ← row.chains.findIdx? (· == chain)
  row.weights[slot]?

private theorem recordedChainWeight_exact (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (row : HybridReplayRow) (sound : ExactReplay poly chains row) (chain weight : Nat)
    (found : recordedChainWeight row chain = some weight) :
    weight = keyActual poly chains (row.counts, chain) := by
  cases indexed : row.chains.findIdx? (· == chain) with
  | none => simp [recordedChainWeight, indexed] at found
  | some slot =>
    obtain ⟨inside, equal, _⟩ := List.findIdx?_eq_some_iff_getElem.mp indexed
    have chosen : row.chains[slot]? = some chain := by
      rw [List.getElem?_eq_getElem inside, beq_iff_eq.mp equal]
    have observed : row.weights[slot]? = some weight := by
      simpa [recordedChainWeight, indexed] using found
    exact sound slot chain weight chosen observed

private def recordedWeight (rows : List HybridReplayRow) (key : AggregateWitness.Key) : Option Nat := do
  let row ← rows.find? (fun row => row.counts == key.1)
  recordedChainWeight row key.2

private theorem recordedWeight_exact (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List HybridReplayRow) (sound : ∀ row ∈ rows, ExactReplay poly chains row)
    (key : AggregateWitness.Key) (weight : Nat) (found : recordedWeight rows key = some weight) :
    weight = keyActual poly chains key := by
  cases selected : rows.find? (fun row => row.counts == key.1) with
  | none => simp [recordedWeight, selected] at found
  | some row =>
    have matched := List.find?_some (p := fun row : HybridReplayRow => row.counts == key.1) selected
    have counts : row.counts = key.1 := beq_iff_eq.mp matched
    have observed : recordedChainWeight row key.2 = some weight := by
      simpa [recordedWeight, selected] using found
    simpa [keyActual, counts] using
      recordedChainWeight_exact poly chains row (sound row (List.mem_of_find?_eq_some selected)) key.2 weight observed

private theorem stateInterval_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (key : AggregateWitness.Key) :
    let interval := (stateBounds poly chains key.1).interval key.2
    interval.1 ≤ keyActual poly chains key ∧ keyActual poly chains key ≤ interval.2 := by
  let interval := (stateBounds poly chains key.1).interval key.2
  have identity : containsInterval interval interval = true := by simp [containsInterval]
  have bounds := StructuralCertificateBounds.review_edge_sound poly chains key.1 [key.2] 0 key.2
    rfl field interval identity
  dsimp only at bounds
  rw [DirectOrderReplay.replayRow_correct poly chains key.1 [key.2] 0 key.2 rfl] at bounds
  exact bounds

private def witnessEstimate (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (replays : List HybridReplayRow) (key : AggregateWitness.Key) : AggregateWitness.Estimate :=
  match recordedWeight replays key with
  | some exact => ⟨key, exact, exact⟩
  | none =>
    let (lower, upper) := (stateBounds poly chains key.1).interval key.2
    ⟨key, lower, upper⟩

private theorem witnessEstimate_key (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (rows : List HybridReplayRow) (key : AggregateWitness.Key) :
    (witnessEstimate poly chains rows key).key = key := by
  cases found : recordedWeight rows key <;> simp [witnessEstimate, found]

private theorem witnessEstimate_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (rows : List HybridReplayRow) (replays : ∀ row ∈ rows, ExactReplay poly chains row)
    (key : AggregateWitness.Key) :
    let entry := witnessEstimate poly chains rows key
    entry.lower ≤ keyActual poly chains entry.key ∧ keyActual poly chains entry.key ≤ entry.upper := by
  cases found : recordedWeight rows key with
  | some exact =>
    have trueWeight := recordedWeight_exact poly chains rows replays key exact found
    simp [witnessEstimate, found, trueWeight]
  | none =>
    simpa [witnessEstimate, found] using stateInterval_sound poly chains field key

private def aggregateEstimates (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (review : HybridReview) : List AggregateWitness.Estimate :=
  let replays := review.replayedRows.toList
  (witnessSteps start g.witness).map fun step => witnessEstimate poly wire.chains replays (keyOfStep step)

private theorem witness_sum (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat)) (s : State m)
    (moves : List (Move m Nat)) :
    CanonicalRankMarginals.sumMap (fun step => keyActual poly chains (keyOfStep step)) (witnessSteps s moves) =
      cost (fun t j => keyActual poly chains (List.ofFn t, j.val)) s moves := by
  induction moves generalizing s with
  | nil => rfl
  | cons step rest ih =>
    obtain ⟨j, a⟩ := step
    exact congrArg (keyActual poly chains (List.ofFn s, j.val) + ·) (ih (advance s j))

structure AggregateWitnessReview where
  evidenceScope : String := "global-order-interval"
  review : HybridReview
  initialWitnessCeiling : Nat
  witnessCeiling : Nat
  witnessRefinements : Array AggregateWitness.Measurement
  deriving Lean.ToJson

private def aggregateReport (lowerReview : HybridReview) (estimates : List AggregateWitness.Estimate)
    (result : AggregateWitness.Refinement) : AggregateWitnessReview :=
  let additional := result.measured.map fun edge => ⟨edge.counts, [edge.chain], [edge.weight]⟩
  let review := { lowerReview with
    replayedEdges := lowerReview.replayedEdges + additional.size
    replayedRows := lowerReview.replayedRows ++ additional
    work := lowerReview.work.add result.work }
  { review
    initialWitnessCeiling := AggregateWitness.estimateCeiling estimates
    witnessCeiling := result.ceiling
    witnessRefinements := result.measured }

private def verifyAggregateWitness (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) : Except String AggregateWitnessReview := do
  let lowerReview ← verifyHybridPlan (obligationWire wire g poly ∅) poly none none
  let estimates := aggregateEstimates wire g poly lowerReview
  let result ← AggregateWitness.refine g.upperClaim (measureWitnessEdge poly wire.chains) estimates
  return aggregateReport lowerReview estimates result

def checkAggregateWitnessInput (wire : Wire) (input : DirectOrderReplay.Input) :
    Except String AggregateWitnessReview :=
  withCheckedGraphInput wire input fun g poly => verifyAggregateWitness wire g poly

private theorem aggregateEstimates_sum (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (lowerReview : HybridReview) :
    CanonicalRankMarginals.sumMap (fun e => keyActual poly wire.chains e.key)
        (aggregateEstimates wire g poly lowerReview) =
      cost (fun s j => keyActual poly wire.chains (List.ofFn s, j.val)) start g.witness := by
  unfold aggregateEstimates
  rw [CanonicalRankMarginals.sumMap_map]
  simp only [witnessEstimate_key]
  exact witness_sum poly wire.chains start g.witness

theorem checkAggregateWitnessInput_sound (wire : Wire) (input : DirectOrderReplay.Input)
    (g : Graph wire.chains.length) (poly : DirectOrderReplay.Polynomial)
    (decoded : decode wire = .ok g) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (result : AggregateWitnessReview)
    (accepted : checkAggregateWitnessInput wire input = .ok result) :
    let actual (s : State wire.chains.length) (j : Fin wire.chains.length) :=
      DirectOrderReplay.canonicalEdgeWork poly wire.chains (List.ofFn s) j.val
    (∀ order, Path g.chains start order → g.lowerClaim ≤ cost actual start order) ∧
      Path g.chains start g.witness ∧ cost actual start g.witness ≤ result.witnessCeiling ∧
      result.witnessCeiling ≤ g.upperClaim := by
  cases checked : checkGraph g with
  | error message =>
    simp [checkAggregateWitnessInput, withCheckedGraphInput, decoded, checked, bind, Except.bind] at accepted
  | ok unitValue =>
    have ok : checkGraph g = .ok () := by cases unitValue; exact checked
    have verified : verifyAggregateWitness wire g poly = .ok result := by
      simpa [checkAggregateWitnessInput, withCheckedGraphInput, decoded, checked, prepared, bind, Except.bind]
        using accepted
    let obligations := obligationWire wire g poly ∅
    cases lower : verifyHybridPlan obligations poly none none with
    | error message => simp [verifyAggregateWitness, obligations, lower, bind, Except.bind] at verified
    | ok lowerReview =>
      let estimates := aggregateEstimates wire g poly lowerReview
      cases refined : AggregateWitness.refine g.upperClaim (measureWitnessEdge poly wire.chains) estimates with
      | error message =>
        simp [verifyAggregateWitness, obligations, lower, estimates, refined, bind, Except.bind] at verified
      | ok refinement =>
        have report : aggregateReport lowerReview estimates refinement = result := by
          simpa [verifyAggregateWitness, obligations, lower, estimates, refined,
            bind, Except.bind, pure, Except.pure] using verified
        have records := verifyHybridPlan_records_sound obligations poly none none lowerReview lower
        have valid : ∀ e ∈ estimates, e.lower ≤ keyActual poly wire.chains e.key ∧
            keyActual poly wire.chains e.key ≤ e.upper := by
          intro e mem
          obtain ⟨step, _, rfl⟩ := List.mem_map.mp mem
          exact witnessEstimate_sound poly wire.chains field _ records (keyOfStep step)
        have bounds := AggregateWitness.refine_accepts g.upperClaim (measureWitnessEdge poly wire.chains)
          (keyActual poly wire.chains) (measureWitnessEdge_exact poly wire.chains) estimates valid refinement refined
        rw [aggregateEstimates_sum wire g poly lowerReview] at bounds
        have witnessCeiling : result.witnessCeiling = refinement.ceiling :=
          (congrArg AggregateWitnessReview.witnessCeiling report).symm
        exact ⟨(checkGraph_total_sound g ok _ (fun s j inside legal =>
          (verifyObligation_edge wire g ∅ poly none field lowerReview lower s j inside legal).1)
            (Nat.le_trans bounds.1 bounds.2)).1,
          checkedWitness g ok, witnessCeiling.symm ▸ bounds.1, witnessCeiling.symm ▸ bounds.2⟩

theorem checkAggregateWitnessInput_rejects (wire : Wire) (input : DirectOrderReplay.Input)
    (g : Graph wire.chains.length) (poly : DirectOrderReplay.Polynomial)
    (decoded : decode wire = .ok g) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (falseUpper : g.upperClaim <
      cost (fun s j => DirectOrderReplay.canonicalEdgeWork poly wire.chains (List.ofFn s) j.val)
        start g.witness) :
    ∃ message, checkAggregateWitnessInput wire input = .error message := by
  cases result : checkAggregateWitnessInput wire input with
  | error message => exact ⟨message, rfl⟩
  | ok review =>
    have bounds := checkAggregateWitnessInput_sound wire input g poly decoded prepared field review result
    have upper := Nat.le_trans bounds.2.2.1 bounds.2.2.2
    omega

private abbrev ReplayIndex := Std.HashMap (List Nat) HybridReplayRow

private def replayIndex (replays : List HybridReplayRow) : ReplayIndex :=
  replays.foldl (fun table row => table.insert row.counts row) {}

private def IndexSound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (index : ReplayIndex) : Prop :=
  ∀ counts entry, index[counts]? = some entry → entry.counts = counts ∧ ExactReplay poly chains entry

private theorem replayIndex_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (replays : List HybridReplayRow) (safe : ∀ row ∈ replays, ExactReplay poly chains row) :
    IndexSound poly chains (replayIndex replays) := by
  have foldSound (entries : List HybridReplayRow) (table : ReplayIndex)
      (known : IndexSound poly chains table) (valid : ∀ row ∈ entries, ExactReplay poly chains row) :
      IndexSound poly chains (entries.foldl (fun acc row => acc.insert row.counts row) table) := by
    induction entries generalizing table with
    | nil => exact known
    | cons first rest ih =>
      apply ih _ _ (fun row mem => valid row (List.mem_cons_of_mem _ mem))
      intro counts row found
      by_cases same : first.counts = counts
      · have eq : first = row := by simpa [Std.HashMap.getElem?_insert, same] using found
        subst row
        exact ⟨same, valid first (by simp)⟩
      · exact known counts row (by simpa [Std.HashMap.getElem?_insert, same] using found)
  apply foldSound _ _ _ safe
  intro counts row absent
  simp at absent

/-- Read the exact replay for this state once and share its structural classification over all edges. -/
private def modeledBounds (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (index : ReplayIndex) : AdaptiveWitnessSearch.EdgeBounds m := fun s =>
  let counts := List.ofFn s
  let exact := index[counts]?
  let bounds := stateBounds poly chains counts
  fun chain =>
    match exact.bind (fun row => recordedChainWeight row chain.val) with
    | some weight => (weight, weight)
    | none => bounds.interval chain.val

private theorem modeledBounds_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (index : ReplayIndex)
    (safe : IndexSound poly chains index) (s : State m) (j : Fin m) :
    let bound := modeledBounds poly chains index s j
    let actual := keyActual poly chains (List.ofFn s, j.val)
    bound.1 ≤ actual ∧ actual ≤ bound.2 := by
  cases found : index[List.ofFn s]? with
  | none =>
    simpa [modeledBounds, found] using stateInterval_sound poly chains field (List.ofFn s, j.val)
  | some row =>
    cases value : recordedChainWeight row j.val with
    | none =>
      simpa [modeledBounds, found, value] using stateInterval_sound poly chains field (List.ofFn s, j.val)
    | some weight =>
      obtain ⟨counts, sound⟩ := safe (List.ofFn s) row found
      have actual := recordedChainWeight_exact poly chains row sound j.val weight value
      simp [modeledBounds, found, value, counts, actual]

private def modeledCeilings (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (index : ReplayIndex) : Weights m := fun s =>
  let row := modeledBounds poly chains index s
  fun j => (row j).2

private theorem modeledCeilings_sound (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (index : ReplayIndex)
    (safe : IndexSound poly chains index) (s : State m) (j : Fin m) :
    keyActual poly chains (List.ofFn s, j.val) ≤ modeledCeilings poly chains index s j :=
  (modeledBounds_sound poly chains field index safe s j).2

def replacementModel (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (review : HybridReview) : Weights m :=
  modeledCeilings poly chains (replayIndex review.replayedRows.toList)

structure ReplacementWitnessReview (m : Nat) where
  witness : List (Move m Nat)
  review : HybridReview

private def replacementReport (g : Graph m) (lowerReview : HybridReview)
    (choice : WitnessCeilingDP.Cell m Nat) : ReplacementWitnessReview m :=
  ⟨choice.order, { lowerReview with lower := g.lowerClaim, upper := choice.ceiling }⟩

private def verifyReplacementWitness (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) : Except String (ReplacementWitnessReview wire.chains.length) := do
  let lowerReview ← verifyHybridPlan (obligationWire wire g poly ∅) poly none none
  let modeled := replacementModel poly wire.chains lowerReview
  return replacementReport g lowerReview (WitnessCeilingDP.solve g.chains modeled)

def checkReplacementWitnessInput (wire : Wire) (input : DirectOrderReplay.Input) :
    Except String (ReplacementWitnessReview wire.chains.length) :=
  withCheckedGraphInput wire input fun g poly => verifyReplacementWitness wire g poly

theorem checkReplacementWitnessInput_sound (wire : Wire) (input : DirectOrderReplay.Input)
    (g : Graph wire.chains.length) (poly : DirectOrderReplay.Polynomial)
    (decoded : decode wire = .ok g) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (result : ReplacementWitnessReview wire.chains.length)
    (accepted : checkReplacementWitnessInput wire input = .ok result) :
    let actual (s : State wire.chains.length) (j : Fin wire.chains.length) :=
      DirectOrderReplay.canonicalEdgeWork poly wire.chains (List.ofFn s) j.val
    let model := replacementModel poly wire.chains result.review
    WitnessCeilingDP.Optimal g.chains model start ⟨result.review.upper, result.witness⟩ ∧
      (∀ order, Path g.chains start order → result.review.lower ≤ cost actual start order) ∧
      cost actual start result.witness ≤ result.review.upper := by
  cases checked : checkGraph g with
  | error message =>
    simp [checkReplacementWitnessInput, withCheckedGraphInput, decoded, checked, bind, Except.bind] at accepted
  | ok unitValue =>
    have ok : checkGraph g = .ok () := by cases unitValue; exact checked
    have verified : verifyReplacementWitness wire g poly = .ok result := by
      simpa [checkReplacementWitnessInput, withCheckedGraphInput, decoded, checked, prepared, bind, Except.bind]
        using accepted
    let obligations := obligationWire wire g poly ∅
    cases lower : verifyHybridPlan obligations poly none none with
    | error message => simp [verifyReplacementWitness, obligations, lower, bind, Except.bind] at verified
    | ok lowerReview =>
      let index := replayIndex lowerReview.replayedRows.toList
      let model : Weights wire.chains.length := replacementModel poly wire.chains lowerReview
      let chosen := WitnessCeilingDP.solve g.chains model
      have report : replacementReport g lowerReview chosen = result := by
        simpa [verifyReplacementWitness, obligations, lower, bind, Except.bind, pure, Except.pure,
          chosen, model, index] using verified
      subst result
      have optimal := WitnessCeilingDP.solve_optimal g.chains model
      have records := verifyHybridPlan_records_sound obligations poly none none lowerReview lower
      have indexValid := replayIndex_sound poly wire.chains _ records
      have bounds : Bounds g.chains
          (fun s j => keyActual poly wire.chains (List.ofFn s, j.val))
          (fun s j => keyActual poly wire.chains (List.ofFn s, j.val)) model := by
        intro s j _ _
        exact ⟨Nat.le_refl _, modeledCeilings_sound poly wire.chains field index indexValid s j⟩
      refine ⟨optimal,
        checkGraph_lower_sound g ok _ (fun s j inside legal =>
          (verifyObligation_edge wire g ∅ poly none field lowerReview lower s j inside legal).1), ?_⟩
      change cost (fun s j => keyActual poly wire.chains (List.ofFn s, j.val)) start chosen.order ≤ chosen.ceiling
      rw [← optimal.2.1]
      exact (path_bounds optimal.1 bounds).2

private def replacementJson (result : ReplacementWitnessReview m) : Lean.Json :=
  Lean.Json.mkObj [
    ("evidenceScope", Lean.toJson "global-order-interval"),
    ("witness", Lean.toJson (result.witness.map Prod.snd)),
    ("review", Lean.toJson result.review)]

def adaptiveModel (g : Graph m) (poly : DirectOrderReplay.Polynomial) (chains : List (List Nat))
    (review : HybridReview) : AdaptiveWitnessSearch.EdgeBounds m :=
  let inherited := modeledBounds poly chains (replayIndex review.replayedRows.toList)
  fun s =>
    let row := inherited s
    fun j =>
      let interval := row j
      (max interval.1 (g.table s - g.table (advance s j)), interval.2)

structure AdaptiveWitnessReview (m : Nat) where
  answer : AdaptiveWitnessSearch.Answer m Nat
  lowerReview : HybridReview
  additionalReplayBudget : Nat

private def verifyAdaptiveWitness (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (budget : Nat) :
    Except String (AdaptiveWitnessReview wire.chains.length) := do
  let lowerReview ← verifyHybridPlan (obligationWire wire g poly ∅) poly none none
  let model := adaptiveModel g poly wire.chains lowerReview
  let probe (edge : AdaptiveWitnessSearch.Step wire.chains.length) :=
    measureWitnessEdge poly wire.chains (AdaptiveWitnessSearch.edgeKey edge)
  return ⟨AdaptiveWitnessSearch.search g.chains model probe budget, lowerReview, budget⟩

def checkAdaptiveWitnessInput (wire : Wire) (input : DirectOrderReplay.Input) (budget : Nat) :
    Except String (AdaptiveWitnessReview wire.chains.length) :=
  withCheckedGraphInput wire input fun g poly => verifyAdaptiveWitness wire g poly budget

private theorem adaptiveModel_sound (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (review : HybridReview) (verified : verifyHybridPlan (obligationWire wire g poly ∅) poly none none = .ok review) :
    let model := adaptiveModel g poly wire.chains review
    Bounds g.chains (fun s j => (model s j).1) (fun s j => keyActual poly wire.chains (List.ofFn s, j.val))
      (fun s j => (model s j).2) := by
  have records := verifyHybridPlan_records_sound (obligationWire wire g poly ∅) poly none none review verified
  have indexValid := replayIndex_sound poly wire.chains _ records
  dsimp only
  intro s j inside legal
  have structural := modeledBounds_sound poly wire.chains field _ indexValid s j
  have mandatory := (verifyObligation_edge wire g ∅ poly none field review verified s j inside legal).1
  exact ⟨Nat.max_le.mpr ⟨structural.1, mandatory⟩, structural.2⟩

theorem checkAdaptiveWitnessInput_sound (wire : Wire) (input : DirectOrderReplay.Input)
    (g : Graph wire.chains.length) (poly : DirectOrderReplay.Polynomial)
    (decoded : decode wire = .ok g) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (budget : Nat)
    (result : AdaptiveWitnessReview wire.chains.length)
    (accepted : checkAdaptiveWitnessInput wire input budget = .ok result) :
    let actual (s : State wire.chains.length) (j : Fin wire.chains.length) :=
      DirectOrderReplay.canonicalEdgeWork poly wire.chains (List.ofFn s) j.val
    let initial := adaptiveModel g poly wire.chains result.lowerReview
    AdaptiveWitnessSearch.Sound g.chains actual result.answer ∧
      result.answer.refinements.size ≤ budget ∧
      (AdaptiveWitnessSearch.unresolved g.chains initial ≤ budget → result.answer.lower = result.answer.upper) := by
  cases checked : checkGraph g with
  | error message =>
    simp [checkAdaptiveWitnessInput, withCheckedGraphInput, decoded, checked, bind, Except.bind] at accepted
  | ok unitValue =>
    have verified : verifyAdaptiveWitness wire g poly budget = .ok result := by
      simpa [checkAdaptiveWitnessInput, withCheckedGraphInput, decoded, checked, prepared, bind, Except.bind]
        using accepted
    let obligations := obligationWire wire g poly ∅
    cases lower : verifyHybridPlan obligations poly none none with
    | error message => simp [verifyAdaptiveWitness, obligations, lower, bind, Except.bind] at verified
    | ok lowerReview =>
      let model := adaptiveModel g poly wire.chains lowerReview
      let probe (edge : AdaptiveWitnessSearch.Step wire.chains.length) :=
        measureWitnessEdge poly wire.chains (AdaptiveWitnessSearch.edgeKey edge)
      have report : (⟨AdaptiveWitnessSearch.search g.chains model probe budget, lowerReview, budget⟩ :
          AdaptiveWitnessReview wire.chains.length) = result := by
        simpa [verifyAdaptiveWitness, obligations, lower, bind, Except.bind, pure, Except.pure, model, probe]
          using verified
      subst result
      let actual : Weights wire.chains.length := fun s j => keyActual poly wire.chains (List.ofFn s, j.val)
      have modelSound := adaptiveModel_sound wire g poly field lowerReview lower
      exact AdaptiveWitnessSearch.search_spec g.chains actual model modelSound probe
        (fun edge => measureWitnessEdge_exact poly wire.chains (AdaptiveWitnessSearch.edgeKey edge)) budget

theorem checkAdaptiveWitnessInput_exact (wire : Wire) (input : DirectOrderReplay.Input)
    (g : Graph wire.chains.length) (poly : DirectOrderReplay.Polynomial)
    (decoded : decode wire = .ok g) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (budget : Nat)
    (result : AdaptiveWitnessReview wire.chains.length)
    (accepted : checkAdaptiveWitnessInput wire input budget = .ok result)
    (enough : (AdaptiveWitnessSearch.legalEdges g.chains).length ≤ budget) :
    let actual (s : State wire.chains.length) (j : Fin wire.chains.length) :=
      DirectOrderReplay.canonicalEdgeWork poly wire.chains (List.ofFn s) j.val
    cost actual start result.answer.witness = result.answer.lower ∧
      ∀ order, Path g.chains start order → cost actual start result.answer.witness ≤ cost actual start order := by
  obtain ⟨sound, _, closes⟩ := checkAdaptiveWitnessInput_sound wire input g poly decoded prepared field budget result accepted
  have exactValue := closes (Nat.le_trans (AdaptiveWitnessSearch.unresolved_le_edges _ _) enough)
  have attained := Nat.le_antisymm (exactValue ▸ sound.2.2) (sound.1 _ sound.2.1)
  exact ⟨attained, fun order legal => attained ▸ sound.1 order legal⟩

private def finalBounds (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (result : AdaptiveWitnessReview wire.chains.length) :
    AdaptiveWitnessSearch.EdgeBounds wire.chains.length :=
  AdaptiveWitnessSearch.withMemo (adaptiveModel g poly wire.chains result.lowerReview) result.answer.finalMemo

private theorem verifyAdaptiveWitness_finalModel (wire : Wire) (g : Graph wire.chains.length)
    (poly : DirectOrderReplay.Polynomial) (field : StructuralEdgeBounds.FieldResidues poly.modulus)
    (budget : Nat) (result : AdaptiveWitnessReview wire.chains.length)
    (verified : verifyAdaptiveWitness wire g poly budget = .ok result) :
    let final := finalBounds wire g poly result
    Bounds g.chains (fun s j => (final s j).1) (fun s j => keyActual poly wire.chains (List.ofFn s, j.val))
      (fun s j => (final s j).2) ∧
    result.answer.lower = (WitnessCeilingDP.solve g.chains (fun s j => (final s j).1)).ceiling ∧
    Path g.chains start result.answer.witness ∧
    result.answer.upper = cost (fun s j => (final s j).2) start result.answer.witness := by
  let obligations := obligationWire wire g poly ∅
  cases lower : verifyHybridPlan obligations poly none none with
  | error message => simp [verifyAdaptiveWitness, obligations, lower, bind, Except.bind] at verified
  | ok lowerReview =>
    let model := adaptiveModel g poly wire.chains lowerReview
    let probe (edge : AdaptiveWitnessSearch.Step wire.chains.length) :=
      measureWitnessEdge poly wire.chains (AdaptiveWitnessSearch.edgeKey edge)
    have report : (⟨AdaptiveWitnessSearch.search g.chains model probe budget, lowerReview, budget⟩ :
        AdaptiveWitnessReview wire.chains.length) = result := by
      simpa [verifyAdaptiveWitness, obligations, lower, bind, Except.bind, pure, Except.pure, model, probe]
        using verified
    subst result
    exact AdaptiveWitnessSearch.search_finalModel g.chains _ model
      (adaptiveModel_sound wire g poly field lowerReview lower) probe
      (fun edge => measureWitnessEdge_exact poly wire.chains (AdaptiveWitnessSearch.edgeKey edge)) budget

private def portableWire (wire : Wire) (g : Graph wire.chains.length)
    (final : AdaptiveWitnessSearch.EdgeBounds wire.chains.length)
    (answer : AdaptiveWitnessSearch.Answer wire.chains.length Nat) : Wire :=
  let floors := WitnessCeilingDP.solveAt g.chains (fun s j => (final s j).1)
  let rows := (states wire.chains.length (finish g.chains)).map fun s =>
    let bounds := final s
    let edges := (List.finRange wire.chains.length).filterMap fun j =>
      if s j < (g.chains j).length then
        let interval := bounds j
        some (⟨j.val, interval.1, interval.2⟩ : Edge)
      else none
    (⟨List.ofFn s, (floors s).ceiling, edges⟩ : Row)
  ⟨1, wire.chains, rows, answer.witness.map Prod.snd, answer.lower, answer.upper⟩

/-- Check that serialization preserved the final intervals at each legal edge. -/
private def portableIntervals (source emitted : Graph m) (final : AdaptiveWitnessSearch.EdgeBounds m) : Bool :=
  (List.finRange m).all (fun j => source.chains j == emitted.chains j) &&
    auditEdges emitted.chains (fun s j =>
      (emitted.lower s j, emitted.upper s j) == final s j)

private def checkPortable (wire : Wire) (g : Graph wire.chains.length)
    (final : AdaptiveWitnessSearch.EdgeBounds wire.chains.length)
    (answer : AdaptiveWitnessSearch.Answer wire.chains.length Nat) : Except String Wire := do
  let emitted := portableWire wire g final answer
  let parsed ← decode emitted
  unless portableIntervals g parsed final do throw "portable export changed an edge interval"
  checkGraph parsed
  return emitted

def exportAdaptiveWitnessInput (wire : Wire) (input : DirectOrderReplay.Input) (budget : Nat) :
    Except String Wire :=
  withCheckedGraphInput wire input fun g poly => do
    let result ← verifyAdaptiveWitness wire g poly budget
    checkPortable wire g (finalBounds wire g poly result) result.answer

private theorem checkPortable_sound (wire : Wire) (g : Graph wire.chains.length)
    (final : AdaptiveWitnessSearch.EdgeBounds wire.chains.length)
    (answer : AdaptiveWitnessSearch.Answer wire.chains.length Nat) (out : Wire)
    (accepted : checkPortable wire g final answer = .ok out)
    (poly : DirectOrderReplay.Polynomial)
    (bounded : Bounds g.chains (fun s j => (final s j).1)
      (fun s j => keyActual poly wire.chains (List.ofFn s, j.val)) (fun s j => (final s j).2)) :
    ∃ parsed : Graph out.chains.length, decode out = .ok parsed ∧ checkGraph parsed = .ok () ∧
      Bounds parsed.chains parsed.lower
        (fun s j => DirectOrderReplay.canonicalEdgeWork poly out.chains (List.ofFn s) j.val) parsed.upper := by
  let emitted := portableWire wire g final answer
  cases decoded : decode emitted with
  | error message => simp [checkPortable, emitted, decoded, bind, Except.bind] at accepted
  | ok parsed =>
    by_cases same : portableIntervals g parsed final = true
    · cases checked : checkGraph parsed with
      | error message => simp [checkPortable, emitted, decoded, same, checked, bind, Except.bind, pure, Except.pure] at accepted
      | ok unitValue =>
        cases unitValue
        have eq : emitted = out := by
          simpa [checkPortable, emitted, decoded, same, checked, bind, Except.bind, pure, Except.pure]
            using accepted
        subst out
        refine ⟨parsed, decoded, checked, ?_⟩
        simp only [portableIntervals, Bool.and_eq_true] at same
        obtain ⟨chains, intervals⟩ := same
        have sameChains : g.chains = parsed.chains := by
          funext j
          exact beq_iff_eq.mp (List.all_eq_true.mp chains j (mem_finRange j))
        intro s j inside legal
        have edge := beq_iff_eq.mp (audit_edges_sound parsed.chains _ intervals s j inside legal)
        rw [← sameChains] at inside legal
        have bound := bounded s j inside legal
        dsimp only at bound
        change parsed.lower s j ≤ keyActual poly wire.chains (List.ofFn s, j.val) ∧
          keyActual poly wire.chains (List.ofFn s, j.val) ≤ parsed.upper s j
        rw [← edge] at bound
        exact bound
    · simp [checkPortable, emitted, decoded, same, bind, Except.bind] at accepted

theorem exportAdaptiveWitnessInput_sound (wire : Wire) (input : DirectOrderReplay.Input)
    (poly : DirectOrderReplay.Polynomial) (prepared : DirectOrderReplay.prepare input wire.chains = .ok poly)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (budget : Nat) (out : Wire)
    (accepted : exportAdaptiveWitnessInput wire input budget = .ok out) :
    ∃ parsed : Graph out.chains.length, decode out = .ok parsed ∧ checkGraph parsed = .ok () ∧
      Bounds parsed.chains parsed.lower
        (fun s j => DirectOrderReplay.canonicalEdgeWork poly out.chains (List.ofFn s) j.val) parsed.upper := by
  cases decoded : decode wire with
  | error message =>
    simp [exportAdaptiveWitnessInput, withCheckedGraphInput, decoded, bind, Except.bind] at accepted
  | ok g =>
    cases checked : checkGraph g with
    | error message =>
      simp [exportAdaptiveWitnessInput, withCheckedGraphInput, decoded, checked, bind, Except.bind] at accepted
    | ok unitValue =>
      cases verified : verifyAdaptiveWitness wire g poly budget with
      | error message =>
        simp [exportAdaptiveWitnessInput, withCheckedGraphInput, decoded, checked, prepared, verified,
          bind, Except.bind] at accepted
      | ok result =>
        have exported : checkPortable wire g (finalBounds wire g poly result) result.answer = .ok out := by
          simpa [exportAdaptiveWitnessInput, withCheckedGraphInput, decoded, checked, prepared, verified,
            bind, Except.bind] using accepted
        exact checkPortable_sound wire g _ _ out exported poly
          (verifyAdaptiveWitness_finalModel wire g poly field budget result verified).1

private def adaptiveJson (result : AdaptiveWitnessReview m) : Lean.Json :=
  let answer := result.answer
  let lower := result.lowerReview
  Lean.Json.mkObj [
    ("evidenceScope", Lean.toJson "global-order-interval"),
    ("assumesFieldResidues", Lean.toJson lower.assumesFieldResidues),
    ("modulus", Lean.toJson lower.modulus),
    ("witness", Lean.toJson (answer.witness.map Prod.snd)),
    ("lower", Lean.toJson answer.lower),
    ("upper", Lean.toJson answer.upper),
    ("exact", Lean.toJson (answer.lower == answer.upper)),
    ("additionalReplayBudget", Lean.toJson result.additionalReplayBudget),
    ("mandatoryReplays", Lean.toJson lower.replayedEdges),
    ("refinements", Lean.toJson answer.refinements),
    ("work", Lean.toJson (lower.work.add answer.work))]

def load [Lean.FromJson α] (path : String) : IO (Except String α) := do
  let txt ← IO.FS.readFile path
  return Lean.Json.parse txt >>= Lean.fromJson?

def review (certPath : String) (replayPath : Option String) : IO (Except String String) := do
  let cert ← load certPath
  let replay ← replayPath.mapM (fun path => load path)
  return do
    let wire : Wire ← cert
    checkGraph (← decode wire)
    if let some supplied := replay then
      checkReplay wire (← supplied)
      return s!"Graph checks passed. Supplied replay supports [{wire.lower}, {wire.upper}]."
    return s!"Graph checks passed. [{wire.lower}, {wire.upper}] is conditional on the supplied edge intervals."

def reviewInput (certPath inputPath : String) (powerLimit : Option Nat := none) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkInput (← cert) (← input) powerLimit
    return (Lean.toJson result).compress

def reviewStructural (certPath inputPath : String) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkStructuralInput (← cert) (← input)
    return (Lean.toJson result).compress

def reviewHybrid (certPath inputPath : String) (budget : Option Nat := none)
    (powerLimit : Option Nat := none) (ranked : Bool := false) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkHybridInput (← cert) (← input) budget powerLimit ranked
    return (Lean.toJson result).compress

def reviewHybridPreflight (certPath inputPath : String) (budget capacity : Nat) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkHybridPreflight (← cert) (← input) budget capacity
    return (Lean.toJson result).compress

def reviewAutomaticHybrid (certPath inputPath : String) (budget capacity : Nat) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkAutomaticHybrid (← cert) (← input) budget capacity
    return (Lean.toJson result).compress

def reviewWitness (certPath inputPath : String) (limits : Option (Nat × Nat) := none) :
    IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkWitnessInput (← cert) (← input) limits
    return (Lean.toJson result).compress

def reviewAdaptiveWitness (certPath inputPath : String) (budget : Nat) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkAdaptiveWitnessInput (← cert) (← input) budget
    return (adaptiveJson result).compress

def reviewAdaptiveExport (certPath inputPath : String) (budget : Nat) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let exported ← exportAdaptiveWitnessInput (← cert) (← input) budget
    return (Lean.toJson exported).compress

def reviewReplacementWitness (certPath inputPath : String) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkReplacementWitnessInput (← cert) (← input)
    return (replacementJson result).compress

def reviewAggregateWitness (certPath inputPath : String) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkAggregateWitnessInput (← cert) (← input)
    return (Lean.toJson result).compress

def reviewWitnessPreflight (certPath inputPath : String) (budget capacity : Nat) :
    IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkWitnessPreflight (← cert) (← input) budget capacity
    return (Lean.toJson result).compress

def reviewPrefixes (certPath inputPath : String) (limit : Nat) (prune : Bool)
    (powerLimit : Option Nat := none) : IO (Except String String) := do
  let cert ← load certPath
  let input ← load inputPath
  return do
    let result ← checkPrefixInput (← cert) (← input) limit prune powerLimit
    return (Lean.toJson result).compress

end CheckOrderCertificate

def main (args : List String) : IO UInt32 := do
  let result ← match args with
    | [file] => CheckOrderCertificate.review file none
    | [file, evidence] => CheckOrderCertificate.review file (some evidence)
    | [file, "hybrid", input] => CheckOrderCertificate.reviewHybrid file input
    | [file, "hybrid", input, capacity] =>
      match capacity.toNat? with
      | some limit => CheckOrderCertificate.reviewHybrid file input (some limit)
      | none => pure (.error "hybrid power budget must be a natural number")
    | [file, "hybrid", input, budget, capacity] =>
      match budget.toNat?, capacity.toNat? with
      | some limit, some entries => CheckOrderCertificate.reviewHybrid file input (some limit) (some entries)
      | _, _ => pure (.error "hybrid power budget and cache capacity must be natural numbers")
    | [file, "hybrid", input, budget, capacity, "ranked"] =>
      match budget.toNat?, capacity.toNat? with
      | some limit, some entries => CheckOrderCertificate.reviewHybrid file input (some limit) (some entries) true
      | _, _ => pure (.error "hybrid power budget and cache capacity must be natural numbers")
    | [file, "hybrid", input, budget, capacity, "auto"] =>
      match budget.toNat?, capacity.toNat? with
      | some limit, some entries => CheckOrderCertificate.reviewAutomaticHybrid file input limit entries
      | _, _ => pure (.error "hybrid power budget and cache capacity must be natural numbers")
    | [file, "frontier", input, budget, capacity] =>
      match budget.toNat?, capacity.toNat? with
      | some limit, some entries => CheckOrderCertificate.reviewHybridPreflight file input limit entries
      | _, _ => pure (.error "hybrid power budget and cache capacity must be natural numbers")
    | [file, "adaptive-witness", input, budget] =>
      match budget.toNat? with
      | some limit => CheckOrderCertificate.reviewAdaptiveWitness file input limit
      | none => pure (.error "adaptive replay budget must be a natural number")
    | [file, "export-adaptive-witness", input, budget] =>
      match budget.toNat? with
      | some limit => CheckOrderCertificate.reviewAdaptiveExport file input limit
      | none => pure (.error "adaptive replay budget must be a natural number")
    | [file, "replace-witness", input] => CheckOrderCertificate.reviewReplacementWitness file input
    | [file, "aggregate-witness", input] => CheckOrderCertificate.reviewAggregateWitness file input
    | [file, "witness", input] => CheckOrderCertificate.reviewWitness file input
    | [file, "witness", input, budget, capacity] =>
      match budget.toNat?, capacity.toNat? with
      | some limit, some entries => CheckOrderCertificate.reviewWitness file input (some (limit, entries))
      | _, _ => pure (.error "witness power budget and cache capacity must be natural numbers")
    | [file, "witness-frontier", input, budget, capacity] =>
      match budget.toNat?, capacity.toNat? with
      | some limit, some entries => CheckOrderCertificate.reviewWitnessPreflight file input limit entries
      | _, _ => pure (.error "witness power budget and cache capacity must be natural numbers")
    | [file, "structural", input] => CheckOrderCertificate.reviewStructural file input
    | [file, "inputs", input] => CheckOrderCertificate.reviewInput file input
    | [file, "inputs", input, capacity] =>
      match capacity.toNat? with
      | some limit => CheckOrderCertificate.reviewInput file input (some limit)
      | none => pure (.error "power table capacity must be a natural number")
    | [file, "prefixes", input, capacity] =>
      match capacity.toNat? with
      | some limit => CheckOrderCertificate.reviewPrefixes file input limit true
      | none => pure (.error "prefix table capacity must be a natural number")
    | [file, "prefixes", input, capacity, powerCapacity] =>
      match capacity.toNat?, powerCapacity.toNat? with
      | some limit, some powerLimit => CheckOrderCertificate.reviewPrefixes file input limit true (some powerLimit)
      | _, _ => pure (.error "prefix and power capacities must be natural numbers")
    | [file, "prefixes-keep-zero", input, capacity] =>
      match capacity.toNat? with
      | some limit => CheckOrderCertificate.reviewPrefixes file input limit false
      | none => pure (.error "prefix table capacity must be a natural number")
    | _ => pure (.error "usage: lean --run projected/CheckOrderCertificate.lean CERT [EVIDENCE | hybrid INPUT [POWER_BUDGET [POWER_CAPACITY [ranked|auto]]] | frontier INPUT POWER_BUDGET POWER_CAPACITY | adaptive-witness INPUT EDGE_BUDGET | export-adaptive-witness INPUT EDGE_BUDGET | replace-witness INPUT | aggregate-witness INPUT | witness INPUT [POWER_BUDGET POWER_CAPACITY] | witness-frontier INPUT POWER_BUDGET POWER_CAPACITY | structural INPUT | inputs INPUT [POWER_CAPACITY] | prefixes INPUT PREFIX_CAPACITY [POWER_CAPACITY] | prefixes-keep-zero INPUT PREFIX_CAPACITY]")
  match result with
  | .ok message => IO.println message; return 0
  | .error error => IO.eprintln error; return 1
