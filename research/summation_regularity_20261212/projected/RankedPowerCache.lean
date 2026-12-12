import CachedReplayBudget

namespace RankedPowerCache

open CachedReplayBudget (PowerKey PowerPlan scoreBins)
open CanonicalRankMarginals
open CanonicalHistogram (massAt)

abbrev Profile := Std.HashMap PowerKey Nat
open CachedReplayBudget (LookupBins)

def frequency (profile : Profile) (key : PowerKey) : Nat :=
  profile[key]?.getD 0

private def addBin (profile : Profile) (bin : PowerKey × Nat) : Profile :=
  profile.insert bin.1 (frequency profile bin.1 + bin.2)

def profile (bins : LookupBins) : Profile :=
  bins.foldl addBin {}

private theorem foldFrequency (bins : LookupBins) (start : Profile) (key : PowerKey) :
    frequency (bins.foldl addBin start) key = frequency start key + massAt key bins := by
  induction bins generalizing start with
  | nil => simp [massAt]
  | cons bin rest ih =>
    obtain ⟨target, count⟩ := bin
    rw [List.foldl_cons, ih]
    by_cases equal : target = key
    · subst target
      simp [addBin, massAt, frequency, Nat.add_assoc]
    · simp [addBin, massAt, frequency, Std.HashMap.getElem?_insert, equal]

theorem frequency_correct (bins : LookupBins) (key : PowerKey) :
    frequency (profile bins) key = massAt key bins := by
  rw [profile, foldFrequency]
  simp [frequency]

def savings (counts : Profile) (key : PowerKey) : Nat :=
  frequency counts key - 1

private def rankedPool (counts : Profile) : List PowerKey :=
  (counts.keys.filter (fun key => 0 < savings counts key)).mergeSort
    (fun a b => savings counts b ≤ savings counts a)

def rankedKeys (counts : Profile) (capacity : Nat) : List PowerKey :=
  (rankedPool counts).take capacity

def planForKeys (keys : List PowerKey) : PowerPlan :=
  Std.HashMap.ofList (keys.map fun key => (key, ()))

def plan (counts : Profile) (capacity : Nat) : PowerPlan :=
  planForKeys (rankedKeys counts capacity)

private theorem rankedPool_sorted (counts : Profile) :
    (rankedPool counts).Pairwise (fun a b => savings counts b ≤ savings counts a) := by
  unfold rankedPool
  exact (List.sorted_mergeSort (fun _ _ _ ab bc => by simp_all; omega)
    (fun a b => by simp; omega) _).imp (fun h => decide_eq_true_eq.mp h)

private theorem pool_nodup (counts : Profile) : (rankedPool counts).Nodup := by
  unfold rankedPool
  apply (List.mergeSort_perm _ _).nodup_iff.mpr
  apply List.Nodup.sublist List.filter_sublist
  exact (Std.HashMap.distinct_keys (m := counts)).imp (fun h => by simpa using h)

private theorem belongs_to_pool (counts : Profile) (key : PowerKey) :
    key ∈ rankedPool counts ↔ 0 < savings counts key := by
  simp only [rankedPool, List.mem_mergeSort, List.mem_filter, decide_eq_true_eq]
  constructor
  · exact And.right
  · intro positive
    refine ⟨?_, positive⟩
    rw [Std.HashMap.mem_keys]
    by_cases mem : key ∈ counts
    · exact mem
    · have missing : counts[key]? = none := Std.HashMap.getElem?_eq_none mem
      simp [savings, frequency, missing] at positive

private theorem sumMap_perm (f : α → Nat) (a b : List α) (same : a.Perm b) :
    sumMap f a = sumMap f b := by
  induction same with
  | nil => rfl
  | cons _ _ ih => simp [ih]
  | swap x y xs => simp; omega
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

