import Init
import Init.Omega

/-!
# The shell-weight identity for the paper's Example 6.2

Lemma 6.1 of the paper is stated for arbitrary height `h` and
`H_h = floor (h N_0^2 / 12)`; its proof uses theta modular forms.
This file checks the explicit small instance in Example 6.2
(`A = 2`, `h = 2`, `B = 5`, `H_2 = 66`).

For a coordinate `(v,w)` write `r = v + 2w (mod 5)` and `n = v^2+w^2`.
The list `coords` enumerates the 17×17 box `(v,w) ∈ [-8,8]^2`; every integer
solution of `v^2+w^2 ≤ 66` lies in this box.  The table `coordTable` records
the numbers of coordinate pairs for each norm `n ≤ 66` and residue `r < 5`.
The two coordinate pairs of a shell vector are independent across coordinates,
so the `h = 2` shell count is

  `a_j(z_0,z_1) = sum_{n=0}^j coordCount n z_0 * coordCount (j-n) z_1`.

The theorem `example_shell_weights` proves the cleared-denominator form of
Example 6.2:

  `3 a_0(z) - 45 a_2(z) + a_66(z) = 3`
  (equivalently `a_0(z) - 15 a_2(z) + a_66(z)/3 = 1`)

for every `z ∈ (Z/5)^2`, using only Lean's kernel reduction (`decide`) over
the finite 17×17×17×17 enumeration.  The general Lemma 6.1 remains unproved.
-/

namespace ShellWeights

def vals : List Nat := List.range 17

def sqShift (i : Nat) : Nat :=
  if i >= 8 then (i - 8) * (i - 8) else (8 - i) * (8 - i)

def norm2 (a b : Nat) : Nat := sqShift a + sqShift b

def res5 (a b : Nat) : Nat := (a + 2 * b + 1) % 5

def coords : List (Nat × Nat) := vals.flatMap (fun a => vals.map (fun b => (a, b)))

def cell : List Nat → Nat → Nat
  | [], _ => 0
  | x :: _, 0 => x
  | _ :: xs, k + 1 => cell xs k

def tabCell : List (List Nat) → Nat → Nat → Nat
  | [], _, _ => 0
  | row :: _, 0, s => cell row s
  | _ :: rows, n + 1, s => tabCell rows n s

