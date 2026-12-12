import CanonicalRankMarginals

namespace CachedReplayBudget

open CanonicalRankMarginals
open CanonicalVisitCounts (multiplicity replaySlices)
open StructuralCertificateBounds (multiplicityTable multiplicityTable_at)
open DirectOrderReplay

private def countTuples (bound depth : Nat) : Nat :=
  (multiplicityTable bound depth)[depth]?.getD 0

@[simp] private theorem countTuples_correct (bound depth : Nat) :
    countTuples bound depth = multiplicity bound depth := by
  simp [countTuples, multiplicityTable_at _ _ _ (Nat.le_refl depth)]

def rankFrequency (bound above below rank : Nat) : Nat :=
  if rank < bound then countTuples (bound - rank) above * countTuples (rank + 1) below else 0

@[simp] theorem rankFrequency_correct (bound above below rank : Nat) :
    rankFrequency bound above below rank = rankVisits bound above below rank := by
  simp [rankFrequency, rankVisits]

private def dot (f : Nat → Nat → Nat) (rs es : List Nat) : Nat :=
  (List.zipWith f rs es).sum

private def atPosition (f : Nat → Nat → Nat) (rs es : List Nat) (pos : Nat) : Nat :=
  (rs[pos]?.map (fun r => (es[pos]?.map (f r)).getD 0)).getD 0

private theorem dot_positions (f : Nat → Nat → Nat) (rs es : List Nat) :
    dot f rs es = sumMap (atPosition f rs es) (List.range rs.length) := by
  induction rs generalizing es with
  | nil => simp [dot]
  | cons r rest ih =>
    cases es with
    | nil =>
      have zero (pos : Nat) : atPosition f (r :: rest) [] pos = 0 := by
        cases h : (r :: rest)[pos]? <;> simp [atPosition, h]
      rw [show atPosition f (r :: rest) [] = fun _ => 0 from funext zero]
      simp [dot, sumMap_const]
    | cons e es =>
      simp only [dot, List.zipWith_cons_cons, List.sum_cons, List.length_cons, List.range_succ_eq_map,
        sumMap_cons, sumMap_map]
      exact congrArg (f r e + ·) (ih es)

private theorem dot_append (f : Nat → Nat → Nat) (rs tail es : List Nat) :
    dot f (rs ++ tail) es = dot f rs es + dot f tail (es.drop rs.length) := by
  induction rs generalizing es with
  | nil => simp [dot]
  | cons r rest ih =>
    cases es with
    | nil => simp [dot]
    | cons e es =>
      simp only [List.cons_append, dot, List.zipWith_cons_cons, List.sum_cons, List.length_cons,
        List.drop_succ_cons]
      have step := ih es
      unfold dot at step
      omega

private def chainCost (f : Nat → Nat → Nat) (domain : Array Nat) (depth : Nat) (powers : List Nat) : Nat :=
  sumMap (fun pos =>
    sumMap (fun rank =>
      rankFrequency domain.size (depth - 1 - pos) pos rank *
        (powers[pos]?.map (f domain[rank]!)).getD 0) (List.range domain.size)) (List.range depth)

