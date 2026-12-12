import Std

namespace CanonicalHistogram

/-- Store the largest raw rank first. Reversing gives the planner's weakly increasing order. -/
def tuples : Nat → Nat → List (List Nat)
  | _, 0 => [[]]
  | 0, _ + 1 => []
  | n + 1, k + 1 => tuples n (k + 1) ++ (tuples (n + 1) k).map (List.cons n)
termination_by n k => (n, k)

/-- Length, raw-rank bounds, and weak ordering characterize a canonical tuple. -/
def Valid (n k : Nat) (ranks : List Nat) : Prop :=
  ranks.length = k ∧ ranks.Pairwise (· ≥ ·) ∧ ∀ r ∈ ranks, r < n

theorem mem_tuples (n k : Nat) (ranks : List Nat) :
    ranks ∈ tuples n k ↔ Valid n k ranks := by
  cases k with
  | zero =>
    cases ranks <;> simp [tuples, Valid]
  | succ k =>
    cases n with
    | zero =>
      cases ranks with
      | nil => simp [tuples, Valid]
      | cons r rest =>
        simp only [tuples, List.not_mem_nil, false_iff]
        exact fun h => Nat.not_lt_zero r (h.2.2 r (by simp))
    | succ n =>
      cases ranks with
      | nil => simp [tuples, mem_tuples n (k + 1), Valid]
      | cons r rest =>
        simp only [tuples, List.mem_append, List.mem_map, mem_tuples n (k + 1),
          mem_tuples (n + 1) k]
        constructor
        · rintro (old | ⟨tail, h, eq⟩)
          · exact ⟨old.1, old.2.1, fun x hx => Nat.lt_succ_of_lt (old.2.2 x hx)⟩
          · cases eq
            refine ⟨by simpa using h.1, List.pairwise_cons.mpr ⟨?_, h.2.1⟩, ?_⟩
            · exact fun x hx => Nat.le_of_lt_succ (h.2.2 x hx)
            · intro x hx
              rcases List.mem_cons.mp hx with rfl | hx
              · exact Nat.lt_succ_self _
              · exact h.2.2 x hx
        · intro h
          have bound := h.2.2 r (by simp)
          rcases Nat.eq_or_lt_of_le (Nat.le_of_lt_succ bound) with rfl | lt
          · right
            exact ⟨rest, ⟨by simpa using h.1, (List.pairwise_cons.mp h.2.1).2,
              fun x hx => h.2.2 x (List.mem_cons_of_mem _ hx)⟩, rfl⟩
          · left
            refine ⟨h.1, h.2.1, ?_⟩
            intro x hx
            rcases List.mem_cons.mp hx with rfl | hx
            · exact lt
            · exact Nat.lt_of_le_of_lt ((List.pairwise_cons.mp h.2.1).1 x hx) lt
termination_by (n, k)
decreasing_by
  all_goals
    simp_wf
    subst_vars
    first | apply Prod.Lex.left; omega | apply Prod.Lex.right; omega

theorem tuples_nodup (n k : Nat) : (tuples n k).Nodup := by
  cases k with
  | zero => simp [tuples]
  | succ k =>
    cases n with
    | zero => simp [tuples]
    | succ n =>
      rw [tuples, List.Nodup, List.pairwise_append]
      refine ⟨tuples_nodup n (k + 1), ?_, ?_⟩
      · rw [List.pairwise_map]
        exact (tuples_nodup (n + 1) k).imp (by simp)
      · intro a ha b hb eq
        obtain ⟨rest, _, rfl⟩ := List.mem_map.mp hb
        have valid := (mem_tuples n (k + 1) a).mp ha
        have hn := valid.2.2 n (by simp [eq])
        exact (Nat.lt_irrefl n) hn
termination_by (n, k)
decreasing_by
  all_goals
    simp_wf
    subst_vars
    first | apply Prod.Lex.left; omega | apply Prod.Lex.right; omega

