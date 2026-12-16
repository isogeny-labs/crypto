import PrefixReplayProof
import OrderInterval

namespace CanonicalSymmetry

def representative (ranks : List Nat) : List Nat :=
  ranks.mergeSort

theorem representative_perm (ranks : List Nat) : (representative ranks).Perm ranks :=
  List.mergeSort_perm _ _

theorem representative_sorted (ranks : List Nat) : (representative ranks).Pairwise (· ≤ ·) := by
  have sorted := List.sorted_mergeSort (le := fun a b : Nat => a ≤ b)
    (fun _ _ _ ab bc => decide_eq_true (Nat.le_trans (of_decide_eq_true ab) (of_decide_eq_true bc)))
    (fun a b => by simp [Nat.le_total a b]) ranks
  exact sorted.imp of_decide_eq_true

private theorem sorted_perm_eq {left right : List Nat} (perm : left.Perm right)
    (leftSorted : left.Pairwise (· ≤ ·)) (rightSorted : right.Pairwise (· ≤ ·)) : left = right := by
  induction left generalizing right with
  | nil => exact perm.symm.eq_nil.symm
  | cons x xs ih =>
    cases right with
    | nil => have := perm.length_eq; simp at this
    | cons y ys =>
      have minimum (a b : Nat) (tail : List Nat) (ordered : (a :: tail).Pairwise (· ≤ ·))
          (mem : b ∈ a :: tail) : a ≤ b := by
        rcases List.mem_cons.mp mem with rfl | mem
        · exact Nat.le_refl _
        · exact (List.pairwise_cons.mp ordered).1 _ mem
      have xy := minimum x y xs leftSorted (perm.mem_iff.mpr (by simp))
      have yx := minimum y x ys rightSorted (perm.mem_iff.mp (by simp))
      have equal := Nat.le_antisymm xy yx
      subst y
      congr 1
      exact ih perm.cons_inv (List.pairwise_cons.mp leftSorted).2 (List.pairwise_cons.mp rightSorted).2

theorem representative_unique (raw sorted : List Nat) (orbit : sorted.Perm raw)
    (ordered : sorted.Pairwise (· ≤ ·)) : sorted = representative raw :=
  sorted_perm_eq (orbit.trans (representative_perm raw).symm) ordered (representative_sorted raw)

inductive ChainOrbit : List (List Nat) → List (List Nat) → Prop
  | nil : ChainOrbit [] []
  | cons : List.Perm a b → ChainOrbit tail suffix → ChainOrbit (a :: tail) (b :: suffix)

theorem normalize_orbit (chains : List (List Nat)) :
    ChainOrbit (chains.map representative) chains := by
  induction chains with
  | nil => exact .nil
  | cons chain rest ih => exact .cons (representative_perm chain) ih

theorem normalize_unique {input normal : List (List Nat)} (orbit : ChainOrbit normal input)
    (sorted : ∀ chain ∈ normal, chain.Pairwise (· ≤ ·)) :
    normal = input.map representative := by
  induction orbit with
  | nil => rfl
  | @cons a b tail suffix perm _ ih =>
    rw [List.map_cons, ← ih (fun chain mem => sorted chain (List.mem_cons_of_mem _ mem)),
      representative_unique b a perm (sorted a (by simp))]

/-- Residue conversion preserves multiplicity after the raw representative is chosen. -/
theorem representative_residues {α : Type} (raw : List Nat) (residue : Nat → α) :
    ((representative raw).map residue).Perm (raw.map residue) :=
  (representative_perm raw).map residue

def canonicalParents (bound assigned : Nat) : List (List Nat) :=
  (CanonicalHistogram.tuples bound assigned).map List.reverse

theorem representative_is_replay_parent (raw : List Nat) (bound : Nat)
    (valid : ∀ r ∈ raw, r < bound) :
    representative raw ∈ canonicalParents bound raw.length := by
  apply (CanonicalHistogram.mem_increasing_tuples _ _ _).mpr
  exact ⟨(representative_perm raw).length_eq, representative_sorted raw,
    fun r h => valid r ((representative_perm raw).mem_iff.mp h)⟩

