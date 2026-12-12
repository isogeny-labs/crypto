import CanonicalHistogram
import ProjectiveBatch

namespace ProjectiveCancellation

open CanonicalHistogram (Bins expand massAt)

variable {S : Type}

def total : Bins S → Nat
  | [] => 0
  | (_, n) :: rest => n + total rest

def hits (test : S → Bool) : Bins S → Nat
  | [] => 0
  | (key, n) :: rest => (if test key then n else 0) + hits test rest

def scan (cancel : S → S → Bool) : Bins S → Bins S → Nat
  | [], _ => 0
  | (x, n) :: left, right => n * hits (cancel x) right + scan cancel left right

def pairs (left right : List S) : List (S × S) :=
  left.flatMap fun x => right.map fun y => (x, y)

def offZero [DecidableEq S] (zero : S) : Bins S → Bins S
  | [] => []
  | bin :: rest => if bin.1 = zero then offZero zero rest else bin :: offZero zero rest

/-- Charge all pairs with a left zero, then those with only a right zero, then scan the rest. -/
def sparseScan [DecidableEq S] (zero : S) (cancel : S → S → Bool) (left right : Bins S) : Nat :=
  massAt zero left * total right + massAt zero right * total (offZero zero left) +
    scan cancel (offZero zero left) (offZero zero right)

private theorem hits_all (test : S → Bool) (all : ∀ x, test x = true) (bins : Bins S) :
    hits test bins = total bins := by
  induction bins with
  | nil => rfl
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    simp [hits, total, all, ih]

private theorem hits_split [DecidableEq S] (zero : S) (test : S → Bool) (h : test zero = true)
    (bins : Bins S) : hits test bins = massAt zero bins + hits test (offZero zero bins) := by
  induction bins with
  | nil => rfl
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    by_cases xz : x = zero
    · subst x
      simp [hits, massAt, offZero, h, ih, Nat.add_assoc]
    · simp [hits, massAt, offZero, xz, ih]
      omega

private theorem split_left [DecidableEq S] (zero : S) (cancel : S → S → Bool)
    (all : ∀ y, cancel zero y = true) (left right : Bins S) :
    scan cancel left right =
      massAt zero left * total right + scan cancel (offZero zero left) right := by
  induction left with
  | nil => simp [scan, massAt, offZero]
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    by_cases xz : x = zero
    · subst x
      simp [scan, massAt, offZero, hits_all (cancel zero) all right, ih,
        Nat.add_mul, Nat.add_assoc]
    · simp [scan, massAt, offZero, xz, ih]
      omega

private theorem split_right [DecidableEq S] (zero : S) (cancel : S → S → Bool)
    (all : ∀ x, cancel x zero = true) (left right : Bins S) :
    scan cancel left right =
      massAt zero right * total left + scan cancel left (offZero zero right) := by
  induction left with
  | nil => simp [scan, total]
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    change n * hits (cancel x) right + scan cancel rest right =
      massAt zero right * (n + total rest) +
        (n * hits (cancel x) (offZero zero right) + scan cancel rest (offZero zero right))
    rw [hits_split zero (cancel x) (all x), ih, Nat.mul_add, Nat.mul_add,
      Nat.mul_comm n (massAt zero right)]
    omega

theorem sparse_eq_scan [DecidableEq S] (zero : S) (cancel : S → S → Bool)
    (leftZero : ∀ y, cancel zero y = true) (rightZero : ∀ x, cancel x zero = true)
    (left right : Bins S) : sparseScan zero cancel left right = scan cancel left right := by
  rw [split_left zero cancel leftZero left right, split_right zero cancel rightZero (offZero zero left)]
  exact Nat.add_assoc _ _ _

private theorem hits_expanded (test : S → Bool) (bins : Bins S) :
    hits test bins = ((expand bins).filter test).length := by
  induction bins with
  | nil => rfl
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    change (if test x then n else 0) + hits test rest =
      ((List.replicate n x ++ expand rest).filter test).length
    simp [List.filter_append, List.filter_replicate, ih]
    split <;> simp_all

private theorem filtered_repeat (x : S) (n : Nat) (right : List S) (test : S × S → Bool) :
    ((pairs (List.replicate n x) right).filter test).length =
      n * ((right.map (fun y => (x, y))).filter test).length := by
  induction n with
  | zero => simp [pairs]
  | succ n ih =>
    simp only [List.replicate_succ, pairs, List.flatMap_cons, List.filter_append, List.length_append] at *
    rw [ih, Nat.succ_mul, Nat.add_comm]

