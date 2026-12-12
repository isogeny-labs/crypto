import PrefixOrderReplay
import DirectReplayProof

namespace PrefixOrderReplay

open DirectOrderReplay

private theorem perm_of_nodup_mem {α : Type} [DecidableEq α] (left right : List α)
    (l : left.Nodup) (r : right.Nodup) (mem : ∀ x, x ∈ left ↔ x ∈ right) :
    left.Perm right := by
  apply List.perm_iff_count.mpr
  intro key
  rw [count_of_nodup key left l, count_of_nodup key right r]
  simp [mem key]

private theorem map_entries_unique (map : Coefficients) : map.toList.Nodup := by
  apply (Std.HashMap.distinct_keys_toList (m := map)).imp
  intro a b different equal
  simp [equal] at different

private def withoutKey (rows : List Entry) (key : List Nat) : List Entry :=
  rows.filter (fun entry => entry.1 != key)

private theorem insert_entries (map : Coefficients) (key : List Nat) (value : Nat) :
    (map.insert key value).toList.Perm ((key, value) :: withoutKey map.toList key) := by
  apply perm_of_nodup_mem
  · exact map_entries_unique _
  · simp only [List.nodup_cons]
    exact ⟨by simp [withoutKey], (map_entries_unique map).filter _⟩
  · rintro ⟨other, c⟩
    by_cases same : key = other
    · subst other
      simp [Std.HashMap.getElem?_insert, withoutKey, eq_comm]
    · simp [Std.HashMap.getElem?_insert, withoutKey, same, Ne.symm same]

private def weighted (weight : List Nat → Nat) (rows : List Entry) : Nat :=
  (rows.map (fun entry => entry.2 * weight entry.1)).sum

private theorem weighted_cons (weight : List Nat → Nat) (entry : Entry) (rest : List Entry) :
    weighted weight (entry :: rest) = entry.2 * weight entry.1 + weighted weight rest := rfl

private theorem perm_sum {a b : List Nat} (order : a.Perm b) : a.sum = b.sum := by
  induction order with
  | nil => rfl
  | cons x _ ih => simp [ih]
  | swap x y tail => simp [Nat.add_assoc, Nat.add_left_comm]
  | trans _ _ h1 h2 => exact h1.trans h2

private theorem weighted_perm {a b : List Entry} (perm : a.Perm b) (weight : List Nat → Nat) :
    weighted weight a = weighted weight b :=
  perm_sum (perm.map (fun entry => entry.2 * weight entry.1))

private theorem weighted_old (map : Coefficients) (key : List Nat) (weight : List Nat → Nat) :
    weighted weight map.toList =
      map[key]?.getD 0 * weight key + weighted weight (withoutKey map.toList key) := by
  cases old : map[key]? with
  | none =>
    have filtered : withoutKey map.toList key = map.toList := by
      apply List.filter_eq_self.mpr
      rintro ⟨k, c⟩ mem
      have present := Std.HashMap.mem_toList_iff_getElem?_eq_some.mp mem
      have neq : k ≠ key := by
        intro eq
        subst k
        simp [old] at present
      simp [neq]
    simp [old, filtered]
  | some value =>
    have unchanged : (map.insert key value).toList.Perm map.toList := by
      apply perm_of_nodup_mem _ _ (map_entries_unique _) (map_entries_unique _)
      rintro ⟨k, c⟩
      by_cases h : key = k
      · subst k
        simp [Std.HashMap.getElem?_insert, old]
      · simp [Std.HashMap.getElem?_insert, h]
    rw [← weighted_perm unchanged weight, weighted_perm (insert_entries map key value) weight]
    simp [weighted, old]

private theorem weighted_addCoefficient (p : Nat) (map : Coefficients) (key : List Nat)
    (value : Nat) (weight : List Nat → Nat) :
    weighted weight (addCoefficient p map key value).toList % p =
      (weighted weight map.toList + value * weight key) % p := by
  rw [addCoefficient, weighted_perm (insert_entries _ _ _) weight, weighted_old map key weight]
  let before := map[key]?.getD 0
  let rest := weighted weight (withoutKey map.toList key)
  change ((before + value) % p * weight key + rest) % p =
    (before * weight key + rest + value * weight key) % p
  have product := Nat.mod_mul_mod (before + value) (weight key) p
  calc
    ((before + value) % p * weight key + rest) % p =
        (((before + value) % p * weight key) % p + rest) % p :=
      (Nat.mod_add_mod _ _ _).symm
    _ = (before * weight key + rest + value * weight key) % p := by
      rw [product, Nat.mod_add_mod, Nat.add_mul]
      congr 1
      omega

