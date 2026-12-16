import CanonicalSymmetry

namespace CanonicalVisitCounts

open CanonicalHistogram (tuples visits Valid)
open DirectOrderReplay (ParentChoice chainChoices rankChildren widthAt)

def choose : Nat → Nat → Nat
  | _, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, k + 1 => choose n k + choose n (k + 1)

def multiplicity (bound assigned : Nat) : Nat :=
  choose (bound + assigned - 1) assigned

private theorem choose_above (n k : Nat) (above : n < k) : choose n k = 0 := by
  induction n generalizing k with
  | zero =>
    cases k with
    | zero => omega
    | succ k => rfl
  | succ n ih =>
    cases k with
    | zero => omega
    | succ k =>
      rw [choose, ih k (by omega), ih (k + 1) (by omega)]

theorem tuples_count (bound assigned : Nat) :
    (tuples bound assigned).length = multiplicity bound assigned := by
  cases assigned with
  | zero => simp [tuples, multiplicity, choose]
  | succ k =>
    cases bound with
    | zero => simp [tuples, multiplicity, choose_above k (k + 1) (by omega)]
    | succ n =>
      rw [tuples, List.length_append, List.length_map, tuples_count n (k + 1),
        tuples_count (n + 1) k]
      unfold multiplicity
      have a : n + (k + 1) - 1 = n + k := by omega
      have b : n + 1 + k - 1 = n + k := by omega
      have c : n + 1 + (k + 1) - 1 = (n + k) + 1 := by omega
      rw [a, b, c, choose]
      exact Nat.add_comm _ _
termination_by (bound, assigned)
decreasing_by
  all_goals
    simp_wf
    subst_vars
    first | apply Prod.Lex.left; omega | apply Prod.Lex.right; omega

theorem replay_parent_count (domain : Array Nat) (assigned : Nat) :
    (chainChoices domain assigned).length = multiplicity domain.size assigned := by
  simp [chainChoices, tuples_count]

theorem empty_selection (bound : Nat) : multiplicity bound 0 = 1 := by simp [multiplicity, choose]

theorem empty_domain (assigned : Nat) : multiplicity 0 (assigned + 1) = 0 := by
  simpa [tuples] using (tuples_count 0 (assigned + 1)).symm

theorem multiplicity_positive (bound assigned : Nat) (positive : 0 < bound) :
    0 < multiplicity bound assigned := by
  rw [← tuples_count]
  obtain ⟨n, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt positive)
  induction assigned with
  | zero => simp [tuples]
  | succ k ih =>
    simp only [tuples, List.length_append, List.length_map]
    change 0 < (tuples (n + 1) k).length at ih
    omega

/-- The newest (largest) rank is stored at the head of the reversed tuple. -/
theorem extend_visits (bound assigned : Nat) :
    ((visits assigned bound).map (fun visit => visit.1 :: visit.2)) = tuples bound (assigned + 1) := by
  induction bound with
  | zero => simp [visits, tuples]
  | succ n ih =>
    simp [visits, tuples, List.map_map, Function.comp_def, ih]

def childrenByParent (bound assigned : Nat) : List (Nat × List Nat) :=
  (tuples bound assigned).flatMap fun ranks => (rankChildren bound ranks).map fun child => (child, ranks)

theorem mem_childrenByParent (bound assigned child : Nat) (ranks : List Nat) :
    (child, ranks) ∈ childrenByParent bound assigned ↔ child < bound ∧ Valid (child + 1) assigned ranks := by
  simp only [childrenByParent, List.mem_flatMap, List.mem_map]
  constructor
  · rintro ⟨parent, mem, rank, childMem, eq⟩
    cases eq
    obtain ⟨inside, le⟩ := (DirectOrderReplay.canonical_rank_children bound assigned child ranks mem).mp childMem
    have parentValid := (CanonicalHistogram.mem_tuples bound assigned ranks).mp mem
    exact ⟨inside, parentValid.1, parentValid.2.1, fun r hr => Nat.lt_succ_of_le (le r hr)⟩
  · rintro ⟨inside, valid⟩
    have mem : ranks ∈ tuples bound assigned :=
      (CanonicalHistogram.mem_tuples _ _ _).mpr
        ⟨valid.1, valid.2.1, fun r hr => Nat.lt_of_le_of_lt (Nat.le_of_lt_succ (valid.2.2 r hr)) inside⟩
    have eligible := (DirectOrderReplay.canonical_rank_children bound assigned child ranks mem).mpr
      ⟨inside, fun r hr => Nat.le_of_lt_succ (valid.2.2 r hr)⟩
    exact ⟨ranks, mem, child, eligible, rfl⟩