theorem scan_counts (cancel : S → S → Bool) (left right : Bins S) :
    scan cancel left right =
      ((pairs (expand left) (expand right)).filter (fun p => cancel p.1 p.2)).length := by
  induction left with
  | nil => rfl
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    change n * hits (cancel x) right + scan cancel rest right =
      ((pairs (List.replicate n x ++ expand rest) (expand right)).filter
        (fun p => cancel p.1 p.2)).length
    have append : pairs (List.replicate n x ++ expand rest) (expand right) =
        pairs (List.replicate n x) (expand right) ++ pairs (expand rest) (expand right) :=
      List.flatMap_append
    rw [append, List.filter_append, List.length_append, filtered_repeat, ← ih, hits_expanded]
    simp [List.filter_map, Function.comp_def]

theorem pairs_length (left right : List S) : (pairs left right).length = left.length * right.length := by
  induction left with
  | nil => simp [pairs]
  | cons x left ih =>
    simp only [pairs, List.flatMap_cons, List.length_append, List.length_map, List.length_cons] at *
    rw [ih, Nat.succ_mul, Nat.add_comm]

theorem surviving_size {α : Type} (cancels : α → Bool) (visits : List α) :
    visits.length - (visits.filter cancels).length = (visits.filter (fun x => !cancels x)).length := by
  induction visits with
  | nil => rfl
  | cons visit rest ih =>
    cases h : cancels visit <;> simp [List.filter_cons, h] at *
    · have bound := List.length_filter_le cancels rest
      omega
    · omega

private theorem pairs_perm {l l' r r' : List S} (hl : l.Perm l') (hr : r.Perm r') :
    (pairs l r).Perm (pairs l' r') := by
  unfold pairs
  refine (hl.flatMap_right _).trans ?_
  clear hl
  induction l' with
  | nil => exact .nil
  | cons x left ih => exact (hr.map (x, ·)).append ih

theorem sparse_counts [DecidableEq S] (zero : S) (cancel : S → S → Bool)
    (leftZero : ∀ y, cancel zero y = true) (rightZero : ∀ x, cancel x zero = true)
    (left right : Bins S) {l r : List S} (hl : (expand left).Perm l) (hr : (expand right).Perm r) :
    sparseScan zero cancel left right = ((pairs l r).filter (fun p => cancel p.1 p.2)).length := by
  rw [sparse_eq_scan zero cancel leftZero rightZero, scan_counts]
  exact ((pairs_perm hl hr).filter _).length_eq

theorem merged_choices [DecidableEq S] {left merged : Bins S}
    (same : ∀ key, massAt key merged = massAt key left) : (expand merged).Perm (expand left) := by
  exact List.perm_iff_count.mpr (fun key => by simpa only [← CanonicalHistogram.massAt_expand] using same key)

theorem total_expand (bins : Bins S) : total bins = (expand bins).length := by
  induction bins with
  | nil => rfl
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    change n + total rest = (List.replicate n x ++ expand rest).length
    simp [ih]

theorem edge_support [DecidableEq S] (zero : S) (cancel : S → S → Bool)
    (leftZero : ∀ y, cancel zero y = true) (rightZero : ∀ x, cancel x zero = true)
    (left right : Bins S) {l r : List S} (hl : (expand left).Perm l) (hr : (expand right).Perm r)
    (childCount : Nat) (guard : childCount = total left * total right) :
    childCount - sparseScan zero cancel left right =
      ((pairs l r).filter (fun p => !cancel p.1 p.2)).length := by
  rw [guard, total_expand left, total_expand right, hl.length_eq, hr.length_eq, ← pairs_length,
    sparse_counts zero cancel leftZero rightZero left right hl hr, surviving_size]


theorem total_split [DecidableEq S] (zero : S) (bins : Bins S) :
    total bins = massAt zero bins + total (offZero zero bins) := by
  induction bins with
  | nil => rfl
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    by_cases xz : x = zero <;>
      simp [total, massAt, offZero, xz, ih] <;> omega

theorem offZero_total [DecidableEq S] (zero : S) (bins : Bins S) :
    total (offZero zero bins) = total bins - massAt zero bins := by
  have split := total_split zero bins
  omega

theorem sparse_all_zero_left [DecidableEq S] (zero : S) (cancel : S → S → Bool)
    (left right : Bins S) (h : offZero zero left = []) :
    sparseScan zero cancel left right = total left * total right := by
  have t : total left = massAt zero left := by simpa [h, total] using total_split zero left
  simp [sparseScan, h, total, t, scan]

