import StructuralEdgeBounds

namespace StructuralCertificateBounds

open DirectOrderReplay (PreparedTerm Polynomial)
open StructuralEdgeBounds (allowedPowers guaranteedBucket guaranteedSupport projectedBuckets)

abbrev Buckets := Std.HashMap (List Nat) Bool

def allowedFlags : List Bool → List Nat → Bool
  | [], [] => true
  | nonzero :: flags, e :: powers => (e == 0 || nonzero) && allowedFlags flags powers
  | _, _ => false

def nonzeroFlags (p : Nat) (domains : List (Array Nat)) : List Bool :=
  domains.map fun domain => domain.all (fun x => x % p != 0)

theorem flags_correct (p : Nat) (domains : List (Array Nat)) (powers : List Nat) :
    allowedFlags (nonzeroFlags p domains) powers = allowedPowers p domains powers := by
  induction domains generalizing powers with
  | nil => cases powers <;> rfl
  | cons domain rest ih =>
    cases powers with
    | nil => rfl
    | cons e es =>
      change ((e == 0 || domain.all (fun v => v % p != 0)) && allowedFlags (nonzeroFlags p rest) es) =
        ((e == 0 || domain.all (fun v => v % p != 0)) && allowedPowers p rest es)
      rw [ih]

def firstGuarantee (p : Nat) (flags : List Bool) (term : PreparedTerm) : Bool :=
  term.coefficient % p != 0 && allowedFlags flags term.assignedPowers

def addBucket (p : Nat) (flags : List Bool) (buckets : Buckets) (term : PreparedTerm) : Buckets :=
  buckets.insert term.bucket (if buckets.contains term.bucket then false else firstGuarantee p flags term)

def classify (p : Nat) (flags : List Bool) (terms : List PreparedTerm) : Buckets :=
  terms.foldl (addBucket p flags) {}

def counts (buckets : Buckets) : Nat × Nat :=
  (buckets.fold (fun n _ guaranteed => if guaranteed then n + 1 else n) 0, buckets.size)

/-- The zero, one, and multiple membership cases, retaining the singleton's guarantee. -/
def matchingBucket (p : Nat) (flags : List Bool) : List PreparedTerm → Option Bool
  | [] => none
  | [term] => some (firstGuarantee p flags term)
  | _ :: _ :: _ => some false

private def accumulateMatch (p : Nat) (flags : List Bool) (status : Option Bool)
    (term : PreparedTerm) : Option Bool :=
  some (if status.isSome then false else firstGuarantee p flags term)

private theorem fold_false (p : Nat) (flags : List Bool) (terms : List PreparedTerm) :
    terms.foldl (accumulateMatch p flags) (some false) = some false := by
  induction terms with
  | nil => rfl
  | cons _ _ ih => exact ih

private theorem matchingBucket_fold (p : Nat) (flags : List Bool) (terms : List PreparedTerm) :
    terms.foldl (accumulateMatch p flags) none = matchingBucket p flags terms := by
  cases terms with
  | nil => rfl
  | cons first rest =>
    cases rest with
    | nil => rfl
    | cons second tail => exact fold_false p flags tail

private theorem classify_fold_lookup (p : Nat) (flags : List Bool) (terms : List PreparedTerm)
    (initial : Buckets) (key : List Nat) :
    (terms.foldl (addBucket p flags) initial)[key]? =
      (terms.filter (fun term => term.bucket == key)).foldl
        (accumulateMatch p flags) initial[key]? := by
  induction terms generalizing initial with
  | nil => rfl
  | cons term rest ih =>
    simp only [List.foldl_cons, ih, List.filter_cons]
    by_cases eq : term.bucket = key
    · subst key
      simp [addBucket, accumulateMatch, Std.HashMap.contains_eq_isSome_getElem?]
    · simp [addBucket, Std.HashMap.getElem?_insert, eq]