theorem mem_increasing_tuples (n k : Nat) (ranks : List Nat) :
    ranks ∈ (tuples n k).map List.reverse ↔
      ranks.length = k ∧ ranks.Pairwise (· ≤ ·) ∧ ∀ r ∈ ranks, r < n := by
  have reversed : ranks ∈ (tuples n k).map List.reverse ↔ ranks.reverse ∈ tuples n k := by
    constructor
    · rintro h
      obtain ⟨rest, mem, rfl⟩ := List.mem_map.mp h
      simpa using mem
    · intro h
      exact List.mem_map.mpr ⟨ranks.reverse, h, List.reverse_reverse ranks⟩
  rw [reversed, mem_tuples]
  simp [Valid, List.pairwise_reverse]

variable {State : Type}

/-- A bin contains a key and its multiplicity. Repeated keys are allowed before merging. -/
abbrev Bins (State : Type) := List (State × Nat)

def expand (bins : Bins State) : List State :=
  bins.flatMap fun (key, mass) => List.replicate mass key

def massAt [DecidableEq State] (target : State) : Bins State → Nat
  | [] => 0
  | (key, mass) :: rest => (if key = target then mass else 0) + massAt target rest

theorem massAt_expand [DecidableEq State] (target : State) (bins : Bins State) :
    massAt target bins = (expand bins).count target := by
  induction bins with
  | nil => rfl
  | cons bin bins ih =>
    cases bin with
    | mk key mass =>
      change (if key = target then mass else 0) + massAt target bins =
        ((List.replicate mass key) ++ expand bins).count target
      simp [List.count_append, List.count_replicate, ← ih]

/-- Updating a key multiplies its state and carries its entire multiplicity to the result. -/
def translate (mul : State → State → State) (state : State) (bins : Bins State) : Bins State :=
  bins.map fun (key, mass) => (mul key state, mass)

theorem expand_append (left right : Bins State) :
    expand (left ++ right) = expand left ++ expand right := List.flatMap_append

theorem massAt_append [DecidableEq State] (target : State) (left right : Bins State) :
    massAt target (left ++ right) = massAt target left + massAt target right := by
  simp only [massAt_expand, expand_append, List.count_append]

theorem expand_translate (mul : State → State → State) (state : State) (bins : Bins State) :
    expand (translate mul state bins) = (expand bins).map (mul · state) := by
  simp [expand, translate, List.flatMap_map, List.map_flatMap]

/-- Each layer can read the preceding layer after its update at the current rank. -/
def layers (one : State) (mul : State → State → State) (state : Nat → State) :
    Nat → Nat → Bins State
  | _, 0 => [(one, 1)]
  | 0, _ + 1 => []
  | n + 1, k + 1 => layers one mul state n (k + 1) ++
      translate mul (state n) (layers one mul state (n + 1) k)
termination_by n k => (n, k)

/-- Appending a new highest rank multiplies its state onto the tuple's product. -/
def value (one : State) (mul : State → State → State) (state : Nat → State) :
    List Nat → State
  | [] => one
  | r :: rest => mul (value one mul state rest) (state r)

theorem expand_layers (one : State) (mul : State → State → State) (state : Nat → State)
    (n k : Nat) : expand (layers one mul state n k) = (tuples n k).map (value one mul state) := by
  cases k with
  | zero => simp [layers, tuples, value, expand]
  | succ k =>
    cases n with
    | zero => simp [layers, tuples, expand]
    | succ n =>
      simp [layers, tuples, expand_append, expand_translate, expand_layers one mul state n (k + 1),
        expand_layers one mul state (n + 1) k, List.map_map, Function.comp_def, value]
termination_by (n, k)
decreasing_by
  all_goals
    simp_wf
    subst_vars
    first | apply Prod.Lex.left; omega | apply Prod.Lex.right; omega

theorem layer_counts [DecidableEq State] (one : State) (mul : State → State → State) (state : Nat → State)
    (target : State) (n k : Nat) :
    massAt target (layers one mul state n k) =
      ((tuples n k).map (value one mul state)).count target := by
  rw [massAt_expand, expand_layers]