theorem sparse_all_zero_right [DecidableEq S] (zero : S) (cancel : S → S → Bool)
    (left right : Bins S) (h : offZero zero right = []) :
    sparseScan zero cancel left right = total left * total right := by
  have t : total right = massAt zero right := by simpa [h, total] using total_split zero right
  have scanEmpty : ∀ bins : Bins S, scan cancel bins [] = 0 := by
    intro bins
    induction bins with
    | nil => rfl
    | cons bin rest ih => cases bin; simp [scan, hits, ih]
  rw [sparseScan, h, scanEmpty, t, total_split zero left, Nat.add_mul,
    Nat.mul_comm (total (offZero zero left))]
  simp

private theorem scan_cons_right (cancel : S → S → Bool) (left right : Bins S) (y : S) (n : Nat) :
    scan cancel left ((y, n) :: right) =
      n * hits (fun x => cancel x y) left + scan cancel left right := by
  induction left with
  | nil => simp [scan, hits]
  | cons bin rest ih =>
    obtain ⟨x, k⟩ := bin
    simp only [scan, hits, ih, Nat.mul_add]
    by_cases h : cancel x y = true <;> simp [h, Nat.mul_comm k n] <;> omega

theorem scan_swap (cancel : S → S → Bool) (symmetric : ∀ x y, cancel x y = cancel y x)
    (left right : Bins S) : scan cancel left right = scan cancel right left := by
  induction left with
  | nil =>
    induction right with
    | nil => rfl
    | cons bin rest ih => cases bin; simp [scan, hits, ← ih]
  | cons bin rest ih =>
    obtain ⟨x, n⟩ := bin
    rw [scan_cons_right, scan, ih]
    have same : cancel x = fun y => cancel y x := funext (symmetric x)
    rw [same]

theorem sparse_swap [DecidableEq S] (zero : S) (cancel : S → S → Bool)
    (leftZero : ∀ y, cancel zero y = true) (rightZero : ∀ x, cancel x zero = true)
    (symmetric : ∀ x y, cancel x y = cancel y x) (left right : Bins S) :
    sparseScan zero cancel left right = sparseScan zero cancel right left := by
  simp only [sparse_eq_scan zero cancel leftZero rightZero]
  exact scan_swap cancel symmetric left right

open ProjectiveBatch (Arithmetic Operations Row scale scalar product)

variable {F : Type}

/-- Additive laws used for dot products in addition to projective multiplication. -/
structure DotArithmetic (F : Type) extends Arithmetic F where
  add : F → F → F
  zero_add : ∀ x, add zero x = x
  mul_add : ∀ s x y, mul s (add x y) = add (mul s x) (mul s y)

instance : Coe (DotArithmetic F) (Arithmetic F) := ⟨DotArithmetic.toArithmetic⟩
instance : Coe (DotArithmetic F) (Operations F) := ⟨fun A => A.toArithmetic.toOperations⟩

def dotWith (A : Operations F) (add : F → F → F) : Row F → Row F → Row F → F
  | s :: ss, x :: xs, y :: ys => add (A.mul (A.mul s x) y) (dotWith A add ss xs ys)
  | _, _, _ => A.zero

abbrev dot (A : DotArithmetic F) := dotWith A.toArithmetic.toOperations A.add

def cancels [DecidableEq F] (A : DotArithmetic F) (scales x y : Row F) : Bool :=
  decide (dot A scales x y = A.zero)

theorem dot_comm (A : DotArithmetic F) (scales left right : Row F) :
    dot A scales left right = dot A scales right left := by
  induction scales generalizing left right with
  | nil => rfl
  | cons s ss ih =>
    cases left <;> cases right <;> simp [dot, dotWith, ih, A.mul_assoc]
    rename_i x xs y ys
    rw [A.mul_comm x y]

theorem dot_left_zero (A : DotArithmetic F) (scales right : Row F) (width : Nat) :
    dot A scales (List.replicate width A.zero) right = A.zero := by
  induction width generalizing scales right with
  | zero => cases scales <;> rfl
  | succ n ih =>
    cases scales <;> cases right <;>
      simp [List.replicate_succ, dot, dotWith, A.toArithmetic.mul_zero, A.zero_mul, A.zero_add, ih]

theorem dot_scale (A : DotArithmetic F) (scales left right : Row F) (s : F) :
    dot A scales (scale A s left) right = A.mul s (dot A scales left right) := by
  letI : Std.Associative A.mul := ⟨A.mul_assoc⟩
  letI : Std.Commutative A.mul := ⟨A.mul_comm⟩
  induction scales generalizing left right with
  | nil => simp [dot, dotWith, A.toArithmetic.mul_zero]
  | cons a scales ih =>
    cases left <;> cases right <;> simp [dot, dotWith, scale, A.toArithmetic.mul_zero]
    rename_i x xs y ys
    change A.add (A.mul (A.mul a (A.mul s x)) y) (dot A scales (scale A s xs) ys) =
      A.mul s (A.add (A.mul (A.mul a x) y) (dot A scales xs ys))
    rw [ih, A.mul_add]
    congr 1
    ac_rfl