private theorem chainCost_correct (f : Nat → Nat → Nat) (domain : Array Nat) (depth : Nat) (powers : List Nat) :
    chainCost f domain depth powers =
      sumMap (fun parent => dot f parent.residues powers) (chainChoices domain depth) := by
  unfold chainCost chainChoices
  rw [sumMap_map]
  have length (ranks : List Nat) (mem : ranks ∈ CanonicalHistogram.tuples domain.size depth) :
      ranks.length = depth := ((CanonicalHistogram.mem_tuples _ _ _).mp mem).1
  rw [sumMap_congr _ _ (fun ranks =>
      sumMap (atPosition f (choiceFromRanks domain ranks).residues powers) (List.range depth)) (by
        intro ranks mem
        rw [dot_positions]
        simp [choiceFromRanks, length ranks mem])]
  rw [sumMap_swap (fun ranks pos => atPosition f (choiceFromRanks domain ranks).residues powers pos)
    (CanonicalHistogram.tuples domain.size depth) (List.range depth)]
  apply sumMap_congr
  intro pos mem
  have inside := List.mem_range.mp mem
  have arith : depth - 1 - pos + 1 + pos = depth := by omega
  let score (rank : Nat) := (powers[pos]?.map (f domain[rank]!)).getD 0
  have weighted := weightedRank_correct domain.size (depth - 1 - pos) pos score
  rw [arith] at weighted
  simp only [rankFrequency_correct]
  rw [← weighted]
  apply sumMap_congr
  intro ranks inTuples
  rw [show atPosition f (choiceFromRanks domain ranks).residues powers pos =
      (ranks[depth - 1 - pos]?.map score).getD 0 from ?_]
  unfold atPosition choiceFromRanks
  simp only [List.getElem?_map, Option.map_map, Function.comp_def]
  rw [List.getElem?_reverse' (show pos + (depth - 1 - pos) + 1 = ranks.length by
    rw [length ranks inTuples]; omega)]

private def acrossChains (f : Nat → Nat → Nat) : List (Array Nat × Nat) → List Nat → Nat × Nat
  | [], _ => (1, 0)
  | (domain, depth) :: rest, powers =>
    let later := acrossChains f rest (powers.drop depth)
    let parents := countTuples domain.size depth
    (parents * later.1, chainCost f domain depth powers * later.1 + parents * later.2)

private theorem acrossChains_correct (f : Nat → Nat → Nat) (slices : List (Array Nat × Nat))
    (powers : List Nat) :
    let parents := cartesian (CanonicalVisitCounts.choicesFor slices)
    acrossChains f slices powers =
      (parents.length, sumMap (fun parts => dot f (parts.flatMap ParentChoice.residues) powers) parents) := by
  induction slices generalizing powers with
  | nil => simp [acrossChains, CanonicalVisitCounts.choicesFor, cartesian, dot]
  | cons slice rest ih =>
    obtain ⟨domain, depth⟩ := slice
    simp only [acrossChains, ih, CanonicalVisitCounts.choicesFor, List.map_cons, cartesian,
      countTuples_correct, List.length_flatMap, sumMap_flatMap]
    let tails := cartesian (CanonicalVisitCounts.choicesFor rest)
    simp only [List.length_map, sumMap_map]
    change
      (multiplicity domain.size depth * tails.length,
        chainCost f domain depth powers * tails.length + multiplicity domain.size depth *
          sumMap (fun parts => dot f (parts.flatMap ParentChoice.residues) (powers.drop depth)) tails) =
      (sumMap (fun _ => tails.length) (chainChoices domain depth),
        sumMap (fun parent => sumMap (fun ps => dot f ((parent :: ps).flatMap ParentChoice.residues) powers)
          tails) (chainChoices domain depth))
    rw [chainCost_correct, sumMap_const, CanonicalVisitCounts.replay_parent_count]
    congr 1
    have splitCosts :
        sumMap (fun parent => sumMap (fun ps => dot f ((parent :: ps).flatMap ParentChoice.residues) powers)
          tails) (chainChoices domain depth) =
        sumMap (fun parent => sumMap (fun ps => dot f parent.residues powers +
          dot f (ps.flatMap ParentChoice.residues) (powers.drop depth)) tails) (chainChoices domain depth) := by
      apply sumMap_congr
      intro parent mem
      obtain ⟨ranks, present, rfl⟩ := List.mem_map.mp mem
      have len : (choiceFromRanks domain ranks).residues.length = depth := by
        simpa [choiceFromRanks] using ((CanonicalHistogram.mem_tuples _ _ _).mp present).1
      simp only [List.flatMap_cons, dot_append, len]
    rw [splitCosts]
    simp only [sumMap_add, sumMap_const, sumMap_scale, CanonicalVisitCounts.replay_parent_count]
    rw [Nat.mul_comm tails.length]