private theorem take_bound (score : α → Nat) (values : List α) (cap ceiling : Nat)
    (bounded : ∀ x ∈ values, score x ≤ ceiling) :
    sumMap score (values.take (cap + 1)) ≤ ceiling + sumMap score (values.take cap) := by
  induction cap generalizing values with
  | zero =>
    cases values with
    | nil => simp
    | cons x xs => simpa using bounded x (by simp)
  | succ cap ih =>
    cases values with
    | nil => simp
    | cons x xs =>
      simp only [List.take_succ_cons, sumMap_cons]
      have rest := ih xs (fun y mem => bounded y (List.mem_cons_of_mem _ mem))
      omega

private theorem take_max_sublist (score : α → Nat) (values subset : List α)
    (included : subset.Sublist values) (sorted : values.Pairwise (fun a b => score b ≤ score a))
    (cap : Nat) (fits : subset.length ≤ cap) :
    sumMap score subset ≤ sumMap score (values.take cap) := by
  induction included generalizing cap with
  | slnil => simp
  | @cons subset tail head included ih =>
    cases cap with
    | zero =>
      have empty := List.length_eq_zero_iff.mp (by omega : subset.length = 0)
      simp [empty]
    | succ cap =>
      obtain ⟨largest, ordered⟩ := List.pairwise_cons.mp sorted
      exact Nat.le_trans (ih ordered (cap + 1) fits) (take_bound score tail cap (score head) largest)
  | @cons₂ subset tail head included ih =>
    cases cap with
    | zero => simp at fits
    | succ cap =>
      have ordered := (List.pairwise_cons.mp sorted).2
      have rest := ih ordered cap (by simpa using fits)
      simpa using Nat.add_le_add_left rest (score head)

private theorem filter_savings (counts : Profile) (keys : List PowerKey) :
    sumMap (savings counts) (keys.filter (fun key => 0 < savings counts key)) = sumMap (savings counts) keys := by
  induction keys with
  | nil => rfl
  | cons key rest ih =>
    by_cases positive : 0 < savings counts key
    · simp [List.filter_cons, positive, ih]
    · simp [List.filter_cons, positive, ih, show savings counts key = 0 by omega]

theorem rankedKeys_best (counts : Profile) (capacity : Nat) (other : List PowerKey)
    (unique : other.Nodup) (fits : other.length ≤ capacity) :
    sumMap (savings counts) other ≤ sumMap (savings counts) (rankedKeys counts capacity) := by
  let positive := other.filter (fun key => 0 < savings counts key)
  let ordered := (rankedPool counts).filter (fun key => positive.contains key)
  have positiveUnique : positive.Nodup := unique.filter _
  have orderedUnique : ordered.Nodup := (pool_nodup counts).filter _
  have same : positive.Perm ordered := by
    apply List.perm_iff_count.mpr
    intro key
    rw [DirectOrderReplay.count_of_nodup _ _ positiveUnique, DirectOrderReplay.count_of_nodup _ _ orderedUnique]
    have together : key ∈ positive ↔ key ∈ ordered := by
      simp only [ordered, List.mem_filter, List.contains_iff_mem]
      exact ⟨fun mem => ⟨(belongs_to_pool counts key).mpr (by
          simpa using (List.mem_filter.mp mem).2), mem⟩, And.right⟩
    simp [together]
  have orderedFits : ordered.length ≤ capacity :=
    same.length_eq ▸ Nat.le_trans (by simpa [positive] using (List.filter_sublist (p := fun key => 0 < savings counts key) (l := other)).length_le) fits
  rw [← filter_savings counts other, sumMap_perm _ _ _ same]
  exact take_max_sublist (savings counts) _ _ List.filter_sublist
    (rankedPool_sorted counts) _ orderedFits

theorem rankedKeys_nodup (counts : Profile) (capacity : Nat) :
    (rankedKeys counts capacity).Nodup :=
  List.Nodup.sublist (List.take_sublist _ _) (pool_nodup counts)

theorem plan_size (counts : Profile) (capacity : Nat) :
    (plan counts capacity).size = (rankedKeys counts capacity).length := by
  rw [plan, planForKeys, Std.HashMap.size_ofList]
  · simp
  · simpa [List.pairwise_map, List.Nodup] using rankedKeys_nodup counts capacity