private theorem childrenByParent_unique (bound assigned : Nat) : (childrenByParent bound assigned).Nodup := by
  have unique := CanonicalHistogram.tuples_nodup bound assigned
  unfold childrenByParent
  generalize tuples bound assigned = ranks at *
  induction ranks with
  | nil => simp
  | cons parent rest ih =>
    obtain ⟨notIn, restUnique⟩ := List.nodup_cons.mp unique
    rw [List.flatMap_cons, List.Nodup, List.pairwise_append]
    refine ⟨?_, ih restUnique, ?_⟩
    · rw [List.pairwise_map]
      exact (DirectOrderReplay.rankChildren_nodup _ _).imp (fun neq eq => neq (congrArg Prod.fst eq))
    · intro x hx y hy eq
      obtain ⟨child, _, rfl⟩ := List.mem_map.mp hx
      obtain ⟨other, hother, mem⟩ := List.mem_flatMap.mp hy
      obtain ⟨descendant, _, rfl⟩ := List.mem_map.mp mem
      apply notIn
      rw [show parent = other from congrArg Prod.snd eq]
      exact hother

theorem child_enumerations_agree (bound assigned : Nat) : (childrenByParent bound assigned).Perm
    (visits assigned bound) := by
  apply List.perm_iff_count.mpr
  rintro ⟨child, parent⟩
  rw [DirectOrderReplay.count_of_nodup _ _ (childrenByParent_unique _ _),
    DirectOrderReplay.count_of_nodup _ _ (CanonicalHistogram.visits_nodup _ _)]
  have same := (mem_childrenByParent bound assigned child parent).trans
    (CanonicalHistogram.mem_visits assigned bound child parent).symm
  simp [same]

theorem extended_visit_count (bound assigned : Nat) :
    (childrenByParent bound assigned).length = multiplicity bound (assigned + 1) := by
  rw [(child_enumerations_agree _ _).length_eq, ← List.length_map (f := fun visit => visit.1 :: visit.2),
    extend_visits, tuples_count]