private def miss (table : PowerTable) (residue exponent : Nat) : Nat :=
  if table[(residue, exponent)]?.isSome then 0 else 1

private theorem cachedPower_miss (modulus : Nat) (table : PowerTable) (key : Nat × Nat) :
    (cachedPower modulus table key).2.evaluations = miss table key.1 key.2 := by
  cases key with
  | mk residue exponent =>
    cases h : table[(residue, exponent)]? <;> simp [cachedPower, miss, h]

private theorem foldTerm_misses (modulus : Nat) (table : PowerTable) (keys : List (Nat × Nat))
    (start : Nat × PowerUse) :
    (keys.foldl (fun (acc, used) key =>
      let (power, use) := cachedPower modulus table key
      (acc * power % modulus, used.add use)) start).2.evaluations =
      start.2.evaluations + sumMap (fun key => miss table key.1 key.2) keys := by
  induction keys generalizing start with
  | nil => simp
  | cons key rest ih =>
    rw [List.foldl_cons, ih]
    simp [PowerUse.add, cachedPower_miss, Nat.add_assoc]

private theorem dot_zip (f : Nat → Nat → Nat) (rs es : List Nat) :
    sumMap (fun key : Nat × Nat => f key.1 key.2) (rs.zip es) = dot f rs es := by
  induction rs generalizing es with
  | nil => simp [dot]
  | cons r rest ih =>
    cases es with
    | nil => simp [dot]
    | cons e es =>
      simp only [List.zip_cons_cons, sumMap_cons, ih, dot, List.zipWith_cons_cons, List.sum_cons]

private theorem cachedTerm_misses (modulus : Nat) (table : PowerTable) (term : PreparedTerm)
    (residues : List Nat) :
    (cachedTerm modulus table residues term).2.evaluations = dot (miss table) residues term.assignedPowers := by
  simp only [cachedTerm, foldTerm_misses, dot_zip, Nat.zero_add]

private theorem foldCoefficients_misses (modulus : Nat) (table : PowerTable) (terms : List PreparedTerm)
    (residues : List Nat) (start : Std.HashMap (List Nat) Nat × PowerUse) :
    (terms.foldl (fun (coefficients, used) term =>
      let (value, use) := cachedTerm modulus table residues term
      (addCoefficient modulus coefficients term.bucket value, used.add use)) start).2.evaluations =
      start.2.evaluations + sumMap (fun term => dot (miss table) residues term.assignedPowers) terms := by
  induction terms generalizing start with
  | nil => simp
  | cons term rest ih =>
    rw [List.foldl_cons, ih]
    simp [PowerUse.add, cachedTerm_misses, Nat.add_assoc]

private theorem evalSupport_misses (modulus : Nat) (table : PowerTable) (terms : List PreparedTerm)
    (residues : List Nat) :
    (evalSupport modulus (some table) terms residues).2.evaluations =
      sumMap (fun term => dot (miss table) residues term.assignedPowers) terms := by
  simp only [evalSupport, cachedCoefficients, foldCoefficients_misses, Nat.zero_add]

private theorem visit_misses (modulus : Nat) (table : PowerTable) (terms : List PreparedTerm)
    (edges : List Nat) (prior : List ParentChoice) (choices : List (List ParentChoice)) (start : RowResult) :
    (visit modulus (some table) terms edges prior start choices).used.evaluations =
      start.used.evaluations + sumMap (fun parts =>
        sumMap (fun term => dot (miss table) (parts.flatMap ParentChoice.residues) term.assignedPowers) terms)
        (parentLists prior choices) := by
  induction choices generalizing prior start with
  | nil =>
    simp [visit, parentLists, PowerUse.add, evalSupport_misses]
  | cons choices rest ih =>
    simp only [visit, parentLists]
    induction choices generalizing start with
    | nil => simp
    | cons first tail step =>
      simp only [List.foldl_cons, step, ih, List.flatMap_cons, sumMap_append, Nat.add_assoc]

abbrev PowerKey := Nat × Nat