private theorem fold_weighted (p : Nat) (map : Coefficients) (rows : List Entry)
    (weight : List Nat → Nat) :
    weighted weight (rows.foldl (fun m (key, value) => addCoefficient p m key value) map).toList % p =
      (weighted weight map.toList + weighted weight rows) % p := by
  induction rows generalizing map with
  | nil => simp [weighted]
  | cons entry rest ih =>
    obtain ⟨key, value⟩ := entry
    rw [List.foldl_cons, ih]
    rw [← Nat.mod_add_mod (weighted weight (addCoefficient p map key value).toList) p,
      weighted_addCoefficient, Nat.mod_add_mod]
    simp [weighted, Nat.add_assoc]

theorem merged_weighted (p : Nat) (rows : List Entry) (weight : List Nat → Nat) :
    weighted weight (mergeRows p rows).toList % p = weighted weight rows % p := by
  have empty : (∅ : Coefficients).toList = [] := List.length_eq_zero_iff.mp (by simp)
  simpa [mergeRows, addPrefixCoefficient, addCoefficient, weighted, empty] using fold_weighted p (∅ : Coefficients) rows weight


private def atKey (target key : List Nat) : Nat := if key = target then 1 else 0

private theorem weighted_lookup (map : Coefficients) (key : List Nat) :
    weighted (atKey key) map.toList = map[key]?.getD 0 := by
  rw [weighted_old map key (atKey key)]
  have zero : weighted (atKey key) (withoutKey map.toList key) = 0 := by
    generalize eq : withoutKey map.toList key = rows
    have all : ∀ pair ∈ rows, pair.1 ≠ key := by
      intro pair mem
      rw [← eq] at mem
      simpa [withoutKey] using (List.mem_filter.mp mem).2
    clear eq
    induction rows with
    | nil => rfl
    | cons entry rest ih =>
      rw [weighted_cons, ih (fun pair h => all pair (by simp [h]))]
      simp [atKey, all entry (by simp)]
  simp [atKey, zero]

private theorem merge_canonical (p : Nat) (rows : List Entry) (key : List Nat) :
    (mergeRows p rows)[key]?.getD 0 % p = (mergeRows p rows)[key]?.getD 0 := by
  have step (m : Coefficients) (items : List Entry) (valid : m[key]?.getD 0 % p = m[key]?.getD 0) :
      (items.foldl (fun out (k, v) => addCoefficient p out k v) m)[key]?.getD 0 % p =
        (items.foldl (fun out (k, v) => addCoefficient p out k v) m)[key]?.getD 0 := by
    induction items generalizing m with
    | nil => exact valid
    | cons entry rest ih =>
      obtain ⟨k,v⟩ := entry
      simp only [List.foldl_cons]
      apply ih
      by_cases eq : k = key <;> simp [addCoefficient, Std.HashMap.getElem?_insert, eq, valid]
  simpa [mergeRows, addPrefixCoefficient, addCoefficient] using step ∅ rows (by simp)

theorem merge_lookup (p : Nat) (rows : List Entry) (key : List Nat) :
    (mergeRows p rows)[key]?.getD 0 = weighted (atKey key) rows % p := by
  have eq := merged_weighted p rows (atKey key)
  rw [weighted_lookup, merge_canonical] at eq
  exact eq

def Agrees (a b : Coefficients) : Prop :=
  ∀ key : List Nat, a[key]?.getD 0 = b[key]?.getD 0

private theorem update_agrees (p : Nat) (prune : Bool) (a b : Coefficients)
    (key : List Nat) (value : Nat) (same : Agrees a b) :
    Agrees (addPrefixCoefficient p prune a key value) (addCoefficient p b key value) := by
  intro query
  by_cases eq : key = query
  · subst query
    by_cases zero : (b[key]?.getD 0 + value) % p = 0
    · cases prune <;> simp [addPrefixCoefficient, addCoefficient, same key, zero]
    · simp [addPrefixCoefficient, addCoefficient, same key, zero]
  · by_cases zero : (a[key]?.getD 0 + value) % p = 0 <;> cases prune <;>
      simp [addPrefixCoefficient, addCoefficient, Std.HashMap.getElem?_insert,
        Std.HashMap.getElem?_erase, eq, zero, same query]