theorem classify_lookup (p : Nat) (flags : List Bool) (terms : List PreparedTerm) (key : List Nat) :
    (classify p flags terms)[key]? =
      matchingBucket p flags (terms.filter (fun term => term.bucket == key)) := by
  simp [classify, classify_fold_lookup, matchingBucket_fold]

private theorem key_present (p : Nat) (flags : List Bool) (terms : List PreparedTerm) (key : List Nat) :
    key ∈ (classify p flags terms).keys ↔ key ∈ projectedBuckets terms := by
  rw [Std.HashMap.mem_keys]
  change (classify p flags terms).contains key = true ↔ _
  rw [Std.HashMap.contains_eq_isSome_getElem?, classify_lookup]
  simp only [projectedBuckets, DirectOrderReplay.mem_distinct]
  cases filtered : terms.filter (fun term => term.bucket == key) with
  | nil =>
    simp only [matchingBucket, Option.isSome_none, Bool.false_eq_true, false_iff]
    intro mem
    obtain ⟨t, ht, hk⟩ := List.mem_map.mp mem
    have present : t ∈ terms.filter (fun term => term.bucket == key) := by simp [ht, hk]
    simp [filtered] at present
  | cons first rest =>
    have present : first ∈ terms.filter (fun term => term.bucket == key) := by simp [filtered]
    obtain ⟨ht, hk⟩ := List.mem_filter.mp present
    have found : key ∈ terms.map PreparedTerm.bucket := List.mem_map.mpr ⟨first, ht, beq_iff_eq.mp hk⟩
    cases rest <;> simp [matchingBucket, filtered, found]

private theorem keys_perm (p : Nat) (flags : List Bool) (terms : List PreparedTerm) :
    (classify p flags terms).keys.Perm (projectedBuckets terms) := by
  have distinct : (classify p flags terms).keys.Nodup := by
    exact Std.HashMap.distinct_keys.imp (fun h => by simpa using h)
  have unique : (projectedBuckets terms).Nodup :=
    DirectOrderReplay.distinct_nodup (terms.map PreparedTerm.bucket)
  apply List.perm_iff_count.mpr
  intro key
  rw [DirectOrderReplay.count_of_nodup key _ distinct, DirectOrderReplay.count_of_nodup key _ unique]
  simp [key_present p flags terms key]

theorem guaranteed_lookup (p : Nat) (domains : List (Array Nat)) (terms : List PreparedTerm)
    (key : List Nat) :
    (classify p (nonzeroFlags p domains) terms)[key]?.getD false =
      guaranteedBucket p domains terms key := by
  rw [classify_lookup]
  unfold guaranteedBucket
  split <;> simp_all [matchingBucket, firstGuarantee, flags_correct]
  case h_2 unmatched =>
    generalize eq : terms.filter (fun t => t.bucket == key) = filtered at *
    cases filtered with
    | nil => rfl
    | cons first rest =>
      cases rest with
      | nil => exact (unmatched first rfl).elim
      | cons second tail => rfl

private theorem count_flagged (rows : List (List Nat × Bool)) (n : Nat) :
    rows.foldl (fun acc row => if row.2 then acc + 1 else acc) n =
      n + (rows.filter Prod.snd).length := by
  induction rows generalizing n with
  | nil => simp
  | cons row rest ih =>
    cases h : row.2 <;> simp [List.filter_cons, h, ih] <;> omega

