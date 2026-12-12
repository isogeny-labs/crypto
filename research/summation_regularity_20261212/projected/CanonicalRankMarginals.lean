import StructuralCertificateBounds

namespace CanonicalRankMarginals

open CanonicalHistogram (tuples)
open CanonicalVisitCounts (multiplicity tuples_count)

/-- The largest position is zero. The two factors count the ranks above and below the fixed rank. -/
def rankVisits (bound above below rank : Nat) : Nat :=
  if rank < bound then multiplicity (bound - rank) above * multiplicity (rank + 1) below else 0

private theorem multiplicity_step (bound depth : Nat) :
    multiplicity (bound + 1) (depth + 1) =
      multiplicity bound (depth + 1) + multiplicity (bound + 1) depth := by
  simp only [← tuples_count, tuples, List.length_append, List.length_map]

def atRank (pos rank : Nat) (ranks : List Nat) : Bool := ranks[pos]? == some rank

private theorem filter_outside (bound depth pos rank : Nat) (outside : bound ≤ rank) :
    (tuples bound depth).filter (atRank pos rank) = [] := by
  apply List.filter_eq_nil_iff.mpr
  intro xs mem equal
  have lookup := beq_iff_eq.mp equal
  have hr := List.mem_of_getElem? lookup
  have valid := (CanonicalHistogram.mem_tuples bound depth xs).mp mem
  exact (Nat.not_lt_of_ge outside) (valid.2.2 rank hr)

theorem rankVisits_correct (bound above below rank : Nat) :
    ((tuples bound (above + 1 + below)).filter (atRank above rank)).length =
      rankVisits bound above below rank := by
  by_cases outside : bound ≤ rank
  · simp [filter_outside _ _ _ _ outside, rankVisits, Nat.not_lt_of_ge outside]
  · have inside : rank < bound := by omega
    cases bound with
    | zero => omega
    | succ bound =>
      have step : above + 1 + below = (above + below) + 1 := by omega
      have expand := tuples.eq_3 bound (above + below)
      rw [step, expand, List.filter_append, List.length_append, List.filter_map]
      rw [← step]
      rw [rankVisits, if_pos inside]
      cases above with
      | zero =>
        have tailDepth : 0 + below = below := by omega
        have head : (atRank 0 rank ∘ List.cons bound) = fun _ => bound == rank := by rfl
        simp only [head, tailDepth]
        by_cases equal : rank = bound
        · subst rank
          have all : ((tuples (bound + 1) below).filter (fun _ => bound == bound)) =
              tuples (bound + 1) below := by
            exact List.filter_eq_self.mpr (fun _ _ => by simp)
          rw [all, filter_outside bound (0 + 1 + below) 0 bound (Nat.le_refl _)]
          simp [tuples_count, CanonicalVisitCounts.empty_selection]
        · have lower : rank < bound := by omega
          have old := rankVisits_correct bound 0 below rank
          simp [rankVisits, lower, CanonicalVisitCounts.empty_selection] at old
          have reverseNe : bound ≠ rank := Ne.symm equal
          simp [old, reverseNe, CanonicalVisitCounts.empty_selection]
      | succ above =>
        have tailDepth : above + 1 + below = above.succ + below := rfl
        have tail : (atRank above.succ rank ∘ List.cons bound) = atRank above rank := by rfl
        simp only [tail, ← tailDepth, List.length_map]
        rw [rankVisits_correct bound (above + 1) below rank, rankVisits_correct (bound + 1) above below rank]
        by_cases equal : rank = bound
        · subst rank
          simp only [rankVisits, Nat.lt_irrefl, ↓reduceIte, Nat.zero_add, Nat.lt_succ_self]
          have width : bound + 1 - bound = 1 := by omega
          rw [width, multiplicity_step 0 above, CanonicalVisitCounts.empty_domain, Nat.zero_add]
        · have lower : rank < bound := by omega
          simp only [rankVisits, lower, inside, ↓reduceIte]
          have width : bound + 1 - rank = (bound - rank) + 1 := by omega
          rw [width, multiplicity_step, Nat.add_mul]
termination_by (bound, above)
decreasing_by
  all_goals
    simp_wf
    first
    | apply Prod.Lex.left; omega
    | apply Prod.lex_def.mpr; right; constructor <;> omega

#print axioms rankVisits_correct

def sumMap (f : α → Nat) (xs : List α) : Nat := (xs.map f).sum

@[simp] theorem sumMap_nil (f : α → Nat) : sumMap f [] = 0 := rfl

@[simp] theorem sumMap_cons (f : α → Nat) (x : α) (xs : List α) :
    sumMap f (x :: xs) = f x + sumMap f xs := rfl