theorem cancels_scale [DecidableEq F] (A : DotArithmetic F) (scales left right : Row F)
    (s : F) (hs : s ≠ A.zero) : cancels A scales (scale A s left) right = cancels A scales left right := by
  unfold cancels
  rw [dot_scale]
  by_cases h : dot A scales left right = A.zero
  · simp [h, A.toArithmetic.mul_zero]
  · simp [h, A.toArithmetic.mul_ne_zero hs h]

private theorem scalar_representative [DecidableEq F] (A : Arithmetic F) (row : Row F) :
    ∃ s, s ≠ A.zero ∧ scalar A row = scale A s row := by
  by_cases h : ProjectiveBatch.pivot A.toOperations row = A.zero
  · have unit : A.mul A.one = id := funext A.one_mul
    exact ⟨A.one, A.one_ne_zero, by simp [scalar, scale, h, unit]⟩
  · refine ⟨A.inv (ProjectiveBatch.pivot A.toOperations row), ?_, by simp [scalar, h]⟩
    intro bad
    have hi := A.mul_inv _ h
    rw [bad, A.mul_zero] at hi
    exact A.one_ne_zero hi.symm

theorem cancels_normalized [DecidableEq F] (A : DotArithmetic F) (scales left right : Row F) :
    cancels A scales (scalar A left) (scalar A right) = cancels A scales left right := by
  obtain ⟨s, hs, hl⟩ := scalar_representative A.toArithmetic left
  obtain ⟨t, ht, hr⟩ := scalar_representative A.toArithmetic right
  have swap (l r : Row F) : cancels A scales l r = cancels A scales r l := by
    simp only [cancels, dot_comm A scales l r]
  rw [hl, hr, cancels_scale A scales left _ s hs, swap left _, cancels_scale A scales right left t ht,
    swap right left]


def keyProduct [DecidableEq F] (A : Operations F) (x y : Row F) : Row F :=
  scalar A (product A x y)

theorem keyProduct_normalized [DecidableEq F] (A : Arithmetic F) (x y : Row F) :
    keyProduct A (scalar A x) (scalar A y) = scalar A (product A x y) := by
  obtain ⟨s, hs, hx⟩ := scalar_representative A x
  obtain ⟨t, ht, hy⟩ := scalar_representative A y
  unfold keyProduct
  rw [hx, hy, ProjectiveBatch.normalized_product_scale A s t hs ht]

theorem convolution_choices [DecidableEq S] (mul : S → S → S) (left right : Bins S)
    {l r : List S} (hl : (expand left).Perm l) (hr : (expand right).Perm r) :
    (expand (CanonicalHistogram.convolve mul left right)).Perm (CanonicalHistogram.independent mul l r) := by
  refine List.Perm.trans ?_ (CanonicalHistogram.independent_perm mul hl hr)
  apply List.perm_iff_count.mpr
  intro target
  rw [← CanonicalHistogram.massAt_expand, CanonicalHistogram.convolution_counts]

theorem key_value [DecidableEq F] (A : Arithmetic F) (one : Row F) (state : Nat → Row F)
    (ranks : List Nat) :
    CanonicalHistogram.value (scalar A one) (keyProduct A) (fun r => scalar A (state r)) ranks =
      scalar A (CanonicalHistogram.value one (product A) state ranks) := by
  induction ranks with
  | nil => rfl
  | cons rank rest ih =>
    simp only [CanonicalHistogram.value, ih, keyProduct_normalized]

private theorem pairs_map (f : S → S) (l r : List S) :
    pairs (l.map f) (r.map f) = (pairs l r).map (fun p => (f p.1, f p.2)) := by
  simp [pairs, List.flatMap_map, List.map_flatMap, List.map_map, Function.comp_def]