theorem counts_correct (p : Nat) (domains : List (Array Nat)) (terms : List PreparedTerm) :
    counts (classify p (nonzeroFlags p domains) terms) =
      (guaranteedSupport p domains terms, (projectedBuckets terms).length) := by
  let map := classify p (nonzeroFlags p domains) terms
  have perm := keys_perm p (nonzeroFlags p domains) terms
  have flags : (map.toList.filter Prod.snd).length =
      (map.keys.filter (guaranteedBucket p domains terms)).length := by
    rw [← Std.HashMap.map_fst_toList_eq_keys, List.filter_map, List.length_map]
    congr 1
    apply List.filter_congr
    rintro ⟨key, status⟩ mem
    have read := Std.HashMap.mem_toList_iff_getElem?_eq_some.mp mem
    have exactValue := guaranteed_lookup p domains terms key
    change map[key]?.getD false = _ at exactValue
    simpa [Function.comp_def, read] using exactValue
  unfold counts guaranteedSupport
  change (map.fold _ 0, map.size) = _
  rw [Std.HashMap.fold_eq_foldl_toList, count_flagged, Nat.zero_add, flags,
    ((keys_perm p (nonzeroFlags p domains) terms).filter _).length_eq,
    ← Std.HashMap.length_keys, perm.length_eq]

#print axioms counts_correct


open CanonicalVisitCounts (multiplicity childCount product replaySlices)

def cumulative (offset : Nat) : List Nat → List Nat
  | [] => []
  | x :: rest => (offset + x) :: cumulative (offset + x) rest

def addRanks : Nat → List Nat → List Nat
  | 0, row => row
  | n + 1, row => addRanks n (cumulative 0 row)

/-- Tabulate the multiplicities up to the chain depth, keeping one row of prefix sums. -/
def multiplicityTable (bound depth : Nat) : List Nat :=
  addRanks bound (1 :: List.replicate depth 0)

private def valuesFrom (f : Nat → Nat) (start : Nat) : Nat → List Nat
  | 0 => []
  | n + 1 => f start :: valuesFrom f (start + 1) n

private theorem multiplicity_succ (bound k : Nat) :
    multiplicity (bound + 1) (k + 1) = multiplicity (bound + 1) k + multiplicity bound (k + 1) := by
  simp only [← CanonicalVisitCounts.tuples_count, CanonicalHistogram.tuples, List.length_append,
    List.length_map, Nat.add_comm]

private theorem cumulative_values (bound start size offset : Nat)
    (initial : offset + multiplicity bound start = multiplicity (bound + 1) start) :
    cumulative offset (valuesFrom (multiplicity bound) start size) =
      valuesFrom (multiplicity (bound + 1)) start size := by
  induction size generalizing start offset with
  | zero => rfl
  | succ k ih =>
    simp only [valuesFrom, cumulative, initial]
    rw [ih (start + 1) (multiplicity (bound + 1) start) ((multiplicity_succ bound start).symm)]

private theorem addRanks_values (steps bound size : Nat) :
    addRanks steps (valuesFrom (multiplicity bound) 0 size) =
      valuesFrom (multiplicity (bound + steps)) 0 size := by
  induction steps generalizing bound with
  | zero => rfl
  | succ n ih =>
    rw [addRanks, cumulative_values bound 0 size 0 (by simp [CanonicalVisitCounts.empty_selection]),
      ih (bound + 1)]
    rw [show bound + 1 + n = bound + (n + 1) by omega]

private theorem valuesFrom_empty_bound (start size : Nat) :
    valuesFrom (multiplicity 0) (start + 1) size = List.replicate size 0 := by
  induction size generalizing start with
  | zero => rfl
  | succ n ih =>
    simp [valuesFrom, CanonicalVisitCounts.empty_domain, ih, List.replicate_succ]

private theorem table_values (bound depth : Nat) :
    multiplicityTable bound depth = valuesFrom (multiplicity bound) 0 (depth + 1) := by
  have base : valuesFrom (multiplicity 0) 0 (depth + 1) = 1 :: List.replicate depth 0 := by
    simp only [valuesFrom, CanonicalVisitCounts.empty_selection, valuesFrom_empty_bound]
  rw [multiplicityTable, ← base, addRanks_values, Nat.zero_add]