def incAt (i : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => match i with
    | 0 => (x + 1) :: xs
    | k + 1 => x :: incAt k xs

def incRow (n r : Nat) : List (List Nat) → List (List Nat)
  | [] => []
  | row :: rows => match n with
    | 0 => incAt r row :: rows
    | k + 1 => row :: incRow k r rows

theorem incAt_eq_of_le (i : Nat) (row : List Nat) (h : row.length ≤ i) :
    incAt i row = row := by
  induction row generalizing i with
  | nil => simp [incAt]
  | cons x xs ih =>
    cases i with
    | zero => simp [List.length] at h
    | succ k =>
      simp only [incAt]
      have h' : xs.length ≤ k := by simp [List.length] at h; omega
      rw [ih k h']

theorem cell_incAt_lt (row : List Nat) (i s : Nat) (h : i < row.length) :
    cell (incAt i row) s = cell row s + (if s = i then 1 else 0) := by
  induction row generalizing i s with
  | nil => simp at h
  | cons x xs ih =>
    cases i with
    | zero =>
      cases s with
      | zero => simp [incAt, cell]
      | succ j => simp [incAt, cell]
    | succ k =>
      cases s with
      | zero => simp [incAt, cell]
      | succ j =>
        simp only [incAt, cell]
        have hk : k < xs.length := by simp [List.length] at h; omega
        rw [ih k j hk]
        by_cases hjk : j = k
        · subst j; simp
        · simp [hjk]

theorem incAt_length (i : Nat) (row : List Nat) :
    (incAt i row).length = row.length := by
  induction row generalizing i with
  | nil => simp [incAt]
  | cons x xs ih =>
    cases i with
    | zero => simp [incAt]
    | succ k => simp [incAt, ih]

theorem incRow_length (n r : Nat) (tab : List (List Nat)) :
    (incRow n r tab).length = tab.length := by
  induction tab generalizing n with
  | nil => simp [incRow]
  | cons row rows ih =>
    cases n with
    | zero => simp [incRow]
    | succ k => simp [incRow, ih]

theorem incRow_rows (n r : Nat) (tab : List (List Nat))
    (h : ∀ row ∈ tab, row.length = 5) :
    ∀ row ∈ incRow n r tab, row.length = 5 := by
  induction tab generalizing n with
  | nil => simp [incRow]
  | cons head tail ih =>
    cases n with
    | zero =>
      intro row hrow
      simp only [incRow, List.mem_cons] at hrow
      rcases hrow with rfl | htail
      · rw [incAt_length]
        exact h head (List.mem_cons_self ..)
      · exact h row (List.mem_cons_of_mem head htail)
    | succ k =>
      intro row hrow
      simp only [incRow, List.mem_cons] at hrow
      rcases hrow with rfl | htail
      · exact h row (List.mem_cons_self ..)
      · exact ih k (fun x hx => h x (List.mem_cons_of_mem head hx)) row htail

def ValidTable (tab : List (List Nat)) : Prop :=
  tab.length = 67 ∧ ∀ row ∈ tab, row.length = 5

theorem mem_replicate_eq (n : Nat) (x : List Nat) (y : List Nat)
    (h : y ∈ List.replicate n x) : y = x := by
  induction n with
  | zero => simp at h
  | succ k ih =>
    simp only [List.replicate, List.mem_cons] at h
    rcases h with rfl | hmem
    · rfl
    · exact ih hmem

theorem cell_replicate (x n s : Nat) (hs : s < n) :
    cell (List.replicate n x) s = x := by
  induction n generalizing s with
  | zero => omega
  | succ k ih =>
    cases s with
    | zero => simp [List.replicate, cell]
    | succ j =>
      simp only [List.replicate, cell]
      exact ih j (by omega)

def insertPair (tab : List (List Nat)) (p : Nat × Nat) : List (List Nat) :=
  if norm2 p.1 p.2 < 67 then incRow (norm2 p.1 p.2) (res5 p.1 p.2) tab else tab

def freshTable : List (List Nat) := List.replicate 67 (List.replicate 5 0)

def buildTable : List (List Nat) := coords.foldl insertPair freshTable

def countPairs (m s : Nat) : List (Nat × Nat) → Nat
  | [] => 0
  | p :: ps =>
      (if norm2 p.1 p.2 = m ∧ res5 p.1 p.2 = s then 1 else 0) +
        countPairs m s ps

def coordCount (m s : Nat) : Nat := countPairs m s coords

theorem tabCell_incRow (n r m s : Nat) (tab : List (List Nat))
    (hr : r < 5) (hs : s < 5) (htab : ∀ row ∈ tab, row.length = 5)
    (hm : m < tab.length) :
    tabCell (incRow n r tab) m s =
      tabCell tab m s + (if m = n ∧ s = r then 1 else 0) := by
  induction tab generalizing n m with
  | nil => simp at hm
  | cons row rows ih =>
    have hrowlen : row.length = 5 := htab row (List.mem_cons_self ..)
    have htail : ∀ x ∈ rows, x.length = 5 := fun x hx =>
      htab x (List.mem_cons_of_mem row hx)
    cases n with
    | zero =>
      cases m with
      | zero =>
        simp only [incRow, tabCell]
        rw [cell_incAt_lt row r s (by omega)]
        by_cases hsr : s = r
        · subst s; simp
        · simp [hsr]
      | succ j => simp [incRow, tabCell]
    | succ k =>
      cases m with
      | zero => simp [incRow, tabCell]
      | succ j =>
        simp only [incRow, tabCell]
        have hj : j < rows.length := by simp [List.length] at hm; omega
        rw [ih k j htail hj]
        by_cases hjk : j = k
        · subst j
          by_cases hsr : s = r
          · subst s; simp
          · simp [hsr]
        · simp [hjk]

theorem valid_fresh : ValidTable freshTable := by
  constructor
  · simp [freshTable]
  · intro row hrow
    have hreq : row = List.replicate 5 0 := mem_replicate_eq 67 _ row hrow
    rw [hreq]
    simp

theorem valid_insertPair (p : Nat × Nat) (tab : List (List Nat))
    (htab : ValidTable tab) : ValidTable (insertPair tab p) := by
  by_cases hn : norm2 p.1 p.2 < 67
  · have hdef : insertPair tab p =
        incRow (norm2 p.1 p.2) (res5 p.1 p.2) tab := by
      unfold insertPair; simp [hn]
    rw [hdef]
    constructor
    · rw [incRow_length]; exact htab.1
    · intro row hrow
      exact incRow_rows (norm2 p.1 p.2) (res5 p.1 p.2) tab htab.2 row hrow
  · have hdef : insertPair tab p = tab := by
      unfold insertPair; simp [hn]
    rw [hdef]
    exact htab

theorem tabCell_insertPair (p : Nat × Nat) (m s : Nat) (tab : List (List Nat))
    (hs : s < 5) (hm : m < 67) (htab : ValidTable tab) :
    tabCell (insertPair tab p) m s =
      tabCell tab m s +
        (if norm2 p.1 p.2 = m ∧ res5 p.1 p.2 = s then 1 else 0) := by
  have hr : res5 p.1 p.2 < 5 := Nat.mod_lt _ (by decide)
  by_cases hn : norm2 p.1 p.2 < 67
  · have hdef : insertPair tab p =
        incRow (norm2 p.1 p.2) (res5 p.1 p.2) tab := by
      unfold insertPair; simp [hn]
    rw [hdef]
    have hm' : m < tab.length := by rw [htab.1]; exact hm
    rw [tabCell_incRow _ _ _ _ tab hr hs htab.2 hm']
    by_cases h : norm2 p.1 p.2 = m ∧ res5 p.1 p.2 = s
    · have h' : m = norm2 p.1 p.2 ∧ s = res5 p.1 p.2 := by omega
      rw [if_pos h', if_pos h]
    · have h' : ¬ (m = norm2 p.1 p.2 ∧ s = res5 p.1 p.2) := by omega
      rw [if_neg h', if_neg h]
  · have hdef : insertPair tab p = tab := by
      unfold insertPair; simp [hn]
    rw [hdef]
    have h' : ¬ (norm2 p.1 p.2 = m ∧ res5 p.1 p.2 = s) := by omega
    simp [h']

theorem tabCell_foldl (l : List (Nat × Nat)) (tab : List (List Nat))
    (m s : Nat) (hs : s < 5) (hm : m < 67) (htab : ValidTable tab) :
    tabCell (l.foldl insertPair tab) m s =
      tabCell tab m s + countPairs m s l := by
  induction l generalizing tab with
  | nil => simp [countPairs]
  | cons p ps ih =>
    simp only [List.foldl_cons]
    have hv := valid_insertPair p tab htab
    rw [ih (insertPair tab p) hv]
    rw [tabCell_insertPair p m s tab hs hm htab]
    simp only [countPairs]
    by_cases h : norm2 p.1 p.2 = m ∧ res5 p.1 p.2 = s
    · simp [h]; omega
    · simp [h]

theorem tabCell_replicate (n m s : Nat) (hm : m < n) (hs : s < 5) :
    tabCell (List.replicate n (List.replicate 5 0)) m s = 0 := by
  induction n generalizing m with
  | zero => omega
  | succ k ih =>
    cases m with
    | zero =>
      simp only [List.replicate, tabCell]
      exact cell_replicate 0 5 s hs
    | succ j =>
      simp only [List.replicate, tabCell]
      exact ih j (by omega)

theorem coordCount_eq_build (m s : Nat) (hm : m < 67) (hs : s < 5) :
    coordCount m s = tabCell buildTable m s := by
  unfold coordCount buildTable
  have h := tabCell_foldl coords freshTable m s hs hm valid_fresh
  have h0 : tabCell freshTable m s = 0 := tabCell_replicate 67 m s hm hs
  rw [h, h0, Nat.zero_add]

def coordTable : List (List Nat) :=
  [
  [1, 0, 0, 0, 0],
  [0, 1, 1, 1, 1],
  [0, 1, 1, 1, 1],
  [0, 0, 0, 0, 0],
  [0, 1, 1, 1, 1],
  [4, 1, 1, 1, 1],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 1, 1, 1, 1],
  [0, 1, 1, 1, 1],
  [4, 1, 1, 1, 1],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 1, 1, 1, 1],
  [0, 2, 2, 2, 2],
  [0, 1, 1, 1, 1],
  [0, 0, 0, 0, 0],
  [4, 1, 1, 1, 1],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [8, 1, 1, 1, 1],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 1, 1, 1, 1],
  [0, 0, 0, 0, 0],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 1, 1, 1, 1],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [4, 1, 1, 1, 1],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [4, 1, 1, 1, 1],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 1, 1, 1, 1],
  [8, 1, 1, 1, 1],
  [0, 0, 0, 0, 0],
  [0, 2, 2, 2, 2],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 2, 2, 2, 2],
  [0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0],
  [0, 1, 1, 1, 1],
  [8, 2, 2, 2, 2],
  [0, 0, 0, 0, 0]
  ]