/-- Connect merged, normalized bins to raw canonical visits and direct dot products. -/
theorem canonical_edge_support [DecidableEq F] (A : DotArithmetic F) (scales one : Row F)
    (state : Nat → Row F) (k n width : Nat) (left right : Bins (Row F))
    (rawLeft : List (Row F)) (bound : Nat) (positive : 0 < bound)
    (select : List (Row F) → Bool)
    (leftKeys : (expand left).Perm (ProjectiveBatch.normalizeBounded A bound positive select rawLeft))
    (rightKeys : (expand right).Perm (expand (CanonicalHistogram.weighted
      (scalar A one) (keyProduct A) (fun r => scalar A (state r)) k n)))
    (childCount : Nat) (guard : childCount = total left * total right) :
    childCount - sparseScan (List.replicate width A.zero) (cancels A scales) left right =
      ((pairs rawLeft ((CanonicalHistogram.visits k n).map
        (fun v => CanonicalHistogram.value one (product A) state v.2))).filter
          (fun p => !cancels A scales p.1 p.2)).length := by
  let zero := List.replicate width A.zero
  let rawRight := (CanonicalHistogram.visits k n).map
    (fun v => CanonicalHistogram.value one (product A) state v.2)
  have zl (y : Row F) : cancels A scales zero y = true := by simp [cancels, zero, dot_left_zero]
  have zr (x : Row F) : cancels A scales x zero = true := by
    rw [cancels, dot_comm A scales x zero, dot_left_zero]
    simp
  rw [ProjectiveBatch.bounded_eq_scalar A.toArithmetic] at leftKeys
  have hr : (expand right).Perm (rawRight.map (scalar A)) := by
    simpa [CanonicalHistogram.expand_weighted, key_value A.toArithmetic, rawRight,
      List.map_map, Function.comp_def] using rightKeys
  change childCount - sparseScan zero (cancels A scales) left right = _
  rw [edge_support zero (cancels A scales) zl zr left right leftKeys hr childCount guard,
    pairs_map, List.filter_map, List.length_map]
  simp [rawRight, Function.comp_def, cancels_normalized]


namespace WideFixture

open ProjectiveBatch.WideFixture (prime wide)

private def zero : Row Nat := [0, 0, 0, 0, 0]
private def one : Row Nat := [1, 1, 1, 1, 1]

private def l₁ : List (Row Nat) :=
  [[2, 0, 2, 0, 0], [4, 0, 4, 0, 0], [0, 5, 0, 5, 0], [0, 0, 7, 0, 0], zero]
private def l₂ : List (Row Nat) := [[3, 3, 3, 3, 3], [0, 2, 2, 0, 2]]
private def children : List (Row Nat) :=
  [[1, prime - 1, 0, 1, 0], [0, 1, 0, prime - 1, 0], [0, 0, 0, 0, 11], zero]

private def key (rows : List (Row Nat)) (i : Nat) : Row Nat := scalar wide (rows[i]?.getD zero)
private def layer (rows : List (Row Nat)) : Bins (Row Nat) :=
  CanonicalHistogram.layers one (keyProduct wide) (key rows) rows.length 1

private def left : Bins (Row Nat) :=
  [([1, 0, 1, 0, 0], 2), ([0, 1, 0, 1, 0], 1), ([0, 0, 1, 0, 0], 4),
    ([0, 1, 0, 0, 0], 1), (zero, 2)]
private def expandedLeft : Bins (Row Nat) :=
  CanonicalHistogram.convolve (keyProduct wide) (layer l₁) (layer l₂)
private def right : Bins (Row Nat) :=
  CanonicalHistogram.weighted one (keyProduct wide) (key children) 1 children.length

private def cancel (x y : Row Nat) : Bool :=
  dotWith wide (fun a b => (a + b) % prime) [1, 1, 0, 1, 0] x y == 0

private def rawPairs : List (Row Nat × Row Nat) :=
  pairs (CanonicalHistogram.independent (product wide) l₁ l₂)
    ((CanonicalHistogram.visits 1 children.length).map
      (fun v => CanonicalHistogram.value one (product wide) (fun i => children[i]?.getD zero) v.2))

#guard (left ++ expandedLeft).all fun bin => massAt bin.1 left == massAt bin.1 expandedLeft
#guard total left * total right == 100
#guard massAt zero left * total right == 20
#guard massAt zero right * total (offZero zero left) == 8
#guard sparseScan zero cancel left right == 85
#guard sparseScan zero cancel expandedLeft right == 85
#guard sparseScan zero cancel right left == 85
#guard sparseScan zero cancel [(zero, 10)] right == 100
#guard sparseScan zero cancel left [(zero, 10)] == 100
#guard (rawPairs.filter (fun p => cancel p.1 p.2)).length == 85
#guard (rawPairs.filter (fun p => !cancel p.1 p.2)).length == 15

end WideFixture

#print axioms sparse_eq_scan
#print axioms sparse_all_zero_left
#print axioms sparse_all_zero_right
#print axioms sparse_counts
#print axioms sparse_swap
#print axioms edge_support
#print axioms cancels_normalized
#print axioms convolution_choices
#print axioms canonical_edge_support

end ProjectiveCancellation