private theorem valuesFrom_at (f : Nat → Nat) (start size i : Nat) (inside : i < size) :
    (valuesFrom f start size)[i]? = some (f (start + i)) := by
  induction size generalizing start i with
  | zero => omega
  | succ n ih =>
    cases i with
    | zero => rfl
    | succ i =>
      simp only [valuesFrom, List.getElem?_cons_succ]
      rw [ih (start + 1) i (by omega)]
      congr 2
      omega

theorem multiplicityTable_at (bound depth k : Nat) (inside : k ≤ depth) :
    (multiplicityTable bound depth)[k]? = some (multiplicity bound k) := by
  rw [table_values, valuesFrom_at _ _ _ _ (by omega), Nat.zero_add]

#print axioms multiplicityTable_at

def sliceVisits (slice : Array Nat × Nat) : Nat × Nat :=
  let (domain, depth) := slice
  let row := multiplicityTable domain.size (depth + 1)
  (row[depth]?.getD 0, row[depth + 1]?.getD 0)

theorem sliceVisits_correct (domain : Array Nat) (depth : Nat) :
    sliceVisits (domain, depth) =
      (multiplicity domain.size depth, multiplicity domain.size (depth + 1)) := by
  simp [sliceVisits, multiplicityTable_at domain.size (depth + 1) depth (by omega),
    multiplicityTable_at domain.size (depth + 1) (depth + 1) (Nat.le_refl _)]

def childVisits (visits : List (Nat × Nat)) (edge : Nat) : Nat :=
  match visits[edge]? with
  | none => 0
  | some (_, next) => product ((visits.map Prod.fst).set edge next)

private theorem parentVisits_values (slices : List (Array Nat × Nat)) :
    (slices.map sliceVisits).map Prod.fst =
      slices.map (fun (domain, depth) => multiplicity domain.size depth) := by
  rw [List.map_map]
  apply List.map_congr_left
  rintro ⟨domain, depth⟩ _
  simp [Function.comp_def, sliceVisits_correct]

theorem childVisits_correct (slices : List (Array Nat × Nat)) (edge : Nat) :
    childVisits (slices.map sliceVisits) edge = childCount slices edge := by
  unfold childVisits childCount
  rw [List.getElem?_map]
  rw [parentVisits_values]
  cases h : slices[edge]? with
  | none => rfl
  | some slice =>
    obtain ⟨domain, depth⟩ := slice
    simp [sliceVisits_correct]

def classifyReplay (poly : Polynomial) (chains : List (List Nat)) (depths : List Nat)
    (flags : List Bool) : Buckets :=
  let slices := chains.zip depths
  let assigned := slices.flatMap (fun (axes, count) => axes.take count)
  let remaining := (slices.flatMap (fun (axes, count) => axes.drop count)) ++ [poly.domains.size - 1]
  poly.terms.foldl (fun buckets (powers, coefficient) =>
    addBucket poly.modulus flags buckets
      { coefficient, assignedPowers := assigned.map (fun i => powers[i]!),
        bucket := remaining.map (fun i => powers[i]!) }) {}

theorem classifyReplay_correct (poly : Polynomial) (chains : List (List Nat)) (depths : List Nat)
    (flags : List Bool) :
    classifyReplay poly chains depths flags =
      classify poly.modulus flags (StructuralEdgeBounds.replayTerms poly chains depths) := by
  simp [classifyReplay, classify, StructuralEdgeBounds.replayTerms, DirectOrderReplay.projectTerms,
    List.foldl_map, Function.comp_def]

structure StateBounds where
  visits : List (Nat × Nat)
  support : Nat × Nat

def StateBounds.interval (state : StateBounds) (edge : Nat) : Nat × Nat :=
  let visits := childVisits state.visits edge
  (visits * state.support.1, visits * state.support.2)

def stateBounds (poly : Polynomial) (chains : List (List Nat)) (depths : List Nat) : StateBounds :=
  if poly.domains.any (·.isEmpty) then ⟨[], (0, 0)⟩
  else
    let slices := replaySlices poly chains depths
    let flags := nonzeroFlags poly.modulus (StructuralEdgeBounds.assignedDomains slices)
    ⟨slices.map sliceVisits, counts (classifyReplay poly chains depths flags)⟩

