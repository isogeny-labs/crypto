import Std

namespace Archive
variable {p : Nat}
abbrev Tape (p : Nat) := List (Fin p)
abbrev Slots (p : Nat) := Fin p → List Nat

theorem volume {α β : Type} (a : List α) (f : α → List β) (k : Nat)
    (h : ∀ x ∈ a, (f x).length ≤ k) :
    (a.flatMap f).length ≤ a.length * k := by
  induction a with
  | nil => simp
  | cons x xs ih =>
    rw [List.flatMap_cons, List.length_append, List.length_cons, Nat.succ_mul,
        Nat.add_comm (xs.length * k)]
    exact Nat.add_le_add (h x (by simp)) (ih (fun y hy => h y (by simp [hy])))

def words (p : Nat) : Nat → List (Tape p)
  | 0 => [[]]
  | n+1 => (List.finRange p).flatMap fun a => (words p n).map (a :: ·)

theorem allWords (x : Tape p) : x ∈ words p x.length := by
  induction x with
  | nil => simp [words]
  | cons a x ih =>
    rw [List.length_cons, words]
    exact List.mem_flatMap.mpr ⟨a, List.mem_finRange a, List.mem_map.mpr ⟨x, ih, rfl⟩⟩

theorem wordBound (p n : Nat) : (words p n).length ≤ p ^ n := by
  induction n with
  | zero => simp [words]
  | succ n ih =>
    rw [words, Nat.pow_succ, Nat.mul_comm]
    apply Nat.le_trans (volume _ _ (p ^ n) (by intros; simpa using ih))
    simp

-- Removing one witness shifts later indices. No order on the answers is needed.
def shrink (i j : Nat) := if j < i then j else j - 1

theorem restore {α : Type} {x : List α} {a : α} {i : Nat} (hit : x[i]? = some a) :
    (x.eraseIdx i).insertIdx i a = x := by
  induction x generalizing i with
  | nil => simp at hit
  | cons b x ih =>
    cases i with
    | zero => simp at hit; simp [hit]
    | succ j =>
      simp at hit
      simp [ih hit]

def Fits (s : Slots p) (keys x : Tape p) : Prop :=
  ∀ a ∈ keys, ∃ i ∈ s a, x[i]? = some a

theorem residual {s : Slots p} {keys x : Tape p} {a : Fin p} {i : Nat}
    (uniq : a ∉ keys) (hit : x[i]? = some a) (ok : Fits s keys x) :
    Fits (fun b => (s b).map (shrink i)) keys (x.eraseIdx i) := by
  intro b hb
  obtain ⟨j, hj, val⟩ := ok b hb
  have ne : j ≠ i := by
    intro e
    subst j
    rw [hit] at val
    exact uniq ((Option.some.inj val).symm ▸ hb)
  refine ⟨shrink i j, List.mem_map.mpr ⟨j, hj, rfl⟩, ?_⟩
  rw [List.getElem?_eraseIdx]
  by_cases h : j < i
  · simp [shrink, h, val]
  · have h1 : ¬j - 1 < i := by omega
    have h2 : j - 1 + 1 = j := by omega
    simp [shrink, h, h1, h2, val]

-- Reverse deletion enumerates a superset. Collisions can only lower its cardinality.
def expand (n : Nat) (s : Slots p) : Tape p → List (Tape p)
  | [] => words p n
  | a :: keys => (s a).flatMap fun i =>
    (expand n (fun b => (s b).map (shrink i)) keys).map (fun y => y.insertIdx i a)

theorem recover {s : Slots p} {keys x : Tape p} {n : Nat}
    (nd : keys.Nodup) (size : x.length = n + keys.length) (ok : Fits s keys x) :
    x ∈ expand n s keys := by
  induction keys generalizing s x with
  | nil =>
    simp at size
    rw [expand, ← size]
    exact allWords x
  | cons a keys ih =>
    obtain ⟨i, hi, hit⟩ := ok a (by simp)
    obtain ⟨uniq, tail⟩ := List.nodup_cons.mp nd
    have rem := residual uniq hit (s := s) (fun b hb => ok b (by simp [hb]))
    have len : (x.eraseIdx i).length = n + keys.length := by
      have lt := (List.getElem?_eq_some_iff.mp hit).choose
      rw [List.length_eraseIdx, ite_eq_left lt]
      simp at size
      omega
    rw [expand]
    exact List.mem_flatMap.mpr ⟨i, hi, List.mem_map.mpr
      ⟨_, ih tail len rem, restore hit⟩⟩

theorem expandBound (n w : Nat) (s : Slots p) (keys : Tape p)
    (width : ∀ a, (s a).length ≤ w) :
    (expand n s keys).length ≤ w ^ keys.length * p ^ n := by
  induction keys generalizing s with
  | nil => simpa [expand] using wordBound p n
  | cons a keys ih =>
    rw [expand, List.length_cons, Nat.pow_succ, Nat.mul_comm (w ^ keys.length),
        Nat.mul_assoc]
    apply Nat.le_trans (volume _ _ (w ^ keys.length * p ^ n) ?_)
    · exact Nat.mul_le_mul_right _ (width a)
    · intro i _
      rw [List.length_map]
      exact ih _ (fun b => by simpa using width b)

-- Each state chooses its own distinct keys and allowed slots.
theorem stateCount {σ : Type} (states : List σ) (keys : σ → Tape p)
    (s : σ → Slots p) (m n w : Nat)
    (width : ∀ z ∈ states, ∀ a, (s z a).length ≤ w)
    (size : ∀ z ∈ states, (keys z).length = m)
    (xs : List (Tape p)) (unique : xs.Nodup)
    (audit : ∀ x ∈ xs, x.length = n + m ∧
      ∃ z ∈ states, (keys z).Nodup ∧ Fits (s z) (keys z) x) :
    xs.length ≤ states.length * (w ^ m * p ^ n) := by
  let f := fun z => expand n (s z) (keys z)
  have sub : xs ⊆ states.flatMap f := by
    intro x hx
    obtain ⟨len, z, hz, nd, fit⟩ := audit x hx
    exact List.mem_flatMap.mpr ⟨z, hz, recover nd (by rw [size z hz]; exact len) fit⟩
  refine Nat.le_trans (unique.length_le_of_subset sub) (volume _ f _ ?_)
  intro z hz
  simpa [f, size z hz] using expandBound n w (s z) (keys z) (width z hz)

end Archive

#print axioms Archive.volume
#print axioms Archive.allWords
#print axioms Archive.wordBound
#print axioms Archive.restore
#print axioms Archive.residual
#print axioms Archive.recover
#print axioms Archive.expandBound
#print axioms Archive.stateCount
