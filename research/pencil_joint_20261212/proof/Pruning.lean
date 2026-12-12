import Std
namespace Pruning
variable {V I E : Type}

-- A list of rows, one label map per column and a fixed early set.
def lost [DecidableEq V] (early : List V) (f : I → V → V)
    (cols : List I) (v : V) :=
  (cols.filter fun i => decide (f i v ∈ early)).length

theorem injective_count (xs : List V) (ys : List E) (f : V → E)
    (hn : xs.Nodup) (hi : ∀ v ∈ xs, ∀ w ∈ xs, f v = f w → v = w)
    (hs : ∀ v ∈ xs, f v ∈ ys) : xs.length ≤ ys.length := by
  have h : (xs.map f).Nodup := by
    induction xs with
    | nil => simp
    | cons v xs ih =>
      obtain ⟨a,b⟩ := List.nodup_cons.mp hn
      rw [List.map_cons, List.nodup_cons]
      refine ⟨?_, ih b (fun u m w n => hi u (by simp [m]) w (by simp [n]))
        (fun w m => hs w (by simp [m]))⟩
      intro he
      obtain ⟨w,hw,eq⟩ := List.mem_map.mp he
      have e := hi w (by simp [hw]) v (by simp) eq
      subst w
      exact a hw
  have sub : xs.map f ⊆ ys := by
    intro x hx
    obtain ⟨v,hv,rfl⟩ := List.mem_map.mp hx
    exact hs v hv
  simpa using h.length_le_of_subset sub

theorem split [DecidableEq V] (early vs : List V) (f : I → V → V)
    (cols : List I) (i : I) :
    (vs.map (lost early f (i::cols))).sum =
      (vs.filter fun v => decide (f i v ∈ early)).length +
      (vs.map (lost early f cols)).sum := by
  induction vs with
  | nil => simp
  | cons v vs ih =>
    unfold lost at *
    by_cases h : f i v ∈ early <;> simp [h] at ih ⊢ <;> omega

theorem exceptions [DecidableEq V] (early vs : List V) (f : I → V → V)
    (cols : List I) (threshold : Nat)
    (hn : vs.Nodup)
    (hi : ∀ i ∈ cols, ∀ v w, f i v = f i w → v = w)
    (hl : ∀ v ∈ vs, threshold ≤ lost early f cols v) :
    vs.length * threshold ≤ cols.length * early.length := by
  have a : vs.length * threshold ≤ (vs.map (lost early f cols)).sum := by
    clear hn
    induction vs with
    | nil => simp
    | cons v vs ih =>
      have b := ih (fun w m => hl w (by simp [m]))
      have c := hl v (by simp)
      simp only [List.map_cons, List.sum_cons, List.length_cons, Nat.add_mul, Nat.one_mul]
      omega
  apply Nat.le_trans a
  clear hl a
  induction cols with
  | nil =>
    clear hi hn
    induction vs with
    | nil => simp
    | cons v vs ih => simp [lost] at ih ⊢; exact ih
  | cons i cols ih =>
    have b := ih (fun j m => hi j (by simp [m]))
    have c := injective_count (vs.filter fun v => decide (f i v ∈ early)) early
      (f i) (hn.filter _) (fun v _ w _ => hi i (by simp) v w)
      (fun v m => of_decide_eq_true (List.mem_filter.mp m).2)
    rw [split, List.length_cons, Nat.add_mul, Nat.one_mul]
    omega

-- Losing any of three tests can be charged once to that test.
theorem erase (xs : List I) (a b c : I → Bool) :
    xs.length ≤ (xs.filter a).length + (xs.filter b).length +
      (xs.filter c).length +
      (xs.filter fun i => !(a i || b i || c i)).length := by
  induction xs with
  | nil => simp
  | cons i xs ih =>
    cases ha : a i <;> cases hb : b i <;> cases hc : c i <;>
      simp [ha,hb,hc] at ih ⊢ <;> omega

-- The eligible pairs index distinct labels. Each coupon has at
-- most one representative of each orientation.
theorem survivors (pairs : List I) (early crowded loop : I → Bool)
    (edge : I → E) (side : I → Bool) (coupons : List E)
    (size : Nat)
    (hn : pairs.Nodup)
    (all : size ≤ 4 * pairs.length)
    (a : 32 * (pairs.filter early).length ≤ size)
    (b : 8 * (pairs.filter crowded).length ≤ size)
    (c : (pairs.filter loop).length ≤ 1)
    (hs : ∀ i ∈ pairs, early i = false → crowded i = false →
          loop i = false → edge i ∈ coupons)
    (hi : ∀ i ∈ pairs, ∀ j ∈ pairs, side i = side j → edge i = edge j → i = j)
    (large : 64 ≤ size) :
    size ≤ 32 * coupons.length := by
  let keep := fun i => !(early i || crowded i || loop i)
  let good := pairs.filter keep
  have d := erase pairs early crowded loop
  have e : good.length = (good.filter side).length +
      (good.filter fun i => !side i).length := by
    generalize good = xs
    induction xs with
    | nil => simp
    | cons i xs ih => cases h : side i <;> simp [h] <;> omega
  have bound : ∀ test : I → Bool, ∀ z : Bool,
      (∀ i, test i = true → side i = z) →
      (good.filter test).length ≤ coupons.length := by
    intro test z ht
    apply injective_count _ _ edge ((hn.filter keep).filter test)
    · intro i m j n
      obtain ⟨mi,ti⟩ := List.mem_filter.mp m
      obtain ⟨mj,tj⟩ := List.mem_filter.mp n
      exact hi i (List.mem_filter.mp mi).1 j (List.mem_filter.mp mj).1
        ((ht i ti).trans (ht j tj).symm)
    · intro i m
      obtain ⟨mi,ki⟩ := List.mem_filter.mp (List.mem_filter.mp m).1
      simp [keep] at ki
      exact hs i mi ki.1.1 ki.1.2 ki.2
  have u := bound side true (fun _ h => h)
  have v := bound (fun i => !side i) false (fun _ h => by simpa using h)
  change pairs.length ≤ _ + good.length at d
  omega

end Pruning
#print axioms Pruning.injective_count
#print axioms Pruning.split
#print axioms Pruning.exceptions
#print axioms Pruning.erase
#print axioms Pruning.survivors
