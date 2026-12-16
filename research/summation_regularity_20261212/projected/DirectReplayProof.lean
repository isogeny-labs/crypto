import PowerTableProof
import Std.Data.HashMap.Lemmas

namespace DirectOrderReplay

private theorem parity_step (x n : Nat) :
    x^n = (if n % 2 = 0 then (x*x)^(n/2) else x * (x*x)^(n/2)) := by
  have square : (x*x)^(n/2) = x^(2*(n/2)) := by
    rw [Nat.pow_mul]
    simp [Nat.pow_succ]
  rw [square]
  split <;> rename_i h
  · congr 1
    omega
  · have exponent : n = 2 * (n / 2) + 1 := by omega
    calc
      x^n = x^(2 * (n / 2) + 1) := congrArg (x^·) exponent
      _ = x * x^(2 * (n / 2)) := by rw [Nat.pow_succ, Nat.mul_comm]

private theorem pow_rem (modulus x k : Nat) : (x % modulus)^k % modulus = x^k % modulus := by
  induction k with
  | zero => simp
  | succ k ih =>
    simp only [Nat.pow_succ]
    calc
      ((x % modulus)^k * (x % modulus)) % modulus =
          (((x % modulus)^k % modulus) * (x % modulus)) % modulus := by
            rw [Nat.mul_mod ((x % modulus)^k), Nat.mod_mod]
      _ = (x^k * x) % modulus := by rw [ih, ← Nat.mul_mod]

theorem powMod_correct (modulus x k : Nat) :
    ProjectiveBatch.powMod modulus x k = x^k % modulus := by
  by_cases zero : k = 0
  · simp [ProjectiveBatch.powMod, zero]
  · have smaller := powMod_correct modulus (x*x % modulus) (k/2)
    rw [ProjectiveBatch.powMod]
    simp only [dif_neg zero, smaller, pow_rem]
    by_cases even : k % 2 = 0
    · simpa only [if_pos even] using congrArg (· % modulus) (parity_step x k).symm
    · have e : x^k = x * (x*x)^(k/2) := by simpa only [if_neg even] using parity_step x k
      rw [if_neg even, e, Nat.mul_mod_mod]
termination_by k
decreasing_by omega

private theorem fold_powers (modulus : Nat) (pairs : List (Nat × Nat)) (c : Nat) :
    pairs.foldl (fun acc (x, k) => acc * ProjectiveBatch.powMod modulus x k % modulus) c % modulus =
      c * ((pairs.map fun (x,k) => x^k).foldr (· * ·) 1) % modulus := by
  induction pairs generalizing c with
  | nil => simp
  | cons pair pairs ih =>
    obtain ⟨x,k⟩ := pair
    simp only [List.foldl_cons, List.map_cons, List.foldr_cons]
    rw [ih, powMod_correct, Nat.mul_mod_mod, Nat.mod_mul_mod, Nat.mul_assoc]

def ordinaryTerm (residues : List Nat) (term : PreparedTerm) : Nat :=
  term.coefficient * (((residues.zip term.assignedPowers).map fun (x,k) => x^k).foldr (· * ·) 1)

theorem termValue_correct (modulus : Nat) (residues : List Nat) (term : PreparedTerm) :
    termValue modulus residues term = ordinaryTerm residues term % modulus :=
  fold_powers modulus _ _


def ordinaryBucket (terms : List PreparedTerm) (residues key : List Nat) : Nat :=
  ((terms.filter (fun term => term.bucket == key)).map (ordinaryTerm residues)).sum

private theorem addTerm_at (modulus : Nat) (residues key : List Nat)
    (map : Std.HashMap (List Nat) Nat) (term : PreparedTerm) :
    (addTerm modulus residues map term)[key]?.getD 0 =
      if term.bucket = key then (map[key]?.getD 0 + ordinaryTerm residues term) % modulus
      else map[key]?.getD 0 := by
  by_cases h : term.bucket = key
  · simp [addTerm, addCoefficient, Std.HashMap.getElem?_insert, h, termValue_correct, Nat.add_mod_mod]
  · simp [addTerm, addCoefficient, Std.HashMap.getElem?_insert, h]