private def rowScore (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat)
    (score : Nat → Nat → Nat) : Nat :=
  if edges.isEmpty || poly.domains.any (·.isEmpty) then 0
  else
    let slices := replaySlices poly chains depths
    let assigned := (chains.zip depths).flatMap (fun (axes, depth) => axes.take depth)
    sumMap (fun (powers, _) => (acrossChains score slices (assigned.map (fun i => powers[i]!))).2)
      poly.terms

/-- Count missing residue–exponent keys by position and raw-rank multiplicity. -/
def rowMisses (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat)
    (table : PowerTable) : Nat :=
  rowScore poly chains depths edges (miss table)

abbrev LookupBins := List (PowerKey × Nat)

def scoreBins (score : PowerKey → Nat) (bins : LookupBins) : Nat :=
  sumMap (fun (key, mass) => mass * score key) bins

theorem scoreBins_append (score : PowerKey → Nat) (left right : LookupBins) :
    scoreBins score (left ++ right) = scoreBins score left + scoreBins score right :=
  sumMap_append _ _ _

private def chainBins (domain : Array Nat) (depth : Nat) (powers : List Nat) : LookupBins :=
  (List.range depth).flatMap fun pos =>
    match powers[pos]? with
    | none => []
    | some exponent => (List.range domain.size).map fun rank =>
      ((domain[rank]!, exponent), rankFrequency domain.size (depth - 1 - pos) pos rank)

private theorem chainBins_correct (score : PowerKey → Nat) (domain : Array Nat) (depth : Nat)
    (powers : List Nat) :
    scoreBins score (chainBins domain depth powers) = chainCost (fun r e => score (r, e)) domain depth powers := by
  unfold scoreBins chainBins chainCost
  rw [sumMap_flatMap]
  apply sumMap_congr
  intro pos _
  cases power : powers[pos]? with
  | none => simp [power, sumMap_const]
  | some exponent => simp [power, sumMap_map]

private def scaleBins (count : Nat) (bins : LookupBins) : LookupBins :=
  bins.map fun (key, mass) => (key, count * mass)

private theorem scoreBins_scale (score : PowerKey → Nat) (count : Nat) (bins : LookupBins) :
    scoreBins score (scaleBins count bins) = count * scoreBins score bins := by
  simp only [scoreBins, scaleBins, sumMap_map, Nat.mul_assoc, sumMap_scale]

private def chainProductBins : List (Array Nat × Nat) → List Nat → Nat × LookupBins
  | [], _ => (1, [])
  | (domain, depth) :: rest, powers =>
    let later := chainProductBins rest (powers.drop depth)
    let parents := countTuples domain.size depth
    (parents * later.1, scaleBins later.1 (chainBins domain depth powers) ++ scaleBins parents later.2)

private theorem chainProductBins_correct (score : PowerKey → Nat) (slices : List (Array Nat × Nat))
    (powers : List Nat) :
    let result := chainProductBins slices powers
    (result.1, scoreBins score result.2) = acrossChains (fun r e => score (r, e)) slices powers := by
  induction slices generalizing powers with
  | nil => rfl
  | cons first rest ih =>
    obtain ⟨domain, depth⟩ := first
    have firstEq := congrArg Prod.fst (ih (powers.drop depth))
    have secondEq := congrArg Prod.snd (ih (powers.drop depth))
    dsimp only at firstEq secondEq
    simp only [chainProductBins, acrossChains, firstEq]
    rw [scoreBins_append, scoreBins_scale, scoreBins_scale, chainBins_correct, secondEq]
    rw [Nat.mul_comm (acrossChains (fun r e => score (r, e)) rest (powers.drop depth)).1]

/-- A weighted key list for a replayed row. It has one entry per term, position, and possible raw rank. -/
def rowLookupBins (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat) : LookupBins :=
  if edges.isEmpty || poly.domains.any (·.isEmpty) then []
  else
    let slices := replaySlices poly chains depths
    let assigned := (chains.zip depths).flatMap (fun (axes, depth) => axes.take depth)
    poly.terms.flatMap fun (powers, _) => (chainProductBins slices (assigned.map (fun i => powers[i]!))).2