theorem plan_bound (counts : Profile) (capacity : Nat) : (plan counts capacity).size ≤ capacity := by
  simp [plan_size, rankedKeys, List.length_take, Nat.min_le_left]

#print axioms rankedKeys_best

private def hitScore (keys : List PowerKey) (key : PowerKey) : Nat :=
  if key ∈ keys then 1 else 0

private def missScore (keys : List PowerKey) (key : PowerKey) : Nat :=
  if key ∈ keys then 0 else 1

/-- One preload per key plus the number of lookups outside the table. -/
def staticCost (bins : LookupBins) (keys : List PowerKey) : Nat :=
  keys.length + scoreBins (missScore keys) bins

private theorem hits_misses (bins : LookupBins) (keys : List PowerKey) :
    scoreBins (hitScore keys) bins + scoreBins (missScore keys) bins = scoreBins (fun _ => 1) bins := by
  induction bins with
  | nil => rfl
  | cons item rest ih =>
    obtain ⟨key, count⟩ := item
    by_cases mem : key ∈ keys <;>
      simp only [scoreBins, sumMap_cons, hitScore, missScore, mem, ↓reduceIte, Nat.mul_zero, Nat.mul_one,
        Nat.zero_add] at * <;> omega

private theorem sum_point (keys : List PowerKey) (key : PowerKey) (weight : Nat)
    (unique : keys.Nodup) :
    sumMap (fun x => if key = x then weight else 0) keys = if key ∈ keys then weight else 0 := by
  induction keys with
  | nil => simp
  | cons x rest ih =>
    obtain ⟨fresh, restUnique⟩ := List.nodup_cons.mp unique
    by_cases eq : key = x
    · subst key
      simp [ih restUnique, fresh]
    · simp [ih restUnique, eq]

private theorem massAt_sumMap (bins : LookupBins) (key : PowerKey) :
    massAt key bins = sumMap (fun bin => if bin.1 = key then bin.2 else 0) bins := by
  induction bins with
  | nil => rfl
  | cons bin rest ih => cases bin; simp [massAt, ih]

private theorem hits_sum (bins : LookupBins) (keys : List PowerKey) (unique : keys.Nodup) :
    scoreBins (hitScore keys) bins = sumMap (frequency (profile bins)) keys := by
  unfold scoreBins
  rw [sumMap_congr _ _ (fun bin => sumMap (fun key => if bin.1 = key then bin.2 else 0) keys)
    (by
      rintro ⟨key, count⟩ _
      dsimp only
      rw [sum_point _ _ _ unique]
      by_cases mem : key ∈ keys <;> simp [hitScore, mem]),
    sumMap_swap]
  exact sumMap_congr _ _ _ (fun key _ => by rw [frequency_correct, massAt_sumMap])

private theorem savings_add (counts : Profile) (keys : List PowerKey) :
    sumMap (frequency counts) keys ≤ sumMap (savings counts) keys + keys.length := by
  induction keys with
  | nil => simp
  | cons key rest ih =>
    have localBound : frequency counts key ≤ savings counts key + 1 := by unfold savings; omega
    simp only [sumMap_cons, List.length_cons]
    omega

private theorem savings_add_exact (counts : Profile) (keys : List PowerKey)
    (used : ∀ key ∈ keys, 0 < frequency counts key) :
    sumMap (frequency counts) keys = sumMap (savings counts) keys + keys.length := by
  induction keys with
  | nil => simp
  | cons key rest ih =>
    have localEq : frequency counts key = savings counts key + 1 := by
      have positive := used key (by simp)
      unfold savings
      omega
    simp only [sumMap_cons, List.length_cons, ih (fun k mem => used k (List.mem_cons_of_mem _ mem))]
    omega

