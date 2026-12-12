import CanonicalRankMarginals

namespace AggregateWitness

open CanonicalRankMarginals (sumMap sumMap_cons)
open DirectOrderReplay (Work)

abbrev Key := List Nat × Nat

structure Estimate where
  key : Key
  lower : Nat
  upper : Nat

structure Measurement where
  counts : List Nat
  chain : Nat
  weight : Nat
  deriving Lean.ToJson

structure Refinement where
  ceiling : Nat
  work : Work
  measured : Array Measurement

def estimateCeiling (estimates : List Estimate) : Nat :=
  sumMap Estimate.upper estimates

private def unresolved (edge : Estimate) : Bool :=
  edge.lower < edge.upper

private def uncertainty (edge : Estimate) : Nat :=
  edge.upper - edge.lower

private def refineLoop (target : Nat) (measure : Key → Nat × Work) :
    List Estimate → Nat → Nat → Work → Array Measurement → Except String Refinement
  | pending, confirmed, remaining, work, rows =>
    let ceiling := confirmed + remaining
    if ceiling ≤ target then .ok ⟨ceiling, work, rows⟩
    else
      match pending with
      | [] => .error s!"aggregate witness cost {confirmed} exceeds claimed upper {target}"
      | edge :: rest =>
        let (exact, used) := measure edge.key
        refineLoop target measure rest (confirmed + exact) (remaining - edge.upper)
          (work.add used) (rows.push ⟨edge.key.1, edge.key.2, exact⟩)

/-- Refine widest intervals first. Equal uncertainties retain their witness order. -/
def refine (target : Nat) (measure : Key → Nat × Work)
    (estimates : List Estimate) : Except String Refinement :=
  let certain := estimates.filter (fun edge => !unresolved edge)
  let pending := (estimates.filter unresolved).mergeSort
    (fun lhs rhs => uncertainty rhs ≤ uncertainty lhs)
  refineLoop target measure pending (estimateCeiling certain) (estimateCeiling pending) {} #[]

private def covers (actual : Key → Nat) (estimates : List Estimate) : Prop :=
  ∀ e ∈ estimates, e.lower ≤ actual e.key ∧ actual e.key ≤ e.upper

private theorem sum_le_ceiling (actual : Key → Nat) (estimates : List Estimate)
    (valid : covers actual estimates) :
    sumMap (fun e => actual e.key) estimates ≤ estimateCeiling estimates := by
  induction estimates with
  | nil => exact Nat.le_refl _
  | cons e rest ih =>
    exact Nat.add_le_add (valid e (by simp)).2 (ih (fun r mem => valid r (List.mem_cons_of_mem _ mem)))

private theorem refineLoop_spec (target : Nat) (measure : Key → Nat × Work) (actual : Key → Nat)
    (measured : ∀ key, (measure key).1 = actual key) (pending : List Estimate)
    (valid : covers actual pending) (confirmed remaining : Nat) (work : Work) (rows : Array Measurement)
    (same : remaining = estimateCeiling pending) :
    let truth := confirmed + sumMap (fun e => actual e.key) pending
    match refineLoop target measure pending confirmed remaining work rows with
    | .ok result => truth ≤ result.ceiling ∧ result.ceiling ≤ target
    | .error _ => target < truth := by
  induction pending generalizing confirmed remaining work rows with
  | nil =>
    subst remaining
    by_cases within : confirmed ≤ target <;> simp [estimateCeiling, refineLoop, within] <;> omega
  | cons edge rest ih =>
    by_cases within : confirmed + remaining ≤ target
    · simp only [refineLoop, within, ↓reduceIte]
      exact ⟨Nat.add_le_add_left (same ▸ sum_le_ceiling actual (edge :: rest) valid) confirmed, True.intro⟩
    · have restValid : covers actual rest := fun e mem => valid e (List.mem_cons_of_mem _ mem)
      have remainder : remaining - edge.upper = estimateCeiling rest := by
        rw [same]
        simp [estimateCeiling, Nat.add_comm edge.upper]
      simpa [refineLoop, within, measured, Nat.add_assoc] using
        ih restValid (confirmed + (measure edge.key).1) (remaining - edge.upper)
          (work.add (measure edge.key).2)
          (rows.push ⟨edge.key.1, edge.key.2, (measure edge.key).1⟩) remainder