/-- Merging bins with equal keys preserves every subsequent translation and accumulation. -/
theorem merge_preserves_update [DecidableEq State] (mul : State → State → State) (state target : State)
    (old bins merged : Bins State) (same : ∀ key, massAt key bins = massAt key merged) :
    massAt target (old ++ translate mul state bins) =
      massAt target (old ++ translate mul state merged) := by
  rw [massAt_expand, massAt_expand, expand_append, expand_append, expand_translate, expand_translate]
  have perm : (expand bins).Perm (expand merged) :=
    List.perm_iff_count.mpr (fun key => by simpa only [← massAt_expand] using same key)
  exact List.perm_iff_count.mp ((List.Perm.refl _).append (perm.map _)) target

/-- Sum the completed top layer for every successive child rank. -/
def weighted (one : State) (mul : State → State → State) (state : Nat → State)
    (k : Nat) : Nat → Bins State
  | 0 => []
  | n + 1 => weighted one mul state k n ++ layers one mul state (n + 1) k

def visits (k : Nat) : Nat → List (Nat × List Nat)
  | 0 => []
  | n + 1 => visits k n ++ (tuples (n + 1) k).map (fun ranks => (n, ranks))

theorem mem_visits (k n child : Nat) (ranks : List Nat) :
    (child, ranks) ∈ visits k n ↔ child < n ∧ Valid (child + 1) k ranks := by
  induction n with
  | zero => simp [visits]
  | succ n ih =>
    simp only [visits, List.mem_append, ih, List.mem_map]
    constructor
    · rintro (⟨bound, valid⟩ | ⟨rest, mem, eq⟩)
      · exact ⟨Nat.lt_succ_of_lt bound, valid⟩
      · cases eq
        exact ⟨Nat.lt_succ_self _, (mem_tuples _ _ _).mp mem⟩
    · rintro ⟨bound, valid⟩
      rcases Nat.eq_or_lt_of_le (Nat.le_of_lt_succ bound) with rfl | lt
      · exact Or.inr ⟨ranks, (mem_tuples _ _ _).mpr valid, rfl⟩
      · exact Or.inl ⟨lt, valid⟩

theorem visits_nodup (k n : Nat) : (visits k n).Nodup := by
  induction n with
  | zero => simp [visits]
  | succ n ih =>
    rw [visits, List.Nodup, List.pairwise_append]
    refine ⟨ih, ?_, ?_⟩
    · rw [List.pairwise_map]
      exact (tuples_nodup (n + 1) k).imp (by simp)
    · rintro ⟨child, ranks⟩ ha b hb eq
      obtain ⟨rest, _, rfl⟩ := List.mem_map.mp hb
      have bound := ((mem_visits k n child ranks).mp ha).1
      cases eq
      exact (Nat.lt_irrefl n) bound

theorem expand_weighted (one : State) (mul : State → State → State)
    (state : Nat → State) (k n : Nat) :
    expand (weighted one mul state k n) =
      (visits k n).map (fun visit => value one mul state visit.2) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp [weighted, visits, expand_append, expand_layers, ih, List.map_map, Function.comp_def]

theorem weighted_counts [DecidableEq State] (one : State) (mul : State → State → State)
    (state : Nat → State) (target : State) (k n : Nat) :
    massAt target (weighted one mul state k n) =
      ((visits k n).map (fun visit => value one mul state visit.2)).count target := by
  rw [massAt_expand, expand_weighted]

def convolve (mul : State → State → State) (left right : Bins State) : Bins State :=
  left.flatMap fun (x, a) => right.map fun (y, b) => (mul x y, a * b)

def independent (mul : State → State → State) (left right : List State) : List State :=
  left.flatMap fun x => right.map (mul x)

private theorem count_scaled [DecidableEq State] (mul : State → State → State)
    (x target : State) (a : Nat) (right : Bins State) :
    massAt target (right.map fun (y, b) => (mul x y, a * b)) =
      a * ((expand right).map (mul x)).count target := by
  induction right with
  | nil => simp [massAt, expand]
  | cons bin rest ih =>
    obtain ⟨y, b⟩ := bin
    change (if mul x y = target then a * b else 0) +
      massAt target (rest.map fun (y, b) => (mul x y, a * b)) =
      a * (((List.replicate b y) ++ expand rest).map (mul x)).count target
    simp [ih, List.count_append, List.count_replicate, Nat.mul_add]
    split <;> simp_all