theorem replay_parent_unique (raw parent : List Nat) (bound : Nat)
    (legal : parent ∈ canonicalParents bound raw.length) (orbit : parent.Perm raw) :
    parent = representative raw :=
  representative_unique raw parent orbit ((CanonicalHistogram.mem_increasing_tuples _ _ _).mp legal).2.1

theorem child_visit_iff (bound assigned child : Nat) (parent : List Nat)
    (valid : parent ∈ canonicalParents bound assigned) :
    child ∈ DirectOrderReplay.rankChildren bound parent.reverse ↔
      parent ++ [child] ∈ canonicalParents bound (assigned + 1) := by
  obtain ⟨len, ordered, below⟩ := (CanonicalHistogram.mem_increasing_tuples _ _ _).mp valid
  have desc : parent.reverse.Pairwise (· ≥ ·) := by simpa [List.pairwise_reverse] using ordered
  rw [DirectOrderReplay.mem_rankChildren bound child parent.reverse desc,
    canonicalParents, CanonicalHistogram.mem_increasing_tuples]
  simp only [List.mem_reverse, List.length_append, List.length_singleton, len, List.pairwise_append,
    List.pairwise_singleton, true_and, List.mem_singleton, List.mem_append]
  constructor
  · rintro ⟨childBound, ge⟩
    refine ⟨⟨ordered, fun a mem _ eq => eq ▸ ge a mem⟩, ?_⟩
    rintro a (mem | rfl)
    · exact below a mem
    · exact childBound
  · rintro ⟨⟨_, cross⟩, bounds⟩
    exact ⟨bounds child (Or.inr rfl), fun a mem => cross a mem child rfl⟩

#print axioms representative_unique
#print axioms normalize_unique
#print axioms representative_residues
#print axioms child_visit_iff


open DirectOrderReplay (swapPowers verifySwap)

def swapIndex (i j k : Fin n) : Fin n :=
  if k = i then j else if k = j then i else k

theorem swapIndex_involutive (i j k : Fin n) : swapIndex i j (swapIndex i j k) = k := by
  by_cases same : i = j
  · subst j; by_cases ki : k = i <;> simp [swapIndex, ki]
  · by_cases ki : k = i
    · subst k; simp [swapIndex, same, Ne.symm same]
    · by_cases kj : k = j
      · subst k; simp [swapIndex, same, Ne.symm same]
      · simp [swapIndex, ki, kj]

private theorem permutation_of_unique_mem {α : Type} [DecidableEq α] {left right : List α}
    (l : left.Nodup) (r : right.Nodup) (mem : ∀ x, x ∈ left ↔ x ∈ right) : left.Perm right := by
  apply List.perm_iff_count.mpr
  intro key
  rw [DirectOrderReplay.count_of_nodup key left l, DirectOrderReplay.count_of_nodup key right r]
  simp [mem key]

theorem swap_finRange (i j : Fin n) :
    ((List.finRange n).map (swapIndex i j)).Perm (List.finRange n) := by
  have allUnique (m : Nat) : (List.finRange m).Nodup := by
    induction m with
    | zero => simp
    | succ m ih =>
      rw [List.finRange_succ, List.nodup_cons]
      refine ⟨?_, ?_⟩
      · simp only [List.mem_map, not_exists, not_and]
        intro x _ equal
        have value := congrArg Fin.val equal
        simp at value
      · rw [List.Nodup, List.pairwise_map]
        exact ih.imp (fun neq eq => neq (Fin.succ_inj.mp eq))
  have unique := allUnique n
  refine permutation_of_unique_mem ?_ unique ?_
  · rw [List.Nodup, List.pairwise_map]
    exact unique.imp (fun neq eq => neq (by simpa only [swapIndex_involutive] using congrArg (swapIndex i j) eq))
  · intro k
    constructor
    · intro _
      exact OrderInterval.mem_finRange k
    · intro _
      exact List.mem_map.mpr ⟨swapIndex i j k, OrderInterval.mem_finRange _, swapIndex_involutive i j k⟩