def coordFast (n r : Nat) : Nat := tabCell coordTable n r

set_option maxRecDepth 100000 in
theorem buildTable_eq_coordTable : buildTable = coordTable := by
  decide

theorem coordCount_eq_fast (n r : Nat) (hn : n < 67) (hr : r < 5) :
    coordCount n r = coordFast n r := by
  rw [coordCount_eq_build n r hn hr, buildTable_eq_coordTable]
  rfl

def shellCount (j z0 z1 : Nat) : Nat :=
  ((List.range (j + 1)).foldl
    (fun acc n => acc + coordCount n z0 * coordCount (j - n) z1) 0)

def shellFast (j z0 z1 : Nat) : Nat :=
  ((List.range (j + 1)).foldl
    (fun acc n => acc + coordFast n z0 * coordFast (j - n) z1) 0)

theorem foldl_add_congr (l : List Nat) (z : Nat) (f g : Nat → Nat)
    (h : ∀ n ∈ l, f n = g n) :
    l.foldl (fun acc n => acc + f n) z = l.foldl (fun acc n => acc + g n) z := by
  induction l generalizing z f g with
  | nil => rfl
  | cons a as ih =>
    simp only [List.foldl_cons]
    rw [h a (List.mem_cons_self ..)]
    exact ih (z + g a) f g (fun n hn => h n (List.mem_cons_of_mem a hn))