private theorem count_repeated [DecidableEq State] (x target : State)
    (a : Nat) (f : State → List State) :
    ((List.replicate a x).flatMap f).count target = a * (f x).count target := by
  induction a with
  | zero => simp
  | succ a ih =>
    rw [List.replicate_succ, List.flatMap_cons, List.count_append, ih, Nat.succ_mul, Nat.add_comm]

/-- Each pair contributes the product of the two bin masses. -/
theorem convolution_counts [DecidableEq State] (mul : State → State → State)
    (target : State) (left right : Bins State) :
    massAt target (convolve mul left right) =
      (independent mul (expand left) (expand right)).count target := by
  induction left with
  | nil => rfl
  | cons bin rest ih =>
    obtain ⟨x, a⟩ := bin
    change massAt target ((right.map fun (y, b) => (mul x y, a * b)) ++
      convolve mul rest right) =
      (independent mul (List.replicate a x ++ expand rest) (expand right)).count target
    rw [massAt_append, count_scaled, ih]
    simp only [independent, List.flatMap_append, List.count_append, count_repeated]

theorem independent_perm (mul : State → State → State)
    {a b c d : List State} (left : a.Perm b) (right : c.Perm d) :
    (independent mul a c).Perm (independent mul b d) := by
  unfold independent
  refine (left.flatMap_right _).trans ?_
  clear left
  induction b with
  | nil => exact .nil
  | cons x rest ih =>
    simp only [List.flatMap_cons]
    exact (right.map (mul x)).append ih

/-- A merged histogram gives the same convolution, including when used as an intermediate. -/
theorem merge_preserves_convolution [DecidableEq State] (mul : State → State → State)
    (target : State) {a b c d : Bins State}
    (left : ∀ key, massAt key a = massAt key b) (right : ∀ key, massAt key c = massAt key d) :
    massAt target (convolve mul a c) = massAt target (convolve mul b d) := by
  rw [convolution_counts, convolution_counts]
  have l : (expand a).Perm (expand b) :=
    List.perm_iff_count.mpr (fun key => by simpa only [← massAt_expand] using left key)
  have r : (expand c).Perm (expand d) :=
    List.perm_iff_count.mpr (fun key => by simpa only [← massAt_expand] using right key)
  exact List.perm_iff_count.mp (independent_perm mul l r) target

section BinaryExample

private abbrev Point := Fin 2 × Fin 2

private def point (raw : Nat) : Point :=
  let residue := Fin.ofNat' 2 raw
  (residue, 1 - residue)

private def multiply (x y : Point) : Point := (x.1 * y.1, x.2 * y.2)

-- Ranks zero and two have the same state. Both one-rank choices still contribute.
example : point 0 = point 2 ∧ massAt (0, 1) (layers (1, 1) multiply point 3 1) = 2 := by
  rw [layer_counts]
  simp [tuples]
  decide

-- The two mixed-support parent tuples contribute to the zero bin at three child visits.
example : massAt (0, 0) (weighted (1, 1) multiply point 2 3) = 3 := by
  rw [weighted_counts]
  simp [visits, tuples]
  decide

-- Independent raw choices from two chains also preserve the zero bin's mass.
example : massAt (0, 0)
    (convolve multiply (layers (1, 1) multiply point 3 1) (layers (1, 1) multiply point 2 1))
    = 3 := by
  rw [convolution_counts, expand_layers, expand_layers]
  simp [tuples, independent]
  decide

end BinaryExample

#print axioms mem_tuples
#print axioms tuples_nodup
#print axioms mem_increasing_tuples
#print axioms layer_counts
#print axioms mem_visits
#print axioms visits_nodup
#print axioms weighted_counts
#print axioms merge_preserves_update
#print axioms convolution_counts
#print axioms merge_preserves_convolution

end CanonicalHistogram