def termProduct (point powers : Fin n → Nat) : Nat :=
  ((List.finRange n).map (fun i => point i ^ powers i)).foldr (· * ·) 1

theorem termProduct_swap (point powers : Fin n → Nat) (i j : Fin n) :
    termProduct (fun k => point (swapIndex i j k)) powers =
      termProduct point (fun k => powers (swapIndex i j k)) := by
  have p := (swap_finRange i j).map (fun k => point k ^ powers (swapIndex i j k))
  have folds := p.foldr_eq' (f := (· * ·)) (fun x _ y _ z => by
    change y * (x * z) = x * (y * z)
    rw [← Nat.mul_assoc, Nat.mul_comm y x, Nat.mul_assoc]) 1
  simpa [termProduct, List.map_map, Function.comp_def, swapIndex_involutive] using folds

private theorem swapPowers_get (powers : Array Nat) (arity : powers.size = n)
    (i j k : Fin n) :
    (swapPowers i.val j.val powers)[k.val]! = powers[(swapIndex i j k).val]! := by
  have hi : i.val < powers.size := by simp [arity]
  have hj : j.val < powers.size := by simp [arity]
  have hk : k.val < powers.size := by simp [arity]
  simp only [swapPowers, Array.swapIfInBounds, hi, hj, ↓reduceDIte]
  rw [getElem!_pos _ _ (by simpa using hk), Array.getElem_swap' hk]
  by_cases ki : k = i
  · subst k
    simp [swapIndex, getElem!_pos powers j.val hj]
  · by_cases kj : k = j
    · subst k
      simp [swapIndex, ki, getElem!_pos powers i.val hi, show j.val ≠ i.val from fun h => ki (Fin.ext h)]
    · simp [swapIndex, ki, kj, getElem!_pos powers k.val hk,
        show k.val ≠ i.val from fun h => ki (Fin.ext h), show k.val ≠ j.val from fun h => kj (Fin.ext h)]

private theorem swapPowers_twice (powers : Array Nat) (arity : powers.size = n) (i j : Fin n) :
    swapPowers i.val j.val (swapPowers i.val j.val powers) = powers := by
  have hi : i.val < powers.size := by simp [arity]
  have hj : j.val < powers.size := by simp [arity]
  simp [swapPowers, Array.swapIfInBounds, hi, hj]

def swappedTerm (i j : Fin n) (term : Array Nat × Nat) : Array Nat × Nat :=
  (swapPowers i.val j.val term.1, term.2)

def polynomialValue (modulus : Nat) (terms : List (Array Nat × Nat)) (point : Fin n → Nat) : Nat :=
  (terms.map (fun (powers, c) => c * termProduct point (fun i => powers[i.val]!))).sum % modulus

theorem swapped_polynomial_value (modulus : Nat) (terms : List (Array Nat × Nat)) (point : Fin n → Nat)
    (i j : Fin n) (shape : ∀ term ∈ terms, term.1.size = n) :
    polynomialValue modulus terms (fun k => point (swapIndex i j k)) =
      polynomialValue modulus (terms.map (swappedTerm i j)) point := by
  unfold polynomialValue
  rw [List.map_map]
  congr 2
  apply List.map_congr_left
  intro term mem
  obtain ⟨powers, c⟩ := term
  simp only [Function.comp_def, swappedTerm]
  rw [termProduct_swap]
  have pulled : (fun k : Fin n => (swapPowers i.val j.val powers)[k.val]!) =
      (fun k : Fin n => powers[(swapIndex i j k).val]!) :=
    funext (swapPowers_get powers (shape _ mem) i j)
  rw [pulled]


/-- Invariants of the normalized term list and its coefficient index. -/
structure PreparedSupport (n : Nat) (terms : List (Array Nat × Nat))
    (coefficients : Std.HashMap (List Nat) Nat) : Prop where
  shape : ∀ term ∈ terms, term.1.size = n
  unique : terms.Nodup
  nonzero : ∀ term ∈ terms, term.2 ≠ 0
  ofLookup : ∀ powers coefficient, coefficient ≠ 0 →
    coefficients[powers.toList]?.getD 0 = coefficient → (powers, coefficient) ∈ terms

private theorem swappedTerm_twice (term : Array Nat × Nat) (i j : Fin n)
    (wellShaped : term.1.size = n) : swappedTerm i j (swappedTerm i j term) = term := by
  obtain ⟨powers, c⟩ := term
  simp [swappedTerm, swapPowers_twice powers wellShaped i j]

theorem verified_swap_perm (terms : List (Array Nat × Nat)) (coefficients : Std.HashMap (List Nat) Nat)
    (i j : Fin n) (prepared : PreparedSupport n terms coefficients)
    (verified : verifySwap coefficients terms i.val j.val = true) :
    (terms.map (swappedTerm i j)).Perm terms := by
  have closed (term : Array Nat × Nat) (mem : term ∈ terms) : swappedTerm i j term ∈ terms := by
    have approved := List.all_eq_true.mp verified term mem
    exact prepared.ofLookup _ _ (prepared.nonzero term mem) (beq_iff_eq.mp approved)
  refine permutation_of_unique_mem ?_ prepared.unique ?_
  · rw [List.Nodup, List.pairwise_map]
    apply prepared.unique.imp_of_mem
    intro a b ha hb neq same
    apply neq
    simpa only [swappedTerm_twice a i j (prepared.shape _ ha), swappedTerm_twice b i j (prepared.shape _ hb)]
      using congrArg (swappedTerm i j) same
  · intro term
    constructor
    · intro h
      obtain ⟨original, mem, rfl⟩ := List.mem_map.mp h
      exact closed original mem
    · intro mem
      exact List.mem_map.mpr ⟨swappedTerm i j term, closed term mem,
        swappedTerm_twice term i j (prepared.shape term mem)⟩

theorem verified_swap_preserves_value (modulus : Nat) (terms : List (Array Nat × Nat))
    (coefficients : Std.HashMap (List Nat) Nat) (point : Fin n → Nat) (i j : Fin n)
    (prepared : PreparedSupport n terms coefficients)
    (verified : verifySwap coefficients terms i.val j.val = true) :
    polynomialValue modulus terms (fun k => point (swapIndex i j k)) =
      polynomialValue modulus terms point := by
  rw [swapped_polynomial_value modulus terms point i j prepared.shape]
  unfold polynomialValue
  congr 1
  have swapped := (verified_swap_perm terms coefficients i j prepared verified).map
    (fun (powers, c) => c * termProduct point (fun i => powers[i.val]!))
  have sumInvariant {a b : List Nat} (perm : a.Perm b) : a.sum = b.sum := by
    induction perm with
    | nil => rfl
    | cons x p ih => simp [ih]
    | swap x y rest => simp [Nat.add_assoc, Nat.add_left_comm]
    | trans p q hp hq => exact hp.trans hq
  exact sumInvariant swapped

/-- A single adjacent transposition in a list of ranks. -/
inductive Adjacent {α : Type} : List α → List α → Prop
  | here : Adjacent (a :: b :: tail) (b :: a :: tail)
  | later : Adjacent a b → Adjacent (x :: a) (x :: b)

inductive SwapPath {α : Type} : List α → List α → Prop
  | refl : SwapPath a a
  | step : Adjacent a b → SwapPath b c → SwapPath a c

theorem SwapPath.trans {α : Type} {a b c : List α} (ab : SwapPath a b) (bc : SwapPath b c) :
    SwapPath a c := by
  induction ab with
  | refl => exact bc
  | step one _ ih => exact .step one (ih bc)

private theorem SwapPath.later {α : Type} {a b : List α} (move : SwapPath a b) (x : α) :
    SwapPath (x :: a) (x :: b) := by
  induction move with
  | refl => exact .refl
  | step first _ ih => exact .step (.later first) ih

theorem path_of_perm {α : Type} {a b : List α} (permutation : a.Perm b) : SwapPath a b := by
  induction permutation with
  | nil => exact .refl
  | cons x _ ih => exact ih.later x
  | swap => exact .step .here .refl
  | trans _ _ ab bc => exact ab.trans bc

theorem adjacent_length {α : Type} {a b : List α} (move : Adjacent a b) : a.length = b.length := by
  induction move with
  | here => rfl
  | later _ ih => simp [ih]

inductive Neighbors {α : Type} (i j : α) : List α → Prop
  | here : Neighbors i j (i :: j :: rest)
  | later : Neighbors i j rest → Neighbors i j (x :: rest)

theorem neighbors_mem {α : Type} {i j : α} {axes : List α} (adjacent : Neighbors i j axes) :
    i ∈ axes ∧ j ∈ axes := by
  induction adjacent with
  | here => simp
  | later _ ih => exact ⟨List.mem_cons_of_mem _ ih.1, List.mem_cons_of_mem _ ih.2⟩

theorem neighbors_in_zip {α : Type} {i j : α} {axes : List α} (adjacent : Neighbors i j axes) :
    (i,j) ∈ axes.zip axes.tail := by
  induction adjacent with
  | here => simp
  | @later rest x adjacent ih =>
    cases rest with
    | nil => cases adjacent
    | cons first remaining => exact List.mem_cons_of_mem _ ih

def writeCoord (point : Fin n → Nat) (axis : Fin n) (value : Nat) : Fin n → Nat :=
  fun k => if k = axis then value else point k

def placeRanks (residue : Nat → Nat) (point : Fin n → Nat) :
    List (Fin n) → List Nat → Fin n → Nat
  | axis :: axes, rank :: ranks => writeCoord (placeRanks residue point axes ranks) axis (residue rank)
  | _, _ => point

theorem place_adjacent {left right : List Nat} (move : Adjacent left right)
    (axes : List (Fin n)) (unique : axes.Nodup) (arity : axes.length = left.length)
    (residue : Nat → Nat) (point : Fin n → Nat) :
    ∃ i j, Neighbors i j axes ∧ placeRanks residue point axes right =
      fun k => placeRanks residue point axes left (swapIndex i j k) := by
  induction move generalizing axes with
  | @here a b tail =>
    cases axes with
    | nil => simp at arity
    | cons i rest =>
      cases rest with
      | nil => simp at arity
      | cons j axes =>
        have different : i ≠ j := fun eq => (List.nodup_cons.mp unique).1 (by simp [eq])
        refine ⟨i, j, .here, ?_⟩
        funext k
        by_cases ki : k = i
        · subst k; simp [placeRanks, writeCoord, swapIndex, Ne.symm different]
        · by_cases kj : k = j
          · subst k; simp [placeRanks, writeCoord, swapIndex, Ne.symm different]
          · simp [placeRanks, writeCoord, swapIndex, ki, kj]
  | @later a b x _ ih =>
    cases axes with
    | nil => simp at arity
    | cons k axes =>
      obtain ⟨fresh, tailUnique⟩ := List.nodup_cons.mp unique
      have lengths : axes.length = a.length := by simpa using arity
      obtain ⟨i, j, neighbors, eq⟩ := ih axes tailUnique lengths
      have left : k ≠ i := fun eq => fresh (eq ▸ (neighbors_mem neighbors).1)
      have right : k ≠ j := fun eq => fresh (eq ▸ (neighbors_mem neighbors).2)
      refine ⟨i, j, .later neighbors, ?_⟩
      funext u
      simp only [placeRanks, writeCoord, eq]
      by_cases same : u = k
      · subst u
        simp [swapIndex, left, right]
      · have notAxis : swapIndex i j u ≠ k := by
          intro h
          apply same
          have twice := congrArg (swapIndex i j) h
          have fixed : swapIndex i j k = k := by simp [swapIndex, left, right]
          rwa [swapIndex_involutive, fixed] at twice
        simp [same, notAxis]

theorem exchangeable_ranks_preserve_value (modulus : Nat) (terms : List (Array Nat × Nat))
    (coefficients : Std.HashMap (List Nat) Nat) (point : Fin n → Nat) (residue : Nat → Nat)
    (axes : List (Fin n)) (unique : axes.Nodup)
    (prepared : PreparedSupport n terms coefficients)
    (verified : ∀ (i j : Fin n), (i,j) ∈ axes.zip axes.tail →
      verifySwap coefficients terms i.val j.val = true)
    {left right : List Nat} (permutation : left.Perm right) (arity : axes.length = left.length) :
    polynomialValue modulus terms (placeRanks residue point axes right) =
      polynomialValue modulus terms (placeRanks residue point axes left) := by
  have path := path_of_perm permutation
  clear permutation
  induction path with
  | refl => rfl
  | @step a b c move rest ih =>
    have arityB := arity.trans (adjacent_length move)
    obtain ⟨i, j, neighbors, swap⟩ := place_adjacent move axes unique arity residue point
    rw [ih arityB, swap]
    exact verified_swap_preserves_value _ _ _ _ i j prepared (verified i j (neighbors_in_zip neighbors))

#print axioms verified_swap_preserves_value
#print axioms place_adjacent
#print axioms exchangeable_ranks_preserve_value


open DirectOrderReplay (Term indexTerms indexedTerms)

private theorem indexed_facts (modulus arity : Nat) (rows : List Term)
    (old out : Std.HashMap (List Nat) Nat) (accepted : indexTerms modulus arity old rows = .ok out) :
    (∀ term ∈ rows, term.powers.length = arity ∧ old[term.powers]? = none) ∧
    (rows.map Term.powers).Nodup ∧
    (∀ key value, out[key]? = some value →
      old[key]? = some value ∨ ∃ term ∈ rows, term.powers = key ∧
        (term.coefficient % Int.ofNat modulus).toNat = value) := by
  induction rows generalizing old with
  | nil =>
    simp [indexTerms] at accepted
    subst out
    exact ⟨by simp, by simp, fun _ _ found => Or.inl found⟩
  | cons term rest ih =>
    by_cases wrong : term.powers.length ≠ arity
    · simp [indexTerms, wrong] at accepted
    by_cases repeated : old.contains term.powers = true
    · simp [indexTerms, wrong, repeated] at accepted
    have missing : old[term.powers]? = none := by
      simp only [Std.HashMap.contains_eq_isSome_getElem?] at repeated
      cases known : old[term.powers]? <;> simp_all
    let value := (term.coefficient % Int.ofNat modulus).toNat
    let inserted := old.insert term.powers value
    have next : indexTerms modulus arity inserted rest = .ok out := by
      simpa [indexTerms, wrong, repeated, inserted, value] using accepted
    obtain ⟨wellFormed, unique, origins⟩ := ih inserted next
    have notRepeated (t : Term) (seen : t ∈ rest) : term.powers ≠ t.powers := by
      intro equal
      have absent := (wellFormed t seen).2
      simp [inserted, ← equal] at absent
    refine ⟨?_, ?_, ?_⟩
    · intro t mem
      rcases List.mem_cons.mp mem with rfl | tail
      · exact ⟨by simpa using wrong, missing⟩
      · have facts := wellFormed t tail
        exact ⟨facts.1, by simpa [inserted, Std.HashMap.getElem?_insert, notRepeated t tail] using facts.2⟩
    · apply List.nodup_cons.mpr
      refine ⟨?_, unique⟩
      intro mem
      obtain ⟨t, tail, eq⟩ := List.mem_map.mp mem
      exact notRepeated t tail eq.symm
    · intro key c found
      rcases origins key c found with oldOrNew | ⟨t, tail, eq, coefficient⟩
      · by_cases eq : term.powers = key
        · have coefficient : value = c := by simpa [inserted, eq] using oldOrNew
          exact Or.inr ⟨term, by simp, eq, coefficient⟩
        · exact Or.inl (by simpa [inserted, Std.HashMap.getElem?_insert, eq] using oldOrNew)
      · exact Or.inr ⟨t, List.mem_cons_of_mem _ tail, eq, coefficient⟩

private theorem indexedTerms_origin (index : Std.HashMap (List Nat) Nat) (rows : List Term)
    (powers : Array Nat) (coefficient : Nat) (mem : (powers, coefficient) ∈ indexedTerms index rows) :
    ∃ term ∈ rows, term.powers = powers.toList ∧ coefficient ≠ 0 := by
  obtain ⟨term, present, found⟩ := List.mem_filterMap.mp mem
  by_cases zero : index[term.powers]?.getD 0 = 0
  · simp [zero] at found
  · simp only [beq_iff_eq, if_neg zero, Option.some.injEq, Prod.mk.injEq] at found
    exact ⟨term, present, by simpa using congrArg Array.toList found.1, found.2 ▸ zero⟩

private theorem indexedTerms_unique (index : Std.HashMap (List Nat) Nat) (rows : List Term)
    (distinctKeys : (rows.map Term.powers).Nodup) : (indexedTerms index rows).Nodup := by
  induction rows with
  | nil => simp [indexedTerms]
  | cons term rest ih =>
    obtain ⟨absent, unique⟩ := List.nodup_cons.mp distinctKeys
    by_cases zero : index[term.powers]?.getD 0 = 0
    · simpa [indexedTerms, zero] using ih unique
    · have form : indexedTerms index (term :: rest) =
          (term.powers.toArray, index[term.powers]?.getD 0) :: indexedTerms index rest := by
        simp [indexedTerms, zero]
      rw [form, List.nodup_cons]
      refine ⟨?_, ih unique⟩
      intro dup
      obtain ⟨t, mem, same, _⟩ := indexedTerms_origin index rest _ _ dup
      exact absent (List.mem_map.mpr ⟨t, mem, by simpa using same⟩)

theorem indexed_support_verified (modulus arity : Nat) (rows : List Term)
    (out : Std.HashMap (List Nat) Nat) (accepted : indexTerms modulus arity {} rows = .ok out) :
    PreparedSupport arity (indexedTerms out rows) out := by
  obtain ⟨wellFormed, unique, origin⟩ := indexed_facts modulus arity rows ∅ out accepted
  refine ⟨?_, indexedTerms_unique out rows unique, ?_, ?_⟩
  · rintro ⟨powers, coefficient⟩ mem
    obtain ⟨term, present, same, _⟩ := indexedTerms_origin out rows powers coefficient mem
    simpa [same] using (wellFormed term present).1
  · rintro ⟨powers, coefficient⟩ mem
    exact (indexedTerms_origin out rows powers coefficient mem).choose_spec.2.2
  · intro powers coefficient nonzero value
    have indexed : out[powers.toList]? = some coefficient := by
      cases selected : out[powers.toList]? with
      | none => simp [selected] at value; exact (nonzero value.symm).elim
      | some _ => simpa [selected] using value
    rcases origin powers.toList coefficient indexed with impossible | ⟨term, present, same, _⟩
    · simp at impossible
    · apply List.mem_filterMap.mpr
      exact ⟨term, present, by simp [same, indexed, nonzero]⟩

theorem checked_input_orbit_value (modulus : Nat) (rows : List Term)
    (out : Std.HashMap (List Nat) Nat) (accepted : indexTerms modulus n {} rows = .ok out)
    (point : Fin n → Nat) (residue : Nat → Nat) (axes : List (Fin n)) (unique : axes.Nodup)
    (verified : ∀ (i j : Fin n), (i,j) ∈ axes.zip axes.tail →
      verifySwap out (indexedTerms out rows) i.val j.val = true)
    (raw : List Nat) (arity : axes.length = raw.length) :
    polynomialValue modulus (indexedTerms out rows) (placeRanks residue point axes (representative raw)) =
      polynomialValue modulus (indexedTerms out rows) (placeRanks residue point axes raw) :=
  exchangeable_ranks_preserve_value modulus _ out point residue axes unique
    (indexed_support_verified modulus n rows out accepted) verified (representative_perm raw).symm arity

theorem replay_choice_ranks (domain : Array Nat) (assigned : Nat) :
    (DirectOrderReplay.chainChoices domain assigned).map DirectOrderReplay.ParentChoice.ranks =
      canonicalParents domain.size assigned := by
  simp only [DirectOrderReplay.chainChoices, canonicalParents, List.map_map, Function.comp_def,
    DirectOrderReplay.choiceFromRanks]

theorem checked_replay_representative (modulus : Nat) (rows : List Term)
    (out : Std.HashMap (List Nat) Nat) (accepted : indexTerms modulus n {} rows = .ok out)
    (point : Fin n → Nat) (domain : Array Nat) (axes : List (Fin n)) (unique : axes.Nodup)
    (verified : ∀ (i j : Fin n), (i,j) ∈ axes.zip axes.tail →
      verifySwap out (indexedTerms out rows) i.val j.val = true)
    (raw : List Nat) (arity : axes.length = raw.length) (valid : ∀ r ∈ raw, r < domain.size) :
    let normal := representative raw
    let residue := fun r => domain[r]!
    normal ∈ (DirectOrderReplay.chainChoices domain raw.length).map DirectOrderReplay.ParentChoice.ranks ∧
      polynomialValue modulus (indexedTerms out rows) (placeRanks residue point axes normal) =
        polynomialValue modulus (indexedTerms out rows) (placeRanks residue point axes raw) := by
  refine ⟨?_, checked_input_orbit_value modulus rows out accepted point _ axes unique verified raw arity⟩
  rw [replay_choice_ranks]
  exact representative_is_replay_parent raw domain.size valid

#print axioms indexed_support_verified
#print axioms checked_input_orbit_value
#print axioms checked_replay_representative

-- Raw ranks zero and two remain distinct, even though the domain maps both to zero.
#guard representative [2, 0, 1] == [0, 1, 2]
#guard (representative [2, 0, 1]).map (fun r => (#[0, 1, 0] : Array Nat)[r]!) == [0, 1, 0]
#guard DirectOrderReplay.rankChildren 3 (representative [2, 0]).reverse == [2]

private def sampleOrbit (modulus : Nat) (domain : Array Nat) : Bool :=
  let rows : List Term := [⟨[2, 0, 0], 7⟩, ⟨[0, 0, 2], 7⟩, ⟨[0, 3, 0], -2⟩]
  match indexTerms modulus 3 {} rows with
  | .error _ => false
  | .ok index =>
    let terms := indexedTerms index rows
    let axes : List (Fin 3) := [0, 2]
    let raw := [2, 1]
    let residue := fun r => domain[r]!
    let base : Fin 3 → Nat := fun _ => 3
    verifySwap index terms 0 2 &&
      polynomialValue modulus terms (placeRanks residue base axes raw) ==
        polynomialValue modulus terms (placeRanks residue base axes (representative raw))

#guard sampleOrbit 5 #[0, 1, 0]
#guard sampleOrbit ProjectiveBatch.WideFixture.prime #[0, 1, ProjectiveBatch.WideFixture.prime - 6]

end CanonicalSymmetry