private theorem sumMap_perm (f : α → Nat) (xs ys : List α) (perm : xs.Perm ys) :
    sumMap f xs = sumMap f ys := by
  induction perm with
  | nil => rfl
  | cons _ _ ih => simp [ih]
  | swap _ _ _ => simp; omega
  | trans _ _ left right => exact left.trans right

private theorem sumMap_partition (p : α → Bool) (f : α → Nat) (xs : List α) :
    sumMap f (xs.filter (fun x => !p x)) + sumMap f (xs.filter p) = sumMap f xs := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    cases h : p x <;> simp [List.filter_cons, h] <;> omega

theorem refine_spec (target : Nat) (measure : Key → Nat × Work) (actual : Key → Nat)
    (measured : ∀ key, (measure key).1 = actual key) (estimates : List Estimate)
    (valid : ∀ e ∈ estimates, e.lower ≤ actual e.key ∧ actual e.key ≤ e.upper) :
    let truth := sumMap (fun e => actual e.key) estimates
    match refine target measure estimates with
    | .ok result => truth ≤ result.ceiling ∧ result.ceiling ≤ target
    | .error _ => target < truth := by
  let certain := estimates.filter (fun edge => !unresolved edge)
  let pending := (estimates.filter unresolved).mergeSort
    (fun lhs rhs => uncertainty rhs ≤ uncertainty lhs)
  have order : pending.Perm (estimates.filter unresolved) := List.mergeSort_perm _ _
  have pendingValid : covers actual pending := fun e mem =>
    valid e (List.mem_filter.mp (order.mem_iff.mp mem)).1
  have certainExact : estimateCeiling certain = sumMap (fun e => actual e.key) certain := by
    apply CanonicalRankMarginals.sumMap_congr
    intro e mem
    obtain ⟨found, closed⟩ := List.mem_filter.mp mem
    have bracket := valid e found
    simp [unresolved] at closed
    omega
  have sumExact : estimateCeiling certain + sumMap (fun e => actual e.key) pending =
      sumMap (fun e => actual e.key) estimates := by
    rw [certainExact, sumMap_perm _ _ _ order, sumMap_partition]
  simpa only [refine, ← sumExact] using
    refineLoop_spec target measure actual measured pending pendingValid (estimateCeiling certain)
      (estimateCeiling pending) {} #[] rfl

theorem refine_accepts (target : Nat) (measure : Key → Nat × Work) (actual : Key → Nat)
    (measured : ∀ key, (measure key).1 = actual key) (estimates : List Estimate)
    (valid : ∀ e ∈ estimates, e.lower ≤ actual e.key ∧ actual e.key ≤ e.upper)
    (result : Refinement) (accepted : refine target measure estimates = .ok result) :
    sumMap (fun e => actual e.key) estimates ≤ result.ceiling ∧ result.ceiling ≤ target := by
  simpa [accepted] using refine_spec target measure actual measured estimates valid

theorem refine_rejects (target : Nat) (measure : Key → Nat × Work) (actual : Key → Nat)
    (measured : ∀ key, (measure key).1 = actual key) (estimates : List Estimate)
    (valid : ∀ e ∈ estimates, e.lower ≤ actual e.key ∧ actual e.key ≤ e.upper)
    (tooHigh : target < sumMap (fun e => actual e.key) estimates) :
    ∃ reason, refine target measure estimates = .error reason := by
  cases outcome : refine target measure estimates with
  | error reason => exact ⟨reason, rfl⟩
  | ok result =>
    have bounds := refine_accepts target measure actual measured estimates valid result outcome
    omega

#print axioms refine_accepts
#print axioms refine_rejects

end AggregateWitness