theorem rankedCost_eq (bins : LookupBins) (capacity : Nat) :
    let counts := profile bins
    staticCost bins (rankedKeys counts capacity) =
      scoreBins (fun _ => 1) bins - sumMap (savings counts) (rankedKeys counts capacity) := by
  dsimp only
  have hit := hits_misses bins (rankedKeys (profile bins) capacity)
  rw [hits_sum _ _ (rankedKeys_nodup _ _)] at hit
  have gain := savings_add_exact (profile bins) (rankedKeys (profile bins) capacity) (by
    intro key mem
    have positive := (belongs_to_pool (profile bins) key).mp ((List.take_sublist _ _).subset mem)
    unfold savings at positive
    omega)
  unfold staticCost
  omega

theorem staticCost_best (bins : LookupBins) (capacity : Nat) (other : List PowerKey)
    (unique : other.Nodup) (fits : other.length ≤ capacity) :
    staticCost bins (rankedKeys (profile bins) capacity) ≤ staticCost bins other := by
  have hitOther := hits_misses bins other
  have hitRanked := hits_misses bins (rankedKeys (profile bins) capacity)
  rw [hits_sum _ _ unique] at hitOther
  rw [hits_sum _ _ (rankedKeys_nodup _ _)] at hitRanked
  have gainOther := savings_add (profile bins) other
  have gainRanked := savings_add_exact (profile bins) (rankedKeys (profile bins) capacity) (by
    intro key mem
    have positive := (belongs_to_pool (profile bins) key).mp ((List.take_sublist _ _).subset mem)
    unfold savings at positive
    omega)
  have maximum := rankedKeys_best (profile bins) capacity other unique fits
  unfold staticCost
  omega

private theorem plan_contains (counts : Profile) (capacity : Nat) (key : PowerKey) :
    (plan counts capacity).contains key = (rankedKeys counts capacity).contains key := by
  rw [plan, planForKeys, Std.HashMap.contains_ofList]
  simp [List.map_map, Function.comp_def]

theorem powerTableCost (bins : LookupBins) (table : DirectOrderReplay.PowerTable) :
    staticCost bins table.keys = table.size + scoreBins (CachedReplayBudget.missKey table) bins := by
  unfold staticCost
  rw [Std.HashMap.length_keys]
  congr 1
  apply sumMap_congr
  rintro ⟨key, mass⟩ _
  dsimp only [missScore, CachedReplayBudget.missKey]
  have found : key ∈ table.keys ↔ table[key]?.isSome = true := by
    rw [Std.HashMap.mem_keys, ← Std.HashMap.contains_eq_isSome_getElem?]
    rfl
  simp only [found]

theorem materializedCost_eq (bins : LookupBins) (modulus capacity : Nat) :
    let chosen := CachedReplayBudget.materialize modulus (plan (profile bins) capacity)
    chosen.size + scoreBins (CachedReplayBudget.missKey chosen) bins =
      staticCost bins (rankedKeys (profile bins) capacity) := by
  dsimp only
  unfold staticCost
  rw [CachedReplayBudget.materialize_size, plan_size]
  congr 1
  apply sumMap_congr
  rintro ⟨key, mass⟩ _
  dsimp only [CachedReplayBudget.missKey, missScore]
  rw [← Std.HashMap.contains_eq_isSome_getElem?, CachedReplayBudget.materialize_contains, plan_contains]
  simp [List.contains_iff_mem]

theorem materializedCost_best (bins : LookupBins) (modulus capacity : Nat)
    (other : DirectOrderReplay.PowerTable) (fits : other.size ≤ capacity) :
    let chosen := CachedReplayBudget.materialize modulus (plan (profile bins) capacity)
    chosen.size + scoreBins (CachedReplayBudget.missKey chosen) bins ≤
      other.size + scoreBins (CachedReplayBudget.missKey other) bins := by
  dsimp only
  rw [materializedCost_eq, ← powerTableCost bins other]
  exact staticCost_best bins capacity other.keys
    ((Std.HashMap.distinct_keys (m := other)).imp (fun h => by simpa using h))
    (by simpa only [Std.HashMap.length_keys] using fits)

#print axioms materializedCost_best

end RankedPowerCache
