import Std

namespace ProjectiveBatch

structure Operations (F : Type) where
  zero : F
  one : F
  mul : F → F → F
  inv : F → F

/-- The multiplicative laws needed from the field. The inverse law applies away from zero. -/
structure Arithmetic (F : Type) extends Operations F where
  one_ne_zero : one ≠ zero
  one_mul : ∀ a, mul one a = a
  zero_mul : ∀ a, mul zero a = zero
  mul_comm : ∀ a b, mul a b = mul b a
  mul_assoc : ∀ a b c, mul (mul a b) c = mul a (mul b c)
  mul_inv : ∀ a, a ≠ zero → mul a (inv a) = one

variable {F : Type}

instance : Coe (Arithmetic F) (Operations F) := ⟨Arithmetic.toOperations⟩

namespace Arithmetic

variable (A : Arithmetic F)

theorem mul_one (x : F) : A.mul x A.one = x := by rw [A.mul_comm, A.one_mul]
theorem mul_zero (x : F) : A.mul x A.zero = A.zero := by rw [A.mul_comm, A.zero_mul]

theorem mul_ne_zero {x y : F} (hx : x ≠ A.zero) (hy : y ≠ A.zero) :
    A.mul x y ≠ A.zero := by
  intro h
  apply hx
  calc
    x = A.mul x A.one := (A.mul_one _).symm
    _ = A.mul x (A.mul y (A.inv y)) := by rw [A.mul_inv _ hy]
    _ = A.zero := by rw [← A.mul_assoc, h, A.zero_mul]

theorem eq_inv {x y : F} (hx : x ≠ A.zero) (h : A.mul x y = A.one) :
    y = A.inv x := by
  calc
    y = A.mul y A.one := (A.mul_one _).symm
    _ = A.mul y (A.mul x (A.inv x)) := by rw [A.mul_inv _ hx]
    _ = A.inv x := by rw [← A.mul_assoc, A.mul_comm y x, h, A.one_mul]

/-- If the prefix grew by a factor, multiplying its inverse by that factor undoes the step. -/
theorem unwind {x y : F} (hx : x ≠ A.zero) (hy : y ≠ A.zero) :
    A.mul (A.inv (A.mul x y)) y = A.inv x := by
  apply A.eq_inv hx
  rw [A.mul_comm (A.inv (A.mul x y)) y, ← A.mul_assoc, A.mul_inv _ (A.mul_ne_zero hx hy)]

end Arithmetic

abbrev Row (F : Type) := List F

/-- A pivot is the first nonzero coordinate, or zero when there is no such coordinate. -/
def pivot [DecidableEq F] (A : Operations F) : Row F → F
  | [] => A.zero
  | x :: row => if x = A.zero then pivot A row else x

def scale (A : Operations F) (a : F) (row : Row F) : Row F :=
  row.map (A.mul a)

def scalar [DecidableEq F] (A : Operations F) (row : Row F) : Row F :=
  let a := pivot A row
  if a = A.zero then row else scale A (A.inv a) row

/-- A zero pivot has a frame for position only, with no saved prefix. -/
structure Frame (F : Type) where
  row : Row F
  saved : Option (F × F)

def forward [DecidableEq F] (A : Operations F) (prior : F) :
    List (Row F) → F × Bool × List (Frame F)
  | [] => (prior, false, [])
  | row :: rest =>
    let a := pivot A row
    if a = A.zero then
      let (total, hasPivot, frames) := forward A prior rest
      (total, hasPivot, ⟨row, none⟩ :: frames)
    else
      let (total, _, frames) := forward A (A.mul prior a) rest
      (total, true, ⟨row, some (prior, a)⟩ :: frames)

/-- Recursing on the tail implements the right-to-left sweep while producing rows in order. -/
def backward (A : Operations F) (inverse : F) :
    List (Frame F) → F × List (Row F)
  | [] => (inverse, [])
  | frame :: rest =>
    let (i, rows) := backward A inverse rest
    match frame.saved with
    | none => (i, frame.row :: rows)
    | some (prior, a) => (A.mul i a, scale A (A.mul i prior) frame.row :: rows)

def batch [DecidableEq F] (A : Operations F) (rows : List (Row F)) : List (Row F) :=
  let (total, hasPivot, frames) := forward A A.one rows
  if hasPivot then (backward A (A.inv total) frames).2 else rows

