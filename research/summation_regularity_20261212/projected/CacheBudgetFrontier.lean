import RankedPowerCache

namespace CacheBudgetFrontier

open CachedReplayBudget (LookupBins PowerKey PowerPlan scoreBins)
open RankedPowerCache (profile savings rankedKeys staticCost planForKeys)
open CanonicalRankMarginals (sumMap)

private def costsAfter (weight : PowerKey → Nat) (powers : Nat) : List PowerKey → List Nat
  | [] => [powers]
  | key :: rest => powers :: costsAfter weight (powers - weight key) rest

private theorem costsAfter_length (weight : PowerKey → Nat) (powers : Nat) (keys : List PowerKey) :
    (costsAfter weight powers keys).length = keys.length + 1 := by
  induction keys generalizing powers with
  | nil => rfl
  | cons key rest ih => simp [costsAfter, ih]

private theorem costsAfter_at (weight : PowerKey → Nat) (powers : Nat) (keys : List PowerKey)
    (entries : Nat) (inside : entries ≤ keys.length) :
    (costsAfter weight powers keys)[entries]? = some (powers - sumMap weight (keys.take entries)) := by
  induction keys generalizing powers entries with
  | nil =>
    have zero : entries = 0 := by simpa using inside
    subst entries
    simp [costsAfter]
  | cons key rest ih =>
    cases entries with
    | zero => simp [costsAfter]
    | succ entries =>
      simp only [costsAfter, List.getElem?_cons_succ, List.take_succ_cons, CanonicalRankMarginals.sumMap_cons]
      rw [ih _ _ (by simpa using inside), Nat.sub_sub]

structure Frontier where
  ranked : List PowerKey
  powers : List Nat

/-- Sort once and accumulate the cost for each useful capacity. The last cost also applies
to every greater capacity up to the requested limit. -/
def frontier (bins : LookupBins) (capacity : Nat) : Frontier :=
  let counts := profile bins
  let keys := rankedKeys counts capacity
  ⟨keys, costsAfter (savings counts) (scoreBins (fun _ => 1) bins) keys⟩

def Frontier.select (curve : Frontier) (budget : Nat) : Option Nat :=
  curve.powers.findIdx? (fun cost => cost ≤ budget)

def Frontier.plan (curve : Frontier) (entries : Nat) : PowerPlan :=
  planForKeys (curve.ranked.take entries)

def Frontier.minimumPowers (curve : Frontier) : Nat :=
  curve.powers[curve.ranked.length]?.getD 0

theorem frontier_length (bins : LookupBins) (limit : Nat) :
    (frontier bins limit).powers.length = (frontier bins limit).ranked.length + 1 :=
  costsAfter_length _ _ _

theorem frontier_bound (bins : LookupBins) (limit : Nat) :
    (frontier bins limit).ranked.length ≤ limit :=
  List.length_take_le _ _

private theorem take_ranked (bins : LookupBins) (limit entries : Nat) (within : entries ≤ limit) :
    (frontier bins limit).ranked.take entries = rankedKeys (profile bins) entries := by
  simp [frontier, rankedKeys, List.take_take, Nat.min_eq_left within]

theorem frontier_at (bins : LookupBins) (limit entries : Nat) (within : entries ≤ limit) :
    let curve := frontier bins limit
    curve.powers[min entries curve.ranked.length]? =
      some (staticCost bins (rankedKeys (profile bins) entries)) := by
  have takeMin (keys : List PowerKey) :
      keys.take (min entries keys.length) = keys.take entries := by
    by_cases inside : entries ≤ keys.length
    · rw [Nat.min_eq_left inside]
    · rw [Nat.min_eq_right (by omega), List.take_of_length_le (by omega), List.take_of_length_le (by omega)]
  change (costsAfter (savings (profile bins)) (scoreBins (fun _ => 1) bins)
      (rankedKeys (profile bins) limit))[min entries (rankedKeys (profile bins) limit).length]? = _
  rw [costsAfter_at _ _ _ _ (Nat.min_le_right _ _), takeMin]
  rw [show (rankedKeys (profile bins) limit).take entries = rankedKeys (profile bins) entries
    from take_ranked bins limit entries within, RankedPowerCache.rankedCost_eq]

theorem minimumPowers_eq (bins : LookupBins) (limit : Nat) :
    (frontier bins limit).minimumPowers = staticCost bins (rankedKeys (profile bins) limit) := by
  have exactCost := frontier_at bins limit limit (Nat.le_refl _)
  dsimp only at exactCost
  rw [Nat.min_eq_right (frontier_bound bins limit)] at exactCost
  simp [Frontier.minimumPowers, exactCost]