/-- Count the uncached modular power evaluations for the selected replay edges. -/
def StateBounds.replayPowers (state : StateBounds) (poly : Polynomial)
    (chains : List (List Nat)) (depths : List Nat) (noEdges : Bool) : Nat :=
  if noEdges || poly.domains.any (·.isEmpty) then 0
  else
    let assigned := (chains.zip depths).flatMap (fun (axes, depth) => axes.take depth)
    product (state.visits.map Prod.fst) * poly.terms.length * assigned.length

theorem replayPowers_correct (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat) :
    (stateBounds poly chains depths).replayPowers poly chains depths edges.isEmpty =
      (DirectOrderReplay.replayRow poly chains depths edges).2.powerEvaluations := by
  by_cases empty : poly.domains.any (·.isEmpty) = true
  · simp [StateBounds.replayPowers, DirectOrderReplay.replayRow, empty]
  · by_cases noEdges : edges.isEmpty = true
    · simp [StateBounds.replayPowers, DirectOrderReplay.replayRow, noEdges]
    · have active : edges.isEmpty = false := by simpa using noEdges
      have nonempty : poly.domains.any (·.isEmpty) = false := by simpa using empty
      have counted := (CanonicalVisitCounts.replayRow_counts poly chains depths edges none active nonempty).1
      have powers :
          (DirectOrderReplay.replayRow poly chains depths edges).2.powerEvaluations =
            (DirectOrderReplay.replayRow poly chains depths edges).2.parents * poly.terms.length *
              ((chains.zip depths).flatMap (fun (axes, depth) => axes.take depth)).length := by
        simp [DirectOrderReplay.replayRow, DirectOrderReplay.projectTerms, active, nonempty]
      rw [powers, counted]
      simp only [StateBounds.replayPowers, stateBounds, active, nonempty, Bool.false_or,
        Bool.false_eq_true, ↓reduceIte, parentVisits_values, CanonicalVisitCounts.parentCount]

#print axioms replayPowers_correct

theorem stateBounds_correct (poly : Polynomial) (chains : List (List Nat)) (depths : List Nat)
    (edge : Nat) :
    (stateBounds poly chains depths).interval edge = StructuralEdgeBounds.structuralEdge poly chains depths edge := by
  by_cases empty : poly.domains.any (·.isEmpty) = true
  · simp [stateBounds, StateBounds.interval, empty, StructuralEdgeBounds.structuralEdge]
  · simp [stateBounds, StateBounds.interval, empty, classifyReplay_correct, counts_correct, childVisits_correct,
      StructuralEdgeBounds.structuralEdge]

def containsInterval (claimed proved : Nat × Nat) : Bool :=
  claimed.1 ≤ proved.1 && proved.2 ≤ claimed.2

theorem review_edge_sound (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat)
    (slot edge : Nat) (selected : edges[slot]? = some edge)
    (field : StructuralEdgeBounds.FieldResidues poly.modulus) (claimed : Nat × Nat)
    (accepted : containsInterval claimed ((stateBounds poly chains depths).interval edge) = true) :
    let weight := (DirectOrderReplay.replayRow poly chains depths edges none).1[slot]?.getD 0
    claimed.1 ≤ weight ∧ weight ≤ claimed.2 := by
  rw [stateBounds_correct] at accepted
  simp only [containsInterval, Bool.and_eq_true, decide_eq_true_eq] at accepted
  have bounds := StructuralEdgeBounds.replay_edge_interval poly chains depths edges slot edge selected
    none trivial field
  exact ⟨Nat.le_trans accepted.1 bounds.1, Nat.le_trans bounds.2 accepted.2⟩

#print axioms review_edge_sound

end StructuralCertificateBounds