private theorem rowLookupBins_score (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat)
    (score : PowerKey → Nat) :
    scoreBins score (rowLookupBins poly chains depths edges) =
      rowScore poly chains depths edges (fun r e => score (r, e)) := by
  by_cases idle : (edges.isEmpty || poly.domains.any (·.isEmpty)) = true
  · simp [rowLookupBins, rowScore, idle, scoreBins]
  · simp only [rowLookupBins, rowScore, idle, Bool.false_eq_true, ↓reduceIte, scoreBins, sumMap_flatMap]
    apply sumMap_congr
    rintro ⟨powers, coefficient⟩ _
    exact congrArg Prod.snd (chainProductBins_correct score _ _)

/-- The declarative lookup stream used to state exact per-key frequencies. -/
def replayLookupKeys (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat) :
    List PowerKey :=
  if edges.isEmpty || poly.domains.any (·.isEmpty) then []
  else
    let slices := replaySlices poly chains depths
    let assigned := (chains.zip depths).flatMap (fun (axes, depth) => axes.take depth)
    (cartesian (CanonicalVisitCounts.choicesFor slices)).flatMap fun parts =>
      poly.terms.flatMap fun (powers, _) =>
        (parts.flatMap ParentChoice.residues).zip (assigned.map (fun i => powers[i]!))

theorem rowLookupBins_frequency (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat)
    (key : PowerKey) :
    CanonicalHistogram.massAt key (rowLookupBins poly chains depths edges) =
      (replayLookupKeys poly chains depths edges).count key := by
  let indicator (candidate : PowerKey) := if candidate = key then 1 else 0
  have score (bins : LookupBins) : scoreBins indicator bins = CanonicalHistogram.massAt key bins := by
    induction bins with
    | nil => rfl
    | cons bin tail ih =>
      obtain ⟨target, mass⟩ := bin
      by_cases equal : target = key <;>
        simp [scoreBins, indicator, CanonicalHistogram.massAt, equal, ← ih]
  have count (keys : List PowerKey) : sumMap indicator keys = keys.count key := by
    induction keys with
    | nil => rfl
    | cons first rest ih =>
      simp only [sumMap_cons, List.count_cons, ih]
      by_cases equal : first = key
      · subst first
        simp [indicator, Nat.add_comm]
      · simp [indicator, equal, Ne.symm equal]
  rw [← score, rowLookupBins_score, ← count]
  by_cases idle : (edges.isEmpty || poly.domains.any (·.isEmpty)) = true
  · simp [rowScore, replayLookupKeys, idle]
  · simp only [rowScore, replayLookupKeys, idle, Bool.false_eq_true, ↓reduceIte, sumMap_flatMap, dot_zip]
    rw [sumMap_swap]
    apply sumMap_congr
    rintro ⟨powers, coefficient⟩ _
    refine (congrArg Prod.snd (acrossChains_correct (fun r e => indicator (r, e)) _ _)).trans ?_
    apply sumMap_congr
    intro parts _
    exact (dot_zip (fun r e => indicator (r, e)) _ _).symm

def missKey (table : PowerTable) (key : PowerKey) : Nat :=
  if table[key]?.isSome then 0 else 1

theorem rowLookupBins_misses (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat)
    (table : PowerTable) :
    scoreBins (missKey table) (rowLookupBins poly chains depths edges) = rowMisses poly chains depths edges table :=
  rowLookupBins_score poly chains depths edges (missKey table)