private theorem fold_bucket (modulus : Nat) (residues key : List Nat) (terms : List PreparedTerm)
    (map : Std.HashMap (List Nat) Nat) (canonical : map[key]?.getD 0 % modulus = map[key]?.getD 0) :
    ((terms.foldl (addTerm modulus residues) map)[key]?).getD 0 =
      (map[key]?.getD 0 + ordinaryBucket terms residues key) % modulus := by
  induction terms generalizing map with
  | nil => simpa [ordinaryBucket] using canonical.symm
  | cons term terms ih =>
    simp only [List.foldl_cons]
    rw [ih]
    · by_cases h : term.bucket = key <;> simp [addTerm_at, ordinaryBucket, h, Nat.mod_add_mod,
        Nat.add_assoc]
    · rw [addTerm_at]
      split <;> simp [canonical]

theorem coefficientMap_correct (modulus : Nat) (terms : List PreparedTerm) (residues key : List Nat) :
    (coefficientMap modulus terms residues)[key]?.getD 0 = ordinaryBucket terms residues key % modulus := by
  have base := fold_bucket modulus residues key terms (∅ : Std.HashMap (List Nat) Nat) (by simp)
  simpa [coefficientMap] using base

private theorem fold_mem (modulus : Nat) (residues key : List Nat) (terms : List PreparedTerm)
    (map : Std.HashMap (List Nat) Nat) :
    key ∈ terms.foldl (addTerm modulus residues) map ↔
      key ∈ map ∨ key ∈ terms.map PreparedTerm.bucket := by
  induction terms generalizing map with
  | nil => simp
  | cons term terms ih =>
    simp only [List.foldl_cons, ih, addTerm, addCoefficient, Std.HashMap.mem_insert, beq_iff_eq,
      List.map_cons, List.mem_cons]
    simp only [eq_comm, or_assoc, or_left_comm, or_comm]

theorem count_of_nodup {α : Type} [DecidableEq α] (key : α) (xs : List α) (unique : xs.Nodup) :
    xs.count key = if key ∈ xs then 1 else 0 := by
  induction xs with
  | nil => simp
  | cons x rest ih =>
    obtain ⟨absent, restUnique⟩ := List.nodup_cons.mp unique
    rw [List.count_cons, ih restUnique]
    by_cases h : x = key
    · subst x
      simp [absent]
    · simp [h, Ne.symm h]

/-- A finite list of candidate keys, made unique independently of the executable map. -/
def distinct {α : Type} [DecidableEq α] : List α → List α
  | [] => []
  | x :: xs => if x ∈ distinct xs then distinct xs else x :: distinct xs

theorem mem_distinct {α : Type} [DecidableEq α] (key : α) (xs : List α) :
    key ∈ distinct xs ↔ key ∈ xs := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    by_cases h : x ∈ distinct rest
    · simp only [distinct, if_pos h, List.mem_cons]
      constructor
      · exact fun mem => Or.inr (ih.mp mem)
      · rintro (rfl | mem)
        · exact h
        · exact ih.mpr mem
    · simp [distinct, h, ih]

theorem distinct_nodup {α : Type} [DecidableEq α] (xs : List α) : (distinct xs).Nodup := by
  induction xs with
  | nil => simp [distinct]
  | cons x rest ih =>
    by_cases h : x ∈ distinct rest <;> simp [distinct, h, ih]

def declarativeSupport (modulus : Nat) (terms : List PreparedTerm) (residues : List Nat) : Nat :=
  ((distinct (terms.map PreparedTerm.bucket)).filter
    (fun key => ordinaryBucket terms residues key % modulus != 0)).length

theorem count_entries (rows : List (List Nat × Nat)) (n : Nat) :
    rows.foldl (fun n x => if x.2 = 0 then n else n + 1) n =
      n + (rows.filter (fun x => x.2 != 0)).length := by
  induction rows generalizing n with
  | nil => simp
  | cons x rest ih =>
    by_cases h : x.2 = 0 <;> simp [h, ih] <;> omega