theorem forward_has_pivot [DecidableEq F] (A : Operations F) (prior : F)
    (rows : List (Row F)) :
    (forward A prior rows).2.1 = rows.any (fun row => decide (pivot A row ≠ A.zero)) := by
  induction rows generalizing prior with
  | nil => rfl
  | cons row rest ih =>
    by_cases h : pivot A row = A.zero
    · simpa [forward, h] using ih prior
    · simp [forward, h]

/-- Exactly the nonzero pivots are multiplied into the total and saved for the sweep. -/
theorem forward_saved_pivots [DecidableEq F] (A : Operations F) (prior : F)
    (rows : List (Row F)) :
    ((forward A prior rows).2.2.filterMap (fun frame => frame.saved.map Prod.snd)) =
      (rows.map (pivot A)).filter (fun a => decide (a ≠ A.zero)) := by
  induction rows generalizing prior with
  | nil => rfl
  | cons row rest ih =>
    by_cases h : pivot A row = A.zero
    · simpa [forward, h] using ih prior
    · simp [forward, h, ih]

theorem backward_forward [DecidableEq F] (A : Arithmetic F) (prior : F)
    (hp : prior ≠ A.zero) (rows : List (Row F)) :
    let f := forward A prior rows
    backward A (A.inv f.1) f.2.2 = (A.inv prior, rows.map (scalar A)) := by
  induction rows generalizing prior with
  | nil => rfl
  | cons row rest ih =>
    by_cases ha : pivot A row = A.zero
    · simp [forward, backward, scalar, ha, ih prior hp]
    · have h := ih (A.mul prior (pivot A row)) (A.mul_ne_zero hp ha)
      have inversePivot : A.mul (A.inv (A.mul prior (pivot A row))) prior = A.inv (pivot A row) := by
        rw [A.mul_comm prior (pivot A row), A.unwind ha hp]
      simp [forward, backward, scalar, ha, h, A.unwind hp ha, inversePivot]

theorem all_zero_scalar [DecidableEq F] (A : Operations F) (rows : List (Row F))
    (zero : rows.any (fun row => decide (pivot A row ≠ A.zero)) = false) :
    rows.map (scalar A) = rows := by
  induction rows with
  | nil => rfl
  | cons row rest ih =>
    by_cases h : pivot A row = A.zero
    · have restZero : rest.any (fun x => decide (pivot A x ≠ A.zero)) = false := by
        simpa [h] using zero
      simp [scalar, h, ih restZero]
    · simp [h] at zero

theorem batch_eq_scalar [DecidableEq F] (A : Arithmetic F) (rows : List (Row F)) :
    batch A rows = rows.map (scalar A) := by
  unfold batch
  by_cases h : (forward A A.one rows).2.1 = true
  · simpa [h] using congrArg Prod.snd (backward_forward A A.one A.one_ne_zero rows)
  · have z : (forward A A.one rows).2.1 = false := Bool.eq_false_iff.mpr h
    rw [forward_has_pivot] at z
    simp [h, all_zero_scalar A rows z]

theorem forward_total [DecidableEq F] (A : Operations F) (prior : F)
    (rows : List (Row F)) :
    (forward A prior rows).1 =
      ((rows.map (pivot A)).filter (fun a => decide (a ≠ A.zero))).foldl A.mul prior := by
  induction rows generalizing prior with
  | nil => rfl
  | cons row rest ih =>
    by_cases h : pivot A row = A.zero <;> simp [forward, h, ih]

theorem batch_all_zero [DecidableEq F] (A : Operations F) (rows : List (Row F))
    (zero : rows.any (fun row => decide (pivot A row ≠ A.zero)) = false) : batch A rows = rows := by
  have flag := (forward_has_pivot A A.one rows).trans zero
  simp [batch, flag]

def normalizeBlock [DecidableEq F] (A : Operations F) (useBatch : Bool) (rows : List (Row F)) :
    List (Row F) :=
  if useBatch then batch A rows else rows.map (scalar A)

/-- Partition the input into successive blocks using a positive bound. -/
def normalizeBounded [DecidableEq F] (A : Operations F) (bound : Nat) (positive : 0 < bound)
    (select : List (Row F) → Bool) (rows : List (Row F)) : List (Row F) :=
  if _ : rows = [] then []
  else
    let block := rows.take bound
    normalizeBlock A (select block) block ++ normalizeBounded A bound positive select (rows.drop bound)
termination_by rows.length
decreasing_by
  rw [List.length_drop]
  have nonzero : 0 < rows.length := List.length_pos_iff.mpr (by assumption)
  omega

theorem block_size (bound : Nat) (rows : List (Row F)) : (rows.take bound).length ≤ bound := by
  rw [List.length_take]
  exact Nat.min_le_left _ _