theorem shellCount_eq_fast (j z0 z1 : Nat) (hj : j < 67)
    (hz0 : z0 < 5) (hz1 : z1 < 5) :
    shellCount j z0 z1 = shellFast j z0 z1 := by
  unfold shellCount shellFast
  apply foldl_add_congr
  intro n hn
  have hn' : n < j + 1 := List.mem_range.mp hn
  have hn67 : n < 67 := by omega
  have hsub : j - n < 67 := by omega
  rw [coordCount_eq_fast n z0 hn67 hz0,
    coordCount_eq_fast (j - n) z1 hsub hz1]

theorem example_counts (z0 z1 : Nat) (hz0 : z0 < 5) (hz1 : z1 < 5) :
    (shellCount 0 z0 z1 = if z0 = 0 ∧ z1 = 0 then 1 else 0) ∧
    (shellCount 2 z0 z1 = if z0 = 0 ∧ z1 = 0 then 0 else 1) ∧
    (shellCount 66 z0 z1 = if z0 = 0 ∧ z1 = 0 then 0 else 48) := by
  rw [shellCount_eq_fast 0 z0 z1 (by decide) hz0 hz1,
      shellCount_eq_fast 2 z0 z1 (by decide) hz0 hz1,
      shellCount_eq_fast 66 z0 z1 (by decide) hz0 hz1]
  have h0 : z0 = 0 ∨ z0 = 1 ∨ z0 = 2 ∨ z0 = 3 ∨ z0 = 4 := by omega
  have h1 : z1 = 0 ∨ z1 = 1 ∨ z1 = 2 ∨ z1 = 3 ∨ z1 = 4 := by omega
  rcases h0 with rfl | rfl | rfl | rfl | rfl <;>
    rcases h1 with rfl | rfl | rfl | rfl | rfl <;>
    decide

/-- The cleared-denominator form of Example 6.2:
`3 a_0 - 45 a_2 + a_66 = 3`, equivalently `a_0 - 15 a_2 + a_66 / 3 = 1`. -/
theorem example_shell_weights (z0 z1 : Nat) (hz0 : z0 < 5) (hz1 : z1 < 5) :
    3 * shellCount 0 z0 z1 + shellCount 66 z0 z1 =
      3 + 45 * shellCount 2 z0 z1 := by
  have h := example_counts z0 z1 hz0 hz1
  rw [h.1, h.2.1, h.2.2]
  by_cases hzero : z0 = 0 ∧ z1 = 0 <;> simp [hzero]

end ShellWeights

#print axioms ShellWeights.example_counts
#print axioms ShellWeights.example_shell_weights