theorem replay_child_count (domain : Array Nat) (assigned : Nat) :
    ((chainChoices domain assigned).map ParentChoice.width).sum = multiplicity domain.size (assigned + 1) := by
  rw [← extended_visit_count, childrenByParent, List.length_flatMap]
  simp [chainChoices, List.map_map, Function.comp_def, DirectOrderReplay.choiceFromRanks,
    rankChildren, List.length_range']

#print axioms tuples_count
#print axioms extend_visits
#print axioms child_enumerations_agree
#print axioms replay_child_count


open DirectOrderReplay (cartesian parentLists parentLists_cartesian sum_append)

def product (values : List Nat) : Nat := values.foldr (· * ·) 1

private theorem sum_scale {α : Type} (xs : List α) (f : α → Nat) (factor : Nat) :
    (xs.map (fun x => factor * f x)).sum = factor * (xs.map f).sum := by
  induction xs with
  | nil => simp
  | cons x rest ih => simp [ih, Nat.mul_add]

private theorem sum_map_flatMap {α β : Type} (xs : List α) (f : α → List β) (g : β → Nat) :
    ((xs.flatMap f).map g).sum = (xs.map (fun x => ((f x).map g).sum)).sum := by
  induction xs with
  | nil => rfl
  | cons x rest ih => simp [List.flatMap_cons, sum_append, ih]

theorem cartesian_count {α : Type} (choices : List (List α)) :
    (cartesian choices).length = product (choices.map List.length) := by
  induction choices with
  | nil => rfl
  | cons chain rest ih =>
    simp [cartesian, product, List.length_flatMap, List.map_map, List.map_const', Function.comp_def, ih]

def parentCount (slices : List (Array Nat × Nat)) : Nat :=
  product (slices.map fun (domain, assigned) => multiplicity domain.size assigned)

def childCount (slices : List (Array Nat × Nat)) (edge : Nat) : Nat :=
  match slices[edge]? with
  | none => 0
  | some (domain, assigned) =>
    product ((slices.map fun (dom, n) => multiplicity dom.size n).set edge
      (multiplicity domain.size (assigned + 1)))

def choicesFor (slices : List (Array Nat × Nat)) : List (List ParentChoice) :=
  slices.map fun (domain, assigned) => chainChoices domain assigned

private theorem widthAt_succ (p : ParentChoice) (parts : List ParentChoice) (j : Nat) :
    widthAt (p :: parts) (j + 1) = widthAt parts j := rfl

theorem product_parent_count (slices : List (Array Nat × Nat)) :
    (parentLists [] (choicesFor slices)).length = parentCount slices := by
  rw [parentLists_cartesian]
  simp [choicesFor, parentCount, cartesian_count, List.map_map, Function.comp_def, replay_parent_count]

private theorem cartesian_child_sum (choices : List (List ParentChoice)) (edge : Nat) :
    ((cartesian choices).map (fun parts => widthAt parts edge)).sum =
      match choices[edge]? with
      | none => 0
      | some chain => product ((choices.map List.length).set edge (chain.map ParentChoice.width).sum) := by
  induction choices generalizing edge with
  | nil => simp [cartesian, widthAt]
  | cons chain rest ih =>
    cases edge with
    | zero =>
      simp only [cartesian, sum_map_flatMap, List.getElem?_cons_zero, List.map_cons, List.set_cons_zero,
        product, List.foldr_cons]
      simp [List.map_map, Function.comp_def, widthAt, List.map_const', List.sum_replicate_nat]
      rw [sum_scale, cartesian_count, Nat.mul_comm]
      rfl
    | succ j =>
      simp only [cartesian, sum_map_flatMap, List.getElem?_cons_succ, List.map_cons, List.set_cons_succ]
      have tailSum := ih j
      simp [List.map_map, Function.comp_def, widthAt_succ, List.map_const', List.sum_replicate_nat,
        tailSum]
      cases rest[j]? <;> simp [product]

theorem product_child_count (slices : List (Array Nat × Nat)) (edge : Nat) :
    ((parentLists [] (choicesFor slices)).map (fun parts => widthAt parts edge)).sum =
      childCount slices edge := by
  rw [parentLists_cartesian]
  simp only [List.reverse_nil, List.nil_append, List.map_id', cartesian_child_sum, childCount,
    choicesFor, List.getElem?_map, List.map_map, Function.comp_def]
  cases h : slices[edge]? with
  | none => rfl
  | some slice =>
    obtain ⟨domain, assigned⟩ := slice
    simp [replay_parent_count, replay_child_count]

#print axioms product_parent_count
#print axioms product_child_count


private def otherProduct : List Nat → Nat → Nat
  | [], _ => 1
  | _ :: rest, 0 => product rest
  | x :: rest, j + 1 => x * otherProduct rest j

private theorem product_set (values : List Nat) (j replacement : Nat) (inside : j < values.length) :
    product (values.set j replacement) = otherProduct values j * replacement := by
  induction values generalizing j with
  | nil => simp at inside
  | cons x rest ih =>
    cases j with
    | zero => simp [product, otherProduct, Nat.mul_comm]
    | succ j =>
      have tail : j < rest.length := by simpa using inside
      simp only [List.set_cons_succ, otherProduct]
      change x * product (rest.set j replacement) = x * otherProduct rest j * replacement
      rw [ih j tail, Nat.mul_assoc]

/-- The planner divides out the selected chain's positive parent multiplicity. -/
theorem planner_child_formula (slices : List (Array Nat × Nat)) (j : Nat) (domain : Array Nat)
    (assigned : Nat) (selected : slices[j]? = some (domain, assigned)) (nonempty : 0 < domain.size) :
    parentCount slices / multiplicity domain.size assigned * multiplicity domain.size (assigned + 1) =
      childCount slices j := by
  let counts := slices.map fun (d, n) => multiplicity d.size n
  have index : counts[j]? = some (multiplicity domain.size assigned) := by
    simp [counts, List.getElem?_map, selected]
  obtain ⟨inside, value⟩ := List.getElem?_eq_some_iff.mp index
  have total : product counts = otherProduct counts j * multiplicity domain.size assigned := by
    calc
      product counts = product (counts.set j counts[j]) := by rw [List.set_getElem_self inside]
      _ = _ := by rw [product_set counts j _ inside, value]
  simp only [childCount, selected]
  change product counts / multiplicity domain.size assigned * multiplicity domain.size (assigned + 1) =
    product (counts.set j (multiplicity domain.size (assigned + 1)))
  rw [total, Nat.mul_div_left _ (multiplicity_positive _ _ nonempty), product_set counts j _ inside]

theorem alias_counts (a b : Array Nat) (assigned : Nat) (sameRankCount : a.size = b.size) :
    (chainChoices a assigned).length = (chainChoices b assigned).length ∧
      ((chainChoices a assigned).map ParentChoice.width).sum =
        ((chainChoices b assigned).map ParentChoice.width).sum := by
  simp [replay_parent_count, replay_child_count, sameRankCount]

private theorem sum_map_add {α : Type} (xs : List α) (f g : α → Nat) :
    (xs.map (fun x => f x + g x)).sum = (xs.map f).sum + (xs.map g).sum := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    simp only [List.map_cons, List.sum_cons, ih]
    omega

private theorem sum_swap {α β : Type} (xs : List α) (ys : List β) (f : α → β → Nat) :
    (xs.map (fun x => (ys.map (f x)).sum)).sum =
      (ys.map (fun y => (xs.map (fun x => f x y)).sum)).sum := by
  induction xs with
  | nil => simp [List.map_const', List.sum_replicate_nat]
  | cons x rest ih =>
    simp only [List.map_cons, List.sum_cons]
    rw [ih, sum_map_add]

open DirectOrderReplay (visit RowResult Polynomial replayRow PreparedTerm PowerTable)

private def totalChildren (edges : List Nat) (parents : List (List ParentChoice)) : Nat :=
  ((parents.map fun parts => (edges.map (widthAt parts)).sum)).sum

theorem visit_totals (modulus : Nat) (cache : Option PowerTable) (terms : List PreparedTerm)
    (edges : List Nat) (prior : List ParentChoice) (choices : List (List ParentChoice))
    (result : RowResult) :
    let finished := visit modulus cache terms edges prior result choices
    finished.parents = result.parents + (parentLists prior choices).length ∧
      finished.children = result.children + totalChildren edges (parentLists prior choices) := by
  induction choices generalizing prior result with
  | nil => simp [visit, parentLists, totalChildren]
  | cons chain rest ih =>
    simp only [visit, parentLists]
    induction chain generalizing result with
    | nil => simp [totalChildren]
    | cons parent tail step =>
      let next := visit modulus cache terms edges (parent :: prior) result rest
      have nextCounts := ih (parent :: prior) result
      have tailCounts := step next
      simp only [List.foldl_cons, List.flatMap_cons, List.length_append]
      change (tail.foldl _ next).parents = _ ∧ (tail.foldl _ next).children = _
      rw [tailCounts.1, tailCounts.2, nextCounts.1, nextCounts.2]
      simp [totalChildren, List.map_append, sum_append, Nat.add_assoc]

def replaySlices (poly : Polynomial) (chains : List (List Nat)) (counts : List Nat) :
    List (Array Nat × Nat) :=
  (chains.zip counts).map (fun (chain, n) => (poly.domains[chain.headD 0]!, n))

theorem replayRow_counts (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (cache : Option PowerTable) (active : edges.isEmpty = false)
    (nonempty : poly.domains.any (·.isEmpty) = false) :
    let slices := replaySlices poly chains counts
    let work := (replayRow poly chains counts edges cache).2
    work.parents = parentCount slices ∧ work.children = (edges.map (childCount slices)).sum := by
  have model : choicesFor (replaySlices poly chains counts) =
      (chains.zip counts).map (fun (chain, n) => chainChoices poly.domains[chain.headD 0]! n) := by
    simp [choicesFor, replaySlices, List.map_map, Function.comp_def]
  have aggregate (slices : List (Array Nat × Nat)) :
      totalChildren edges (parentLists [] (choicesFor slices)) = (edges.map (childCount slices)).sum := by
    unfold totalChildren
    rw [sum_swap]
    simp [product_child_count]
  simp only [replayRow, active, nonempty, Bool.false_or, Bool.false_eq_true, ↓reduceIte]
  rw [← model]
  let slices := replaySlices poly chains counts
  let assigned := (chains.zip counts).flatMap (fun (chain, n) => chain.take n)
  let remaining := (chains.zip counts).flatMap (fun (chain, n) => chain.drop n)
  let terms := DirectOrderReplay.projectTerms poly assigned (remaining ++ [poly.domains.size - 1])
  have visits := visit_totals poly.modulus cache terms edges [] (choicesFor slices)
    {weights := edges.map (fun _ => 0), parents := 0, children := 0}
  rw [← product_parent_count slices, ← aggregate slices]
  simpa using visits

theorem empty_domain_replay (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (cache : Option PowerTable) (empty : poly.domains.any (·.isEmpty) = true) :
    (replayRow poly chains counts edges cache).2.parents = 0 ∧
      (replayRow poly chains counts edges cache).2.children = 0 := by
  simp [replayRow, empty]

theorem unassigned_chain_factor (domain : Array Nat) (rest : List (Array Nat × Nat)) (edge : Nat) :
    parentCount ((domain, 0) :: rest) = parentCount rest ∧
      childCount ((domain, 0) :: rest) (edge + 1) = childCount rest edge := by
  constructor
  · simp [parentCount, empty_selection, product]
  · cases selected : rest[edge]? with
    | none => simp [childCount, selected]
    | some slice => cases slice; simp [childCount, selected, empty_selection, product]

private def fixtureCounts (poly : Polynomial) (chains : List (List Nat))
    (rows : List (List Nat × List Nat)) : List (Nat × Nat × List Nat) :=
  rows.map fun (counts, edges) =>
    let work := (replayRow poly chains counts edges).2
    (work.parents, work.children, edges.map (childCount (replaySlices poly chains counts)))

private def wide : Polynomial :=
  let domain := (List.range 12).toArray
  ⟨ProjectiveBatch.WideFixture.prime, #[domain, domain, domain, #[1]], []⟩

-- The arithmetic field does not change the three raw chain layers.
#guard fixtureCounts wide [[0,1,2]] [([0],[0]), ([1],[0]), ([2],[0]), ([3],[])] ==
  [(1,12,[12]), (12,78,[78]), (78,364,[364]), (0,0,[])]

-- Raw ranks for [-5, 0, 1, 5] evaluate at [0, 0, 1, 0] modulo five.
private def aliased : Polynomial := ⟨5, #[#[0,0,1,0], #[4,2], #[0,0,1,0], #[0,1]], []⟩

#guard fixtureCounts aliased [[0,2],[1]]
  [([0,0],[0,1]), ([0,1],[0]), ([1,0],[0,1]), ([1,1],[0]), ([2,0],[1]), ([2,1],[])] ==
  [(1,6,[4,2]), (2,8,[8]), (4,18,[10,8]), (8,20,[20]), (10,20,[20]), (0,0,[])]

#guard fixtureCounts {wide with domains := wide.domains.set! 3 #[]} [[0,1,2]] [([0],[0])] ==
  [(0,0,[12])]
#guard multiplicity 0 0 == 1 && multiplicity 0 1 == 0

#print axioms planner_child_formula
#print axioms alias_counts
#print axioms replayRow_counts
#print axioms empty_domain_replay
#print axioms unassigned_chain_factor

end CanonicalVisitCounts