theorem sumMap_congr (xs : List α) (f g : α → Nat) (same : ∀ x ∈ xs, f x = g x) :
    sumMap f xs = sumMap g xs := by
  unfold sumMap
  rw [List.map_congr_left same]

theorem sumMap_add (f g : α → Nat) (xs : List α) :
    sumMap (fun x => f x + g x) xs = sumMap f xs + sumMap g xs := by
  induction xs with
  | nil => simp
  | cons x rest ih => simp [ih]; omega

theorem sumMap_scale (f : α → Nat) (k : Nat) (xs : List α) :
    sumMap (fun x => k * f x) xs = k * sumMap f xs := by
  induction xs with
  | nil => simp
  | cons x rest ih => simp [ih, Nat.mul_add]

theorem sumMap_const (k : Nat) (xs : List α) :
    sumMap (fun _ => k) xs = xs.length * k := by
  simp [sumMap, List.map_const']

theorem sumMap_swap (f : α → β → Nat) (xs : List α) (ys : List β) :
    sumMap (fun x => sumMap (f x) ys) xs = sumMap (fun y => sumMap (fun x => f x y) xs) ys := by
  induction xs with
  | nil => simp [sumMap_const]
  | cons x rest ih => simp [ih, sumMap_add]

theorem sumMap_append (f : α → Nat) (xs ys : List α) :
    sumMap f (xs ++ ys) = sumMap f xs + sumMap f ys := by
  simp [sumMap, DirectOrderReplay.sum_append]

theorem sumMap_map (f : β → Nat) (g : α → β) (xs : List α) :
    sumMap f (xs.map g) = sumMap (fun x => f (g x)) xs := by
  simp [sumMap, List.map_map, Function.comp_def]

theorem sumMap_flatMap (f : β → Nat) (g : α → List β) (xs : List α) :
    sumMap f (xs.flatMap g) = sumMap (fun x => sumMap f (g x)) xs := by
  induction xs with
  | nil => simp
  | cons x rest ih => simp [List.flatMap_cons, sumMap_append, ih]

private theorem sumMap_rank_point (f : Nat → Nat) (r n : Nat) :
    sumMap (fun x => if x = r then f x else 0) (List.range n) = if r < n then f r else 0 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.range_succ, sumMap_append, sumMap_cons, sumMap_nil, ih]
    by_cases eq : n = r
    · subst r; simp
    · by_cases h : r < n
      · simp [h, eq, Nat.lt_succ_of_lt h]
      · have outer : ¬ r < n + 1 := by omega
        simp [eq, h, outer]

private theorem weighted_rank_sum (xs : List (List Nat)) (pos bound : Nat) (f : Nat → Nat)
    (valid : ∀ ranks ∈ xs, ∀ r, ranks[pos]? = some r → r < bound) :
    sumMap (fun ranks => (ranks[pos]?.map f).getD 0) xs =
      sumMap (fun rank => (xs.filter (atRank pos rank)).length * f rank) (List.range bound) := by
  induction xs with
  | nil => simp [sumMap_const]
  | cons x rest ih =>
    have step (r : Nat) :
        ((x :: rest).filter (atRank pos r)).length * f r =
          (if x[pos]? = some r then f r else 0) + (rest.filter (atRank pos r)).length * f r := by
      by_cases found : x[pos]? = some r
      · simp [List.filter_cons, atRank, found, Nat.add_mul, Nat.add_comm]
      · simp [List.filter_cons, atRank, found, beq_eq_false_iff_ne]
    rw [sumMap_congr _ _ _ (fun r _ => step r), sumMap_add, sumMap_cons,
      ih (fun ranks mem => valid ranks (List.mem_cons_of_mem _ mem))]
    congr 1
    cases h : x[pos]? with
    | none =>
      simp only [Option.map_none, Option.getD_none, h, reduceCtorEq, ↓reduceIte]
      rw [sumMap_const, Nat.mul_zero]
      rfl
    | some r =>
      have inside := valid x (by simp) r h
      rw [sumMap_congr _ _ (fun y => if y = r then f y else 0) (by
        intro y _
        simp [h, eq_comm]), sumMap_rank_point]
      simp [h, inside]

theorem weightedRank_correct (bound above below : Nat) (f : Nat → Nat) :
    sumMap (fun ranks => (ranks[above]?.map f).getD 0) (tuples bound (above + 1 + below)) =
      sumMap (fun rank => rankVisits bound above below rank * f rank) (List.range bound) := by
  rw [weighted_rank_sum _ _ bound f]
  · exact sumMap_congr _ _ _ (fun rank _ => by rw [rankVisits_correct])
  · intro ranks mem r lookup
    exact ((CanonicalHistogram.mem_tuples _ _ _).mp mem).2.2 r (List.mem_of_getElem? lookup)

end CanonicalRankMarginals