theorem frontierPlan_eq (bins : LookupBins) (limit entries : Nat) (within : entries ≤ limit) :
    (frontier bins limit).plan entries = RankedPowerCache.plan (profile bins) entries := by
  rw [Frontier.plan, take_ranked bins limit entries within]
  rfl

theorem selection_fits (bins : LookupBins) (limit budget entries : Nat)
    (selected : (frontier bins limit).select budget = some entries) :
    entries ≤ (frontier bins limit).ranked.length ∧
    staticCost bins (rankedKeys (profile bins) entries) ≤ budget := by
  obtain ⟨inside, within, _⟩ := List.findIdx?_eq_some_iff_getElem.mp selected
  have size := frontier_length bins limit
  have below : entries ≤ (frontier bins limit).ranked.length := by omega
  have cost := frontier_at bins limit entries (Nat.le_trans below (frontier_bound bins limit))
  dsimp only at cost
  rw [Nat.min_eq_left below, List.getElem?_eq_getElem inside] at cost
  exact ⟨below, (Option.some.inj cost) ▸ decide_eq_true_eq.mp within⟩

theorem selection_minimal (bins : LookupBins) (limit budget entries : Nat)
    (selected : (frontier bins limit).select budget = some entries)
    (other : List PowerKey) (unique : other.Nodup) (fits : other.length ≤ limit)
    (feasible : staticCost bins other ≤ budget) : entries ≤ other.length := by
  by_cases small : other.length < entries
  · obtain ⟨inside, _, earlier⟩ := List.findIdx?_eq_some_iff_getElem.mp selected
    have lowerCost := RankedPowerCache.staticCost_best bins other.length other unique (Nat.le_refl _)
    have atCost := frontier_at bins limit other.length fits
    dsimp only at atCost
    have below := (selection_fits bins limit budget entries selected).1
    rw [Nat.min_eq_left (by omega), List.getElem?_eq_getElem (Nat.lt_trans small inside)] at atCost
    have rejected := earlier other.length small
    have accepted : decide
        ((frontier bins limit).powers[other.length]'(Nat.lt_trans small inside) ≤ budget) = true :=
      decide_eq_true_eq.mpr (by rw [Option.some.inj atCost]; omega)
    exact (rejected accepted).elim
  · omega

theorem selection_infeasible (bins : LookupBins) (limit budget : Nat)
    (rejected : (frontier bins limit).select budget = none)
    (other : List PowerKey) (unique : other.Nodup) (fits : other.length ≤ limit) :
    budget < staticCost bins other := by
  have best := RankedPowerCache.staticCost_best bins limit other unique fits
  have final := frontier_at bins limit limit (Nat.le_refl _)
  have exceeds := List.findIdx?_eq_none_iff.mp rejected _ (List.mem_of_getElem? final)
  have tooLow := of_decide_eq_false exceeds
  omega

theorem selection_plan_size (bins : LookupBins) (limit budget entries : Nat)
    (selected : (frontier bins limit).select budget = some entries) :
    ((frontier bins limit).plan entries).size = entries := by
  have below := (selection_fits bins limit budget entries selected).1
  have fits := Nat.le_trans below (frontier_bound bins limit)
  rw [frontierPlan_eq bins limit entries fits, RankedPowerCache.plan_size, ← take_ranked bins limit entries fits]
  exact List.length_take_of_le below

/-- Skip the continuation entirely when no allowable static table fits. -/
def Frontier.withPlan (curve : Frontier) (budget : Nat) (run : PowerPlan → Except String α) :
    Except String α :=
  match curve.select budget with
  | none => .error s!"hybrid power budget infeasible: minimum {curve.minimumPowers}, budget {budget}"
  | some entries => run (curve.plan entries)

theorem noPlan_noRun (curve : Frontier) (budget : Nat) (run : PowerPlan → Except String α)
    (rejected : curve.select budget = none) :
    curve.withPlan budget run =
      .error s!"hybrid power budget infeasible: minimum {curve.minimumPowers}, budget {budget}" := by
  simp [Frontier.withPlan, rejected]

#print axioms selection_minimal
#print axioms selection_infeasible
#print axioms selection_plan_size
#print axioms noPlan_noRun

end CacheBudgetFrontier