theorem mergeRows_pruning_sound (p : Nat) (rows : List Entry) (prune : Bool) :
    Agrees (mergeRows p rows prune) (mergeRows p rows) := by
  have fold (items : List Entry) (a b : Coefficients) (same : Agrees a b) :
      Agrees (items.foldl (fun out (key, value) => addPrefixCoefficient p prune out key value) a)
        (items.foldl (fun out (key, value) => addCoefficient p out key value) b) := by
    induction items generalizing a b with
    | nil => exact same
    | cons entry rest ih =>
      obtain ⟨key, value⟩ := entry
      exact ih _ _ (update_agrees p prune a b key value same)
  simpa [mergeRows, addPrefixCoefficient, addCoefficient] using fold rows ∅ ∅ (fun _ => rfl)

def ZeroFree (map : Coefficients) : Prop :=
  ∀ key : List Nat, map[key]? ≠ some 0

private theorem update_zeroFree (p : Nat) (map : Coefficients) (key : List Nat) (value : Nat)
    (sparse : ZeroFree map) : ZeroFree (addPrefixCoefficient p true map key value) := by
  intro query
  by_cases equal : key = query
  · subst query
    by_cases zero : (map[key]?.getD 0 + value) % p = 0 <;>
      simp [addPrefixCoefficient, zero]
  · by_cases zero : (map[key]?.getD 0 + value) % p = 0 <;>
      simpa [addPrefixCoefficient, Std.HashMap.getElem?_insert,
        Std.HashMap.getElem?_erase, equal, zero] using sparse query

theorem mergeRows_zeroFree (p : Nat) (rows : List Entry) :
    ZeroFree (mergeRows p rows true) := by
  have fold (items : List Entry) (map : Coefficients) (sparse : ZeroFree map) :
      ZeroFree (items.foldl (fun out (key, value) => addPrefixCoefficient p true out key value) map) := by
    induction items generalizing map with
    | nil => exact sparse
    | cons entry rest ih =>
      obtain ⟨key, value⟩ := entry
      exact ih _ (update_zeroFree p map key value sparse)
  exact fold rows ∅ (by intro key; simp)

-- A zero bucket may disappear and be recreated by a later summand.
#guard
  let cancelled := mergeRows 5 [([1], 2), ([1], 3)] true
  cancelled[[1]]?.isNone && (addPrefixCoefficient 5 true cancelled [1] 4)[[1]]? == some 4

private theorem weighted_remove_zeros (weight : List Nat → Nat) (rows : List Entry) :
    weighted weight (rows.filter (fun entry => entry.2 != 0)) = weighted weight rows := by
  induction rows with
  | nil => rfl
  | cons entry rest ih =>
    by_cases h : entry.2 = 0 <;> simp [weighted_cons, h, ih]

private theorem nonzero_entries_perm (a b : Coefficients) (same : Agrees a b) :
    (a.toList.filter (fun row => row.2 != 0)).Perm (b.toList.filter (fun row => row.2 != 0)) := by
  apply perm_of_nodup_mem _ _ ((map_entries_unique a).filter _) ((map_entries_unique b).filter _)
  rintro ⟨key,value⟩
  have forward (x y : Coefficients) (same : x[key]?.getD 0 = y[key]?.getD 0)
      (mem : (key, value) ∈ x.toList.filter (fun entry => entry.2 != 0)) :
      (key, value) ∈ y.toList.filter (fun entry => entry.2 != 0) := by
    have ⟨old, nonzero⟩ := List.mem_filter.mp mem
    have found := Std.HashMap.mem_toList_iff_getElem?_eq_some.mp old
    apply List.mem_filter.mpr
    refine ⟨Std.HashMap.mem_toList_iff_getElem?_eq_some.mpr ?_, nonzero⟩
    cases h : y[key]? with
    | none => simp [found, h] at same; simp [same] at nonzero
    | some v => simpa [found, h] using same.symm
  exact ⟨forward a b (same key), forward b a (same key).symm⟩

private theorem weighted_agrees (a b : Coefficients) (same : Agrees a b) (weight : List Nat → Nat) :
    weighted weight a.toList = weighted weight b.toList := by
  rw [← weighted_remove_zeros weight a.toList, ← weighted_remove_zeros weight b.toList]
  exact weighted_perm (nonzero_entries_perm a b same) weight