theorem bounded_eq_scalar [DecidableEq F] (A : Arithmetic F) (bound : Nat) (positive : 0 < bound)
    (select : List (Row F) → Bool) (rows : List (Row F)) :
    normalizeBounded A bound positive select rows = rows.map (scalar A) := by
  by_cases empty : rows = []
  · simp [normalizeBounded, empty]
  · have smaller := bounded_eq_scalar A bound positive select (rows.drop bound)
    rw [normalizeBounded, dif_neg empty, smaller]
    have block : normalizeBlock A (select (rows.take bound)) (rows.take bound) =
        (rows.take bound).map (scalar A) := by
      simp [normalizeBlock, batch_eq_scalar]
    dsimp only
    rw [block, ← List.map_append, List.take_append_drop]
termination_by rows.length
decreasing_by
  rw [List.length_drop]
  have nonzero : 0 < rows.length := List.length_pos_iff.mpr empty
  omega

theorem pivot_eq_zero [DecidableEq F] (A : Operations F) (row : Row F) :
    pivot A row = A.zero ↔ ∀ x ∈ row, x = A.zero := by
  induction row with
  | nil => simp [pivot]
  | cons x rest ih =>
    by_cases h : x = A.zero <;> simp [pivot, h, ih]

theorem bounded_preserves_zero_row [DecidableEq F] (A : Arithmetic F) (bound : Nat)
    (positive : 0 < bound) (select : List (Row F) → Bool) (rows : List (Row F))
    (i : Nat) (row : Row F) (atRow : rows[i]? = some row) (zero : ∀ x ∈ row, x = A.zero) :
    (normalizeBounded A bound positive select rows)[i]? = some row := by
  have noPivot := (pivot_eq_zero A.toOperations row).mpr zero
  rw [bounded_eq_scalar, List.getElem?_map, atRow]
  simp [scalar, noPivot]

theorem pivot_scale [DecidableEq F] (A : Arithmetic F) (s : F) (hs : s ≠ A.zero) (row : Row F) :
    pivot A (scale A s row) = A.mul s (pivot A row) := by
  induction row with
  | nil => simp [pivot, scale, A.mul_zero]
  | cons x rest ih =>
    change pivot A (A.mul s x :: scale A s rest) = A.mul s (pivot A (x :: rest))
    by_cases hx : x = A.zero
    · simp [pivot, hx, A.mul_zero, ih]
    · simp [pivot, hx, A.mul_ne_zero hs hx]

theorem scalar_scale [DecidableEq F] (A : Arithmetic F) (s : F) (hs : s ≠ A.zero) (row : Row F) :
    scalar A (scale A s row) = scalar A row := by
  by_cases h : pivot A row = A.zero
  · have all := (pivot_eq_zero A.toOperations row).mp h
    have same : scale A s row = row := by
      simpa [scale] using (List.map_congr_left (g := id) (l := row) fun x mem => by
        change A.mul s x = x
        rw [all x mem, A.mul_zero])
    rw [same]
  · have invMul : A.mul (A.inv (A.mul s (pivot A row))) s = A.inv (pivot A row) := by
      rw [A.mul_comm s (pivot A row), A.unwind h hs]
    simp only [scalar, pivot_scale A s hs row, if_neg h, if_neg (A.mul_ne_zero hs h)]
    simp [scale, List.map_map, Function.comp_def, ← A.mul_assoc, invMul]

def product (A : Operations F) (left right : Row F) : Row F :=
  List.zipWith A.mul left right

theorem product_scale (A : Arithmetic F) (s t : F) (left right : Row F) :
    product A (scale A s left) (scale A t right) = scale A (A.mul s t) (product A left right) := by
  letI : Std.Associative A.mul := ⟨A.mul_assoc⟩
  letI : Std.Commutative A.mul := ⟨A.mul_comm⟩
  induction left generalizing right with
  | nil => simp [product, scale]
  | cons x left ih =>
    cases right with
    | nil => simp [product, scale]
    | cons y right =>
      change A.mul (A.mul s x) (A.mul t y) ::
          product A (scale A s left) (scale A t right) =
        A.mul (A.mul s t) (A.mul x y) :: scale A (A.mul s t) (product A left right)
      rw [ih]
      congr 1
      ac_rfl

theorem normalized_product_scale [DecidableEq F] (A : Arithmetic F)
    (s t : F) (hs : s ≠ A.zero) (ht : t ≠ A.zero) (left right : Row F) :
    scalar A (product A (scale A s left) (scale A t right)) = scalar A (product A left right) := by
  rw [product_scale, scalar_scale A _ (A.mul_ne_zero hs ht)]