theorem supportSize_correct (modulus : Nat) (terms : List PreparedTerm) (residues : List Nat) :
    supportSize modulus terms residues = declarativeSupport modulus terms residues := by
  let coefficients := coefficientMap modulus terms residues
  let actual := (coefficients.toList.filter (fun x => x.2 != 0)).map Prod.fst
  let expected := (distinct (terms.map PreparedTerm.bucket)).filter
    (fun key => ordinaryBucket terms residues key % modulus != 0)
  have actualUnique : actual.Nodup := by
    dsimp [actual]
    rw [List.Nodup, List.pairwise_map]
    exact ((Std.HashMap.distinct_keys_toList (m := coefficients)).filter _).imp
      (fun h => by simpa using h)
  have expectedUnique : expected.Nodup := (distinct_nodup _).filter _
  have same (key : List Nat) : key ∈ actual ↔ key ∈ expected := by
    simp only [actual, expected, List.mem_map, List.mem_filter, mem_distinct, bne_iff_ne]
    constructor
    · rintro ⟨⟨k,v⟩, ⟨mem, nonzero⟩, rfl⟩
      have atKey := Std.HashMap.mem_toList_iff_getElem?_eq_some.mp mem
      have inMap : k ∈ coefficients := by
        change coefficients.contains k = true
        simp [Std.HashMap.contains_eq_isSome_getElem?, atKey]
      have contributions : k ∈ terms.map PreparedTerm.bucket := by
        simpa [coefficients, coefficientMap] using (fold_mem modulus residues k terms
          (∅ : Std.HashMap (List Nat) Nat)).mp inMap
      have value := coefficientMap_correct modulus terms residues k
      change coefficients[k]?.getD 0 = _ at value
      exact ⟨List.mem_map.mp contributions, by simpa [atKey, ← value] using nonzero⟩
    · rintro ⟨_, nonzero⟩
      have value := coefficientMap_correct modulus terms residues key
      change coefficients[key]?.getD 0 = _ at value
      cases found : coefficients[key]? with
      | none => exact (nonzero (by simpa [found] using value.symm)).elim
      | some v =>
        exact ⟨(key,v), ⟨Std.HashMap.mem_toList_iff_getElem?_eq_some.mpr found,
          by simpa [found, ← value] using nonzero⟩, rfl⟩
  have perm : actual.Perm expected := List.perm_iff_count.mpr (fun key => by
    rw [count_of_nodup key actual actualUnique, count_of_nodup key expected expectedUnique]
    simp [same key])
  simpa [supportSize, Std.HashMap.fold_eq_foldl_toList, count_entries, declarativeSupport,
    actual, expected, coefficients] using perm.length_eq


def rankChildren (bound : Nat) (ranks : List Nat) : List Nat :=
  List.range' (ranks.headD 0) (bound - ranks.headD 0)