theorem surviving_agrees (a b : Coefficients) (same : Agrees a b) :
    surviving a = surviving b := by
  simp only [surviving, Std.HashMap.fold_eq_foldl_toList, beq_iff_eq, count_entries, Nat.zero_add]
  exact (nonzero_entries_perm a b same).length_eq

private def stepWeight (p axis residue : Nat) (target key : List Nat) : Nat :=
  if key.set axis 0 = target then ProjectiveBatch.powMod p residue key[axis]! else 0

private theorem weighted_specialize (p axis residue : Nat) (rows : List Entry) (target : List Nat) :
    weighted (atKey target) (rows.map (specializeEntry p axis residue)) % p =
      weighted (stepWeight p axis residue target) rows % p := by
  induction rows with
  | nil => rfl
  | cons entry rest ih =>
    have term : (specializeEntry p axis residue entry).2 *
        atKey target (specializeEntry p axis residue entry).1 % p =
        entry.2 * stepWeight p axis residue target entry.1 % p := by
      by_cases hit : entry.1.set axis 0 = target <;>
        simp [specializeEntry, projectEntry, atKey, stepWeight, hit]
    simp only [List.map_cons, weighted_cons]
    rw [Nat.add_mod (_ * _) (weighted (atKey target) _), term, ih, ← Nat.add_mod]

theorem specializeMap_merged (p axis residue : Nat) (rows : List Entry) :
    Agrees (specializeMap p axis residue (mergeRows p rows))
      (mergeRows p (rows.map (specializeEntry p axis residue))) := by
  intro target
  rw [specializeMap, merge_lookup, merge_lookup, weighted_specialize, weighted_specialize, merged_weighted]

theorem specializeMap_congr (p axis residue : Nat) (a b : Coefficients) (same : Agrees a b) :
    Agrees (specializeMap p axis residue a) (specializeMap p axis residue b) := by
  intro target
  rw [specializeMap, specializeMap, merge_lookup, merge_lookup, weighted_specialize,
    weighted_specialize, weighted_agrees a b same]

theorem specializeMap_pruning_sound (p axis residue : Nat) (map : Coefficients) (prune : Bool) :
    Agrees (specializeMap p axis residue map prune) (specializeMap p axis residue map) :=
  mergeRows_pruning_sound p _ prune

theorem specialize_pruned_parent (p axis residue : Nat) (rows : List Entry) :
    Agrees (specializeMap p axis residue (mergeRows p rows true) true)
      (mergeRows p (rows.map (specializeEntry p axis residue))) := by
  intro key
  exact (specializeMap_pruning_sound p axis residue _ true key).trans
    ((specializeMap_congr p axis residue _ _ (mergeRows_pruning_sound p rows true) key).trans
      (specializeMap_merged p axis residue rows key))

theorem directMap_extend (poly : Polynomial) (prior : Assignment) (choice : Nat × Nat) :
    Agrees (specializeMap poly.modulus choice.1 (coordinate poly choice) (directMap poly prior))
      (directMap poly (prior ++ [choice])) := by
  have rows : directRows poly (prior ++ [choice]) =
      (directRows poly prior).map (specializeEntry poly.modulus choice.1 (coordinate poly choice)) := by
    simp [directRows, List.foldl_append, List.map_map, Function.comp_def]
  rw [directMap, directMap, rows]
  exact specializeMap_merged _ _ _ _

theorem evaluateEntry_correct (p axis residue : Nat) (powers : Option PowerTable) (entry : Entry)
    (verified : DirectOrderReplay.CacheSound p powers) :
    (evaluateEntry p axis residue powers entry).1 = specializeEntry p axis residue entry := by
  cases powers with
  | none => rfl
  | some table =>
    change projectEntry p axis (cachedPower p table (residue, entry.1[axis]!)).1 entry = _
    rw [cachedPower_correct _ _ _ verified]
    rfl

private theorem mergeEvaluated_first {α : Type} (p : Nat) (prune : Bool) (items : List α)
    (evaluate : α → Entry × PowerUse) :
    (mergeEvaluated p prune items evaluate).1 = mergeRows p (items.map (fun x => (evaluate x).1)) prune := by
  let step (acc : Coefficients × PowerUse) (item : α) :=
    let (entry, use) := evaluate item
    (addPrefixCoefficient p prune acc.1 entry.1 entry.2, acc.2.add use)
  have projected := fold_first step
    (fun map item => addPrefixCoefficient p prune map (evaluate item).1.1 (evaluate item).1.2)
    (fun _ _ => rfl) items ({}, {})
  simpa [mergeEvaluated, mergeRows, List.foldl_map, step] using projected