def Disjoint (A : Operations F) (left right : Row F) : Prop :=
  ∀ pair ∈ left.zip right, pair.1 = A.zero ∨ pair.2 = A.zero

theorem disjoint_product [DecidableEq F] (A : Arithmetic F) (left right : Row F)
    (disjoint : Disjoint A left right) :
    scalar A (product A left right) = List.replicate (min left.length right.length) A.zero := by
  have zeros : product A left right = List.replicate (min left.length right.length) A.zero := by
    induction left generalizing right with
    | nil => simp [product]
    | cons x left ih =>
      cases right with
      | nil => simp [product]
      | cons y right =>
        have head : x = A.zero ∨ y = A.zero := disjoint (x, y) (by simp)
        have tail : Disjoint A left right := fun pair mem => disjoint pair (by simp [mem])
        have h : A.mul x y = A.zero := by
          rcases head with hx | hy
          · rw [hx, A.zero_mul]
          · rw [hy, A.mul_zero]
        change A.mul x y :: product A left right =
          List.replicate (min (left.length + 1) (right.length + 1)) A.zero
        rw [h, ih right tail, Nat.succ_min_succ, List.replicate_succ]
  have h : pivot A (product A left right) = A.zero := by
    apply (pivot_eq_zero A.toOperations _).mpr
    simp [zeros, List.mem_replicate]
  unfold scalar
  rw [if_pos h, zeros]

/-- Square-and-multiply with bounded intermediate residues. -/
def powMod (p x e : Nat) : Nat :=
  if h : e = 0 then 1 % p
  else
    let halfPower := powMod p (x * x % p) (e / 2)
    if e % 2 = 0 then halfPower else x * halfPower % p
termination_by e
decreasing_by omega

namespace WideFixture

def prime : Nat := 2^256 - 2^32 - 977

def wide : Operations Nat where
  zero := 0
  one := 1
  mul a b := a * b % prime
  inv a := powMod prime a (prime - 2)

private def zeroRow : Row Nat := [0, 0, 0, 0, 0]
private def rowA : Row Nat := [0, prime - 3, prime - 6, 0, prime - 9]
private def rowB : Row Nat := [13, 26, 0, prime - 13, 39]
private def rowC : Row Nat := [0, 0, 0, 5, 10]
private def normA : Row Nat := [0, 1, 2, 0, 3]
private def normB : Row Nat := [1, 2, 0, prime - 1, 3]
private def normC : Row Nat := [0, 0, 0, 1, 2]
private def mixed : List (Row Nat) := (List.replicate 8 [rowA, zeroRow, rowB, rowC]).flatten
private def fixture : List (Row Nat) :=
  List.replicate 32 zeroRow ++ mixed ++ [zeroRow, rowC, zeroRow, zeroRow, zeroRow, zeroRow]

private def useBatch (rows : List (Row Nat)) : Bool :=
  let k := (rows.filter (fun row => pivot wide row != 0)).length
  decide (256 + 9 * k < 261 * k)

-- Check the actual arithmetic for every scalar inverse and the mixed block's one inverse.
#guard [prime - 3, 13, 5, (forward wide 1 mixed).1].all (fun a => wide.mul a (wide.inv a) == 1)
#guard (forward wide 1 (List.replicate 32 zeroRow)).2.1 == false
#guard ((forward wide 1 mixed).2.2.filterMap (fun frame => frame.saved.map Prod.snd)) ==
  (List.replicate 8 [prime - 3, 13, 5]).flatten
#guard batch wide mixed == mixed.map (scalar wide)
#guard normalizeBounded wide 32 (by decide) useBatch fixture ==
  List.replicate 32 zeroRow ++ (List.replicate 8 [normA, zeroRow, normB, normC]).flatten ++
    [zeroRow, normC, zeroRow, zeroRow, zeroRow, zeroRow]
#guard scalar wide (product wide (scale wide (prime - 7) rowA) (scale wide 19 rowB)) ==
  scalar wide (product wide rowA rowB)
#guard scalar wide (product wide (scale wide (prime - 7) rowA)
  (scale wide 19 [13, 0, 0, 26, 0])) == zeroRow

end WideFixture

#print axioms forward_saved_pivots
#print axioms forward_total
#print axioms backward_forward
#print axioms batch_all_zero
#print axioms batch_eq_scalar
#print axioms bounded_eq_scalar
#print axioms bounded_preserves_zero_row
#print axioms normalized_product_scale
#print axioms disjoint_product

end ProjectiveBatch