theorem rowMisses_correct (poly : Polynomial) (chains : List (List Nat)) (depths edges : List Nat)
    (table : PowerTable) :
    rowMisses poly chains depths edges table =
      (replayRow poly chains depths edges (some table)).2.powerEvaluations := by
  by_cases stopped : (edges.isEmpty || poly.domains.any (·.isEmpty)) = true
  · simp [rowMisses, rowScore, replayRow, stopped]
  · simp only [rowMisses, rowScore, replayRow, stopped, ↓reduceIte, Option.isSome_some]
    let slices := replaySlices poly chains depths
    let assigned := (chains.zip depths).flatMap (fun (axes, depth) => axes.take depth)
    have sameChoices :
        ((chains.zip depths).map (fun (chain, n) => chainChoices poly.domains[chain.headD 0]! n)) =
          CanonicalVisitCounts.choicesFor slices := by
      simp [CanonicalVisitCounts.choicesFor, slices, replaySlices, List.map_map, Function.comp_def]
    rw [sameChoices, visit_misses, parentLists_cartesian]
    simp only [List.reverse_nil, List.nil_append, List.map_id_fun', Nat.zero_add]
    rw [sumMap_swap]
    simp only [projectTerms, sumMap_map]
    apply sumMap_congr
    rintro ⟨powers, coefficient⟩ _
    exact congrArg Prod.snd (acrossChains_correct (miss table) slices (assigned.map (fun i => powers[i]!)))

#print axioms rowMisses_correct

abbrev PowerPlan := Std.HashMap (Nat × Nat) Unit

def planPowers (poly : Polynomial) (axes : List Nat) (limit : Nat) : PowerPlan :=
  buildPowerEntries poly axes limit (fun _ => ())

theorem planPowers_bound (poly : Polynomial) (axes : List Nat) (limit : Nat) :
    (planPowers poly axes limit).size ≤ limit :=
  buildPowerEntries_bound poly axes limit _

private def evaluatedEntries (modulus : Nat) (plan : PowerPlan) : List ((Nat × Nat) × Nat) :=
  plan.keys.map fun key => (key, ProjectiveBatch.powMod modulus key.1 key.2)

def materialize (modulus : Nat) (plan : PowerPlan) : PowerTable :=
  Std.HashMap.ofList (evaluatedEntries modulus plan)

private theorem evaluatedEntries_unique (modulus : Nat) (plan : PowerPlan) :
    (evaluatedEntries modulus plan).Pairwise (fun a b => (a.1 == b.1) = false) := by
  simpa [evaluatedEntries, List.pairwise_map] using Std.HashMap.distinct_keys (m := plan)

theorem materialize_size (modulus : Nat) (plan : PowerPlan) :
    (materialize modulus plan).size = plan.size := by
  rw [materialize, Std.HashMap.size_ofList (evaluatedEntries_unique modulus plan)]
  simp [evaluatedEntries, Std.HashMap.length_keys]

theorem materialize_contains (modulus : Nat) (plan : PowerPlan) (key : PowerKey) :
    (materialize modulus plan).contains key = plan.contains key := by
  rw [materialize, Std.HashMap.contains_ofList]
  simp only [evaluatedEntries, List.map_map, Function.comp_def, List.map_id_fun']
  apply Bool.eq_iff_iff.mpr
  simp only [List.contains_iff_mem, id_eq, Std.HashMap.mem_keys]
  rfl

theorem materialize_sound (modulus : Nat) (plan : PowerPlan) :
    PowerTableSound modulus (materialize modulus plan) := by
  intro key value found
  by_cases mem : key ∈ plan.keys
  · have included : (key, ProjectiveBatch.powMod modulus key.1 key.2) ∈ evaluatedEntries modulus plan :=
      List.mem_map.mpr ⟨key, mem, rfl⟩
    have eval : (materialize modulus plan)[key]? = some (ProjectiveBatch.powMod modulus key.1 key.2) :=
      Std.HashMap.getElem?_ofList_of_mem (by simp) (evaluatedEntries_unique modulus plan) included
    exact Option.some.inj (found.symm.trans eval)
  · have absent : ((evaluatedEntries modulus plan).map Prod.fst).contains key = false := by
      simpa [evaluatedEntries, List.map_map, Function.comp_def] using mem
    rw [materialize, Std.HashMap.getElem?_ofList_of_contains_eq_false absent] at found
    contradiction

#print axioms materialize_sound

end CachedReplayBudget