theorem specializeMapWith_correct (p axis residue : Nat) (input : Coefficients) (prune : Bool)
    (powers : Option PowerTable) (verified : DirectOrderReplay.CacheSound p powers) :
    (specializeMapWith p axis residue input prune powers).1 = specializeMap p axis residue input prune := by
  simp [specializeMapWith, mergeEvaluated_first, specializeMap,
    evaluateEntry_correct p axis residue powers _ verified]

private theorem evaluateAssignment_correct (poly : Polynomial) (assignment : Assignment)
    (powers : Option PowerTable) (entry : Entry) (verified : DirectOrderReplay.CacheSound poly.modulus powers) :
    (evaluateAssignment poly assignment powers entry).1 =
      assignment.foldl (fun current choice =>
        specializeEntry poly.modulus choice.1 (coordinate poly choice) current) entry := by
  let step (acc : Entry × PowerUse) (choice : Nat × Nat) :=
    let (next, use) := evaluateEntry poly.modulus choice.1 (coordinate poly choice) powers acc.1
    (next, acc.2.add use)
  exact fold_first step
    (fun current choice => specializeEntry poly.modulus choice.1 (coordinate poly choice) current)
    (fun acc choice => evaluateEntry_correct poly.modulus choice.1 (coordinate poly choice) powers acc.1
      verified) assignment (entry, {})

theorem directMapWith_correct (poly : Polynomial) (assignment : Assignment) (prune : Bool)
    (powers : Option PowerTable) (verified : DirectOrderReplay.CacheSound poly.modulus powers) :
    (directMapWith poly assignment prune powers).1 = directMap poly assignment prune := by
  simp [directMapWith, mergeEvaluated_first, directMap, directRows,
    evaluateAssignment_correct poly assignment powers _ verified]

private def requests (work : PowerUse) : Nat := work.evaluations + work.hits

private theorem requests_add (a b : PowerUse) :
    requests (a.add b) = requests a + requests b := by
  dsimp [requests, PowerUse.add]
  omega

theorem evaluateEntry_requests (p axis residue : Nat) (powers : Option PowerTable) (entry : Entry) :
    requests (evaluateEntry p axis residue powers entry).2 = 1 := by
  cases powers with
  | none => rfl
  | some table =>
    unfold evaluateEntry cachedPower
    dsimp only
    split <;> rfl

private theorem fold_requests {α β : Type} (step : α × PowerUse → β → α × PowerUse)
    (perItem : Nat) (one : ∀ acc item, requests (step acc item).2 = requests acc.2 + perItem)
    (items : List β) (initial : α × PowerUse) :
    requests (items.foldl step initial).2 = requests initial.2 + items.length * perItem := by
  induction items generalizing initial with
  | nil => simp
  | cons head tail ih =>
    simp only [List.foldl_cons, ih, one, List.length_cons, Nat.succ_mul]
    omega

private theorem mergeEvaluated_requests {α : Type} (p : Nat) (prune : Bool) (items : List α)
    (evaluate : α → Entry × PowerUse) (perItem : Nat)
    (count : ∀ item, requests (evaluate item).2 = perItem) :
    requests (mergeEvaluated p prune items evaluate).2 = items.length * perItem := by
  unfold mergeEvaluated
  rw [fold_requests _ perItem]
  · simp [requests]
  · intro acc item
    change requests (acc.2.add (evaluate item).2) = _
    rw [requests_add, count]

theorem specializeMapWith_requests (p axis residue : Nat) (input : Coefficients) (prune : Bool)
    (powers : Option PowerTable) :
    requests (specializeMapWith p axis residue input prune powers).2 = input.size := by
  unfold specializeMapWith
  rw [mergeEvaluated_requests _ _ _ _ 1 (evaluateEntry_requests p axis residue powers)]
  simp