theorem mem_rankChildren (bound child : Nat) (ranks : List Nat)
    (ordered : ranks.Pairwise (· ≥ ·)) :
    child ∈ rankChildren bound ranks ↔ child < bound ∧ ∀ r ∈ ranks, r ≤ child := by
  have range : child ∈ rankChildren bound ranks ↔ ranks.headD 0 ≤ child ∧ child < bound := by
    simp only [rankChildren, List.mem_range', Nat.one_mul]
    constructor
    · rintro ⟨offset, inside, eq⟩
      omega
    · intro within
      exact ⟨child - ranks.headD 0, by omega, by omega⟩
  rw [range]
  cases ranks with
  | nil => simp
  | cons highest rest =>
    simp only [List.headD_cons, List.mem_cons]
    constructor
    · intro ⟨lower, upper⟩
      refine ⟨upper, ?_⟩
      intro r mem
      rcases mem with rfl | mem
      · exact lower
      · exact Nat.le_trans ((List.pairwise_cons.mp ordered).1 r mem) lower
    · intro ⟨upper, allowed⟩
      exact ⟨allowed highest (Or.inl rfl), upper⟩

theorem canonical_rank_children (bound assigned child : Nat) (ranks : List Nat)
    (parent : ranks ∈ CanonicalHistogram.tuples bound assigned) :
    child ∈ rankChildren bound ranks ↔ child < bound ∧ ∀ r ∈ ranks, r ≤ child :=
  mem_rankChildren bound child ranks ((CanonicalHistogram.mem_tuples bound assigned ranks).mp parent).2.1

theorem rankChildren_nodup (bound : Nat) (ranks : List Nat) : (rankChildren bound ranks).Nodup :=
  List.nodup_range' 1

def parentLists {α : Type} (prior : List α) : List (List α) → List (List α)
  | [] => [prior.reverse]
  | choices :: rest => choices.flatMap (fun p => parentLists (p :: prior) rest)

def cartesian {α : Type} : List (List α) → List (List α)
  | [] => [[]]
  | choices :: rest => choices.flatMap (fun p => (cartesian rest).map (List.cons p))

theorem parentLists_cartesian {α : Type} (choices : List (List α)) (prior : List α) :
    parentLists prior choices = (cartesian choices).map (prior.reverse ++ ·) := by
  induction choices generalizing prior with
  | nil => simp [parentLists, cartesian]
  | cons chain rest ih =>
    simp [parentLists, cartesian, List.map_flatMap, List.map_map, Function.comp_def, ih]

private theorem cartesian_nodup {α : Type} (choices : List (List α))
    (unique : ∀ chain ∈ choices, chain.Nodup) : (cartesian choices).Nodup := by
  induction choices with
  | nil => simp [cartesian]
  | cons chain rest ih =>
    have suffix := ih (fun c h => unique c (List.mem_cons_of_mem _ h))
    have heads := unique chain (by simp)
    clear unique
    simp only [cartesian]
    induction chain with
    | nil => simp
    | cons p tail step =>
      obtain ⟨absent, tailUnique⟩ := List.nodup_cons.mp heads
      rw [List.flatMap_cons, List.Nodup, List.pairwise_append]
      refine ⟨?_, step tailUnique, ?_⟩
      · rw [List.pairwise_map]
        exact suffix.imp (by simp)
      · intro left hleft right hright eq
        obtain ⟨l, _, rfl⟩ := List.mem_map.mp hleft
        obtain ⟨r, hr, mem⟩ := List.mem_flatMap.mp hright
        obtain ⟨t, _, rfl⟩ := List.mem_map.mp mem
        exact absent ((List.cons.inj eq).1 ▸ hr)

def parentSupport (modulus : Nat) (terms : List PreparedTerm) (parents : List ParentChoice) : Nat :=
  declarativeSupport modulus terms (parents.flatMap ParentChoice.residues)

def childCosts (modulus : Nat) (terms : List PreparedTerm) (edge : Nat)
    (parents : List ParentChoice) : List Nat :=
  List.replicate (widthAt parents edge) (parentSupport modulus terms parents)

theorem sum_append (a b : List Nat) : (a ++ b).sum = a.sum + b.sum := by
  induction a with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.add_assoc]

theorem visit_length (modulus : Nat) (cache : Option PowerTable) (terms : List PreparedTerm) (edges : List Nat)
    (choices : List (List ParentChoice)) (prior : List ParentChoice) (result : RowResult)
    (len : result.weights.length = edges.length) :
    (visit modulus cache terms edges prior result choices).weights.length = edges.length := by
  induction choices generalizing prior result with
  | nil => simp [visit, List.length_zipWith, len]
  | cons chain rest ih =>
    simp only [visit]
    induction chain generalizing result with
    | nil => exact len
    | cons parent chain step =>
      exact step _ (ih (parent :: prior) result len)

theorem visit_weight (modulus : Nat) (cache : Option PowerTable) (verified : CacheSound modulus cache)
    (terms : List PreparedTerm) (edges : List Nat)
    (choices : List (List ParentChoice)) (prior : List ParentChoice) (result : RowResult)
    (len : result.weights.length = edges.length) (i j : Nat) (edge : edges[i]? = some j) :
    (visit modulus cache terms edges prior result choices).weights[i]?.getD 0 =
      result.weights[i]?.getD 0 +
        ((parentLists prior choices).flatMap (childCosts modulus terms j)).sum := by
  induction choices generalizing prior result with
  | nil =>
    obtain ⟨inside, _⟩ := List.getElem?_eq_some_iff.mp edge
    have valid : i < result.weights.length := by omega
    have initial := List.getElem?_eq_getElem (l := result.weights) valid
    simp [visit, parentLists, childCosts, parentSupport, evalSupport_correct modulus cache terms _ verified, supportSize_correct,
      List.getElem?_zipWith,
      List.getElem?_map, edge, initial, Nat.mul_comm]
  | cons chain rest ih =>
    simp only [visit, parentLists]
    induction chain generalizing result with
    | nil => simp
    | cons parent tail step =>
      let next := visit modulus cache terms edges (parent :: prior) result rest
      have nextLen := visit_length modulus cache terms edges rest (parent :: prior) result len
      have nextWeight := ih (parent :: prior) result len
      change (tail.foldl _ next).weights[i]?.getD 0 = _
      rw [step next nextLen]
      simp only [List.flatMap_cons, List.flatMap_append, sum_append]
      rw [show next.weights[i]?.getD 0 = _ from nextWeight, Nat.add_assoc]