theorem directMapWith_requests (poly : Polynomial) (assignment : Assignment) (prune : Bool)
    (powers : Option PowerTable) :
    requests (directMapWith poly assignment prune powers).2 = poly.terms.length * assignment.length := by
  apply mergeEvaluated_requests
  intro term
  unfold evaluateAssignment
  rw [fold_requests _ 1]
  · simp [requests]
  · intro acc choice
    change requests (acc.2.add (evaluateEntry poly.modulus choice.1
      (coordinate poly choice) powers acc.1).2) = _
    rw [requests_add, evaluateEntry_requests]

def CacheSound (poly : Polynomial) (cache : Cache) : Prop :=
  ∀ key map, cache.maps[key]? = some map → Agrees map (directMap poly key)

theorem emptyCache_sound (poly : Polynomial) : CacheSound poly {} := by
  intro key map found
  simp at found

theorem remember_sound (poly : Polynomial) (limit : Nat) (cache : Cache) (key : Assignment)
    (map : Coefficients) (sound : CacheSound poly cache) (correct : Agrees map (directMap poly key)) :
    CacheSound poly (remember limit cache key map) := by
  unfold remember
  dsimp only
  split
  · exact sound
  · intro query value found
    by_cases h : key = query
    · subst query
      simp [Std.HashMap.getElem?_insert] at found
      cases found
      exact correct
    · apply sound query value
      simpa [Std.HashMap.getElem?_insert, h] using found

theorem remember_bounded (limit : Nat) (cache : Cache) (key : Assignment) (map : Coefficients)
    (bounded : cache.slots ≤ limit) : (remember limit cache key map).slots ≤ limit := by
  unfold remember
  dsimp only
  split
  · exact bounded
  · rename_i space
    simp only [Bool.or_eq_true, decide_eq_true_eq, not_or] at space
    exact Nat.le_of_not_gt space.2

theorem resolve_correct (poly : Polynomial) (cache : Cache) (assignment : Assignment) (prune : Bool)
    (powers : Option PowerTable) (verified : DirectOrderReplay.CacheSound poly.modulus powers)
    (sound : CacheSound poly cache) :
    Agrees (resolve poly cache assignment prune powers).1 (directMap poly assignment) := by
  unfold resolve
  split
  · rename_i choice prior found cached
    obtain ⟨earlier, eq⟩ := List.getLast?_eq_some_iff.mp found
    have drop : assignment.dropLast = earlier := by simp [eq]
    have parent : Agrees prior (directMap poly earlier) := by simpa [drop] using sound _ _ cached
    change Agrees (specializeMapWith poly.modulus choice.1 (coordinate poly choice) prior prune powers).1 _
    rw [specializeMapWith_correct _ _ _ _ _ _ verified]
    intro key
    exact (specializeMap_pruning_sound poly.modulus choice.1 (coordinate poly choice) prior prune key).trans
      ((specializeMap_congr poly.modulus choice.1 (coordinate poly choice) _ _ parent key).trans
        (by simpa [eq] using directMap_extend poly earlier choice key))
  · change Agrees (directMapWith poly assignment prune powers).1 _
    rw [directMapWith_correct _ _ _ _ verified]
    exact mergeRows_pruning_sound poly.modulus _ prune

theorem resolve_zeroFree (poly : Polynomial) (cache : Cache) (assignment : Assignment)
    (powers : Option PowerTable) : ZeroFree (resolve poly cache assignment true powers).1 := by
  unfold resolve
  split
  · simp only [specializeMapWith, mergeEvaluated_first]
    exact mergeRows_zeroFree _ _
  · simp only [directMapWith, mergeEvaluated_first]
    exact mergeRows_zeroFree _ _

#print axioms mergeRows_pruning_sound
#print axioms mergeRows_zeroFree
#print axioms specializeMap_pruning_sound
#print axioms specialize_pruned_parent
#print axioms merged_weighted
#print axioms specializeMap_merged
#print axioms directMap_extend
#print axioms remember_bounded
#print axioms specializeMapWith_correct
#print axioms directMapWith_correct
#print axioms specializeMapWith_requests
#print axioms directMapWith_requests
#print axioms resolve_correct
#print axioms resolve_zeroFree


def CacheInvariant (poly : Polynomial) (limit : Nat) (cache : Cache) : Prop :=
  CacheSound poly cache ∧ cache.entries ≤ cache.slots ∧ cache.slots ≤ limit

theorem emptyCache_invariant (poly : Polynomial) (limit : Nat) : CacheInvariant poly limit {} :=
  ⟨emptyCache_sound poly, Nat.le_refl _, Nat.zero_le _⟩

private theorem remember_charged (limit : Nat) (cache : Cache) (key : Assignment) (map : Coefficients)
    (counts : cache.entries ≤ cache.slots) :
    (remember limit cache key map).entries ≤ (remember limit cache key map).slots := by
  unfold remember
  dsimp only
  split
  · exact counts
  · dsimp only
    omega

theorem visit_invariant (poly : Polynomial) (limit : Nat) (prune : Bool) (powers : Option PowerTable)
    (verified : DirectOrderReplay.CacheSound poly.modulus powers) (edges axes : List Nat)
    (choices : List (List ParentChoice)) (prior : List ParentChoice) (initial : RowResult)
    (safe : CacheInvariant poly limit initial.cache) :
    CacheInvariant poly limit (visit poly limit prune powers edges axes prior initial choices).cache := by
  induction choices generalizing prior initial with
  | nil =>
    let assignment := axes.zip (prior.reverse.flatMap ParentChoice.ranks)
    let map := (resolve poly initial.cache assignment prune powers).1
    change CacheInvariant poly limit (remember limit initial.cache assignment map)
    exact ⟨remember_sound poly limit initial.cache assignment map safe.1
      (resolve_correct poly initial.cache assignment prune powers verified safe.1),
      remember_charged limit initial.cache assignment map safe.2.1,
      remember_bounded limit initial.cache assignment map safe.2.2⟩
  | cons chain rest ih =>
    simp only [visit]
    induction chain generalizing initial with
    | nil => exact safe
    | cons parent tail step => exact step _ (ih (parent :: prior) initial safe)