abbrev RawParent := Array Nat × List Nat

def asChoice (p : RawParent) : ParentChoice :=
  choiceFromRanks p.1 p.2

def rawCases (poly : Polynomial) (slices : List (List Nat × Nat)) : List (List RawParent) :=
  slices.map fun (chain, n) =>
    let domain := poly.domains[chain.headD 0]!
    (CanonicalHistogram.tuples domain.size n).map (fun ranks => (domain, ranks))

theorem rawParents_nodup (poly : Polynomial) (slices : List (List Nat × Nat)) :
    (parentLists [] (rawCases poly slices)).Nodup := by
  rw [parentLists_cartesian]
  simp only [List.reverse_nil, List.nil_append, List.map_id']
  apply cartesian_nodup
  intro chain mem
  unfold rawCases at mem
  obtain ⟨⟨axes, assigned⟩, _, rfl⟩ := List.mem_map.mp mem
  rw [List.Nodup, List.pairwise_map]
  exact (CanonicalHistogram.tuples_nodup _ _).imp (fun unequal eq => unequal (congrArg Prod.snd eq))

def childRanks (parents : List RawParent) (chain : Nat) : List Nat :=
  ((parents[chain]?).map (fun p => rankChildren p.1.size p.2)).getD []

def canonicalChildCosts (modulus : Nat) (terms : List PreparedTerm) (chain : Nat)
    (parents : List RawParent) : List Nat :=
  (childRanks parents chain).map (fun _ => parentSupport modulus terms (parents.map asChoice))

private theorem parentLists_map {α β : Type} (f : α → β)
    (choices : List (List α)) (prior : List α) :
    parentLists (prior.map f) (choices.map (List.map f)) =
      (parentLists prior choices).map (List.map f) := by
  induction choices generalizing prior with
  | nil => simp [parentLists, List.map_reverse]
  | cons chain rest ih =>
    simp only [List.map_cons, parentLists, List.flatMap_map, List.map_flatMap]
    congr 1
    funext p
    exact ih (p :: prior)

private theorem child_rank_count (parents : List RawParent) (j : Nat) :
    widthAt (parents.map asChoice) j = (childRanks parents j).length := by
  simp only [widthAt, childRanks, List.getElem?_map]
  cases h : parents[j]? <;> simp [asChoice, choiceFromRanks, rankChildren, List.length_range']

private theorem mapped_child_costs (modulus : Nat) (terms : List PreparedTerm) (j : Nat)
    (parents : List RawParent) :
    childCosts modulus terms j (parents.map asChoice) = canonicalChildCosts modulus terms j parents := by
  rw [canonicalChildCosts, List.map_const', childCosts, child_rank_count]

private theorem rawCases_mapped (poly : Polynomial) (slices : List (List Nat × Nat)) :
    (rawCases poly slices).map (List.map asChoice) =
      slices.map (fun (chain, n) => chainChoices poly.domains[chain.headD 0]! n) := by
  simp only [rawCases, List.map_map, Function.comp_def]
  congr 1

/-- Declarative work lists each child rank separately and sums surviving coefficients' bucket counts. -/
def canonicalEdgeWork (poly : Polynomial) (chains : List (List Nat)) (counts : List Nat)
    (chain : Nat) : Nat :=
  if poly.domains.any (·.isEmpty) then 0
  else
    let slices := chains.zip counts
    let assigned := slices.flatMap (fun (axes, n) => axes.take n)
    let remaining := (slices.flatMap (fun (axes, n) => axes.drop n)) ++ [poly.domains.size - 1]
    let terms := projectTerms poly assigned remaining
    ((parentLists [] (rawCases poly slices)).flatMap (canonicalChildCosts poly.modulus terms chain)).sum

theorem replayRowWith_correct (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (slot chain : Nat) (edge : edges[slot]? = some chain) (cache : Option PowerTable)
    (verified : CacheSound poly.modulus cache) :
    (replayRow poly chains counts edges cache).1[slot]?.getD 0 = canonicalEdgeWork poly chains counts chain := by
  have nonempty : edges.isEmpty = false := by cases edges <;> simp_all
  by_cases emptyDomain : poly.domains.any (·.isEmpty) = true
  · simp [replayRow, canonicalEdgeWork, emptyDomain, List.getElem?_map, edge]
  · simp only [replayRow, canonicalEdgeWork, nonempty, Bool.false_or, if_neg emptyDomain]
    rw [visit_weight _ _ verified _ _ _ _ _ (by simp) slot chain edge]
    simp only [List.getElem?_map, edge, Option.map_some, Option.getD_some, Nat.zero_add]
    simp only [← rawCases_mapped, ← List.map_nil (f := asChoice), parentLists_map, List.flatMap_map,
      mapped_child_costs]
    simp

theorem replayRow_correct (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (slot chain : Nat) (edge : edges[slot]? = some chain) :
    (replayRow poly chains counts edges).1[slot]?.getD 0 = canonicalEdgeWork poly chains counts chain :=
  replayRowWith_correct poly chains counts edges slot chain edge none trivial

theorem replayRow_cached_correct (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (slot chain : Nat) (edge : edges[slot]? = some chain) (axes : List Nat) (limit : Nat) :
    (replayRow poly chains counts edges (some (buildPowerTable poly axes limit))).1[slot]?.getD 0 =
      (replayRow poly chains counts edges).1[slot]?.getD 0 := by
  rw [replayRowWith_correct poly chains counts edges slot chain edge (some (buildPowerTable poly axes limit))
    (buildPowerTable_valid poly axes limit).1, replayRow_correct poly chains counts edges slot chain edge]

private theorem visit_counts_congr (modulus : Nat) (left right : Option PowerTable)
    (terms : List PreparedTerm) (edges : List Nat) (choices : List (List ParentChoice))
    (prior : List ParentChoice) (a b : RowResult)
    (same : a.parents = b.parents ∧ a.children = b.children) :
    (visit modulus left terms edges prior a choices).parents =
      (visit modulus right terms edges prior b choices).parents ∧
    (visit modulus left terms edges prior a choices).children =
      (visit modulus right terms edges prior b choices).children := by
  induction choices generalizing prior a b with
  | nil => simp [visit, same.1, same.2]
  | cons choices rest ih =>
    simp only [visit]
    induction choices generalizing a b with
    | nil => exact same
    | cons parent tail step =>
      exact step _ _ (ih (parent :: prior) a b same)

theorem replayRow_cached_visits (poly : Polynomial) (chains : List (List Nat))
    (counts edges : List Nat) (table : PowerTable) :
    let cached := (replayRow poly chains counts edges (some table)).2
    let direct := (replayRow poly chains counts edges).2
    cached.parents = direct.parents ∧ cached.children = direct.children ∧
      cached.termVisits = direct.termVisits := by
  simp only [replayRow]
  split
  · simp
  · dsimp only
    refine ⟨?_, ?_, ?_⟩
    · exact (visit_counts_congr poly.modulus (some table) none _ edges _ [] _ _ ⟨rfl, rfl⟩).1
    · exact (visit_counts_congr poly.modulus (some table) none _ edges _ [] _ _ ⟨rfl, rfl⟩).2
    · congr 1
      exact (visit_counts_congr poly.modulus (some table) none _ edges _ [] _ _ ⟨rfl, rfl⟩).1

#print axioms powMod_correct
#print axioms termValue_correct
#print axioms coefficientMap_correct
#print axioms supportSize_correct
#print axioms canonical_rank_children
#print axioms rawParents_nodup
#print axioms replayRow_correct
#print axioms replayRow_cached_correct
#print axioms replayRow_cached_visits

end DirectOrderReplay