theorem replayRow_invariant (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (limit : Nat) (cache : Cache) (prune : Bool) (powers : Option PowerTable)
    (verified : DirectOrderReplay.CacheSound poly.modulus powers) (safe : CacheInvariant poly limit cache) :
    CacheInvariant poly limit (replayRow poly chains counts edges limit cache prune powers).cache := by
  unfold replayRow
  dsimp only
  split
  · exact safe
  · exact visit_invariant _ _ _ _ verified _ _ _ _ _ safe

private theorem visit_length (poly : Polynomial) (limit : Nat) (prune : Bool) (powers : Option PowerTable) (edges axes : List Nat)
    (choices : List (List ParentChoice)) (prior : List ParentChoice) (result : RowResult)
    (len : result.weights.length = edges.length) :
    (visit poly limit prune powers edges axes prior result choices).weights.length = edges.length := by
  induction choices generalizing prior result with
  | nil => simp [visit, List.length_zipWith, len]
  | cons chain rest ih =>
    simp only [visit]
    induction chain generalizing result with
    | nil => exact len
    | cons parent tail step => exact step _ (ih (parent :: prior) result len)

def directParentWork (poly : Polynomial) (axes : List Nat) (edge : Nat)
    (parents : List ParentChoice) : Nat :=
  surviving (directMap poly (axes.zip (parents.flatMap ParentChoice.ranks))) * widthAt parents edge

/-- Each visited parent contributes exactly its direct support for each eligible child. -/
theorem visit_weight_correct (poly : Polynomial) (limit : Nat) (prune : Bool) (powers : Option PowerTable)
    (verified : DirectOrderReplay.CacheSound poly.modulus powers) (edges axes : List Nat)
    (choices : List (List ParentChoice)) (prior : List ParentChoice) (initial : RowResult)
    (safe : CacheInvariant poly limit initial.cache) (len : initial.weights.length = edges.length)
    (slot j : Nat) (edge : edges[slot]? = some j) :
    (visit poly limit prune powers edges axes prior initial choices).weights[slot]?.getD 0 =
      initial.weights[slot]?.getD 0 +
        ((parentLists prior choices).map (directParentWork poly axes j)).sum := by
  induction choices generalizing prior initial with
  | nil =>
    have resolved := surviving_agrees _ _
      (resolve_correct poly initial.cache (axes.zip (prior.reverse.flatMap ParentChoice.ranks)) prune powers verified safe.1)
    obtain ⟨inside, _⟩ := List.getElem?_eq_some_iff.mp edge
    have valid : slot < initial.weights.length := by omega
    have current := List.getElem?_eq_getElem (l := initial.weights) valid
    simp [visit, parentLists, directParentWork, List.getElem?_zipWith, List.getElem?_map, edge, current,
      resolved]
  | cons chain rest ih =>
    simp only [visit, parentLists]
    induction chain generalizing initial with
    | nil => simp
    | cons parent tail step =>
      let next := visit poly limit prune powers edges axes (parent :: prior) initial rest
      have safeNext := visit_invariant poly limit prune powers verified edges axes rest (parent :: prior) initial safe
      have lenNext := visit_length poly limit prune powers edges axes rest (parent :: prior) initial len
      have weightNext := ih (parent :: prior) initial safe len
      change (tail.foldl _ next).weights[slot]?.getD 0 = _
      rw [step next safeNext lenNext]
      simp only [List.flatMap_cons, List.map_append, sum_append]
      rw [show next.weights[slot]?.getD 0 = _ from weightNext, Nat.add_assoc]

theorem raw_rank_choices_unique (domain : Array Nat) (assigned : Nat) :
    ((chainChoices domain assigned).map ParentChoice.ranks).Nodup := by
  simp only [chainChoices, List.map_map, Function.comp_def, choiceFromRanks, List.Nodup,
    List.pairwise_map]
  exact (CanonicalHistogram.tuples_nodup domain.size assigned).imp (fun neq eq =>
    neq (by simpa using congrArg List.reverse eq))

def directRowWork (poly : Polynomial) (chains : List (List Nat)) (counts : List Nat) (j : Nat) : Nat :=
  if poly.domains.any (·.isEmpty) then 0
  else
    let slices := chains.zip counts
    let axes := slices.flatMap (fun (chain, n) => chain.take n)
    let choices := slices.map fun (chain, n) => chainChoices poly.domains[chain.headD 0]! n
    ((parentLists [] choices).map (directParentWork poly axes j)).sum

theorem replayRow_weight_correct (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (limit : Nat) (cache : Cache) (prune : Bool) (powers : Option PowerTable)
    (verified : DirectOrderReplay.CacheSound poly.modulus powers) (safe : CacheInvariant poly limit cache)
    (slot j : Nat) (edge : edges[slot]? = some j) :
    (replayRow poly chains counts edges limit cache prune powers).weights[slot]?.getD 0 =
      directRowWork poly chains counts j := by
  have nonempty : edges.isEmpty = false := by cases edges <;> simp_all
  by_cases emptyDomain : poly.domains.any (·.isEmpty) = true
  · simp [replayRow, directRowWork, emptyDomain, List.getElem?_map, edge]
  · simp only [replayRow, directRowWork, nonempty, Bool.false_or, if_neg emptyDomain]
    rw [visit_weight_correct _ _ _ _ verified _ _ _ _ _ safe (by simp) slot j edge]
    simp [List.getElem?_map, edge]

theorem replayRow_modes_agree (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (limit : Nat) (sparse dense : Cache) (sparseSafe : CacheInvariant poly limit sparse)
    (denseSafe : CacheInvariant poly limit dense) (slot j : Nat) (edge : edges[slot]? = some j) :
    (replayRow poly chains counts edges limit sparse true).weights[slot]?.getD 0 =
      (replayRow poly chains counts edges limit dense false).weights[slot]?.getD 0 :=
  (replayRow_weight_correct poly chains counts edges limit sparse true none trivial sparseSafe slot j edge).trans
    (replayRow_weight_correct poly chains counts edges limit dense false none trivial denseSafe slot j edge).symm

theorem combinedRow_correct (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (limit powerLimit : Nat) (axes : List Nat) (cache : Cache)
    (safe : CacheInvariant poly limit cache) (slot j : Nat) (edge : edges[slot]? = some j) :
    let table := buildPowerTable poly axes powerLimit
    let result := replayRow poly chains counts edges limit cache true (some table)
    result.weights[slot]?.getD 0 = directRowWork poly chains counts j ∧
      CacheInvariant poly limit result.cache ∧ table.size ≤ powerLimit := by
  have valid := buildPowerTable_valid poly axes powerLimit
  exact ⟨replayRow_weight_correct poly chains counts edges limit cache true (some _) valid.1 safe slot j edge,
    replayRow_invariant poly chains counts edges limit cache true (some _) valid.1 safe, valid.2⟩

#print axioms replayRow_invariant
#print axioms raw_rank_choices_unique
#print axioms replayRow_weight_correct
#print axioms replayRow_modes_agree
#print axioms combinedRow_correct

end PrefixOrderReplay
