import Std

-- Touch, Trail and the counting helpers through ports are from #7994.
namespace Corridor
variable {E : Type}

-- Dual travel can advance only out of a missing edge.
inductive Touch (root : List E) (near : E → List E) (live : E → Prop) : E → Prop
  | start {x} : x ∈ root → Touch root near live x
  | advance {x y} : Touch root near live x → ¬live x → y ∈ near x →
      Touch root near live y

-- A cut trail starts on a reference edge and ends somewhere open.
-- All of its edges lie on the same distance cut.
inductive Trail (near : E → List E) (live cut : E → Prop) : E → Prop
  | last {x} : cut x → live x → Trail near live cut x
  | prev {x y} : cut x → y ∈ near x → Trail near live cut y →
      Trail near live cut x

def crosses (lo hi : E → Nat) (i : Nat) (x : E) : Prop :=
  lo x ≤ i ∧ i < hi x

theorem firstLive {root : List E} {near : E → List E} {live cut : E → Prop}
    {x : E} (trail : Trail near live cut x) (h : Touch root near live x) :
    ∃ y, Touch root near live y ∧ cut y ∧ live y := by
  induction trail with
  | last hx lx => exact ⟨_, h, hx, lx⟩
  | @prev x y hx xy _ ih =>
    by_cases lx : live x
    · exact ⟨x, h, hx, lx⟩
    · exact ih (.advance h lx xy)

theorem cover {root bad : List E} {near : E → List E} {live : E → Prop}
    (all : ∀ x, Touch root near live x → ¬live x → x ∈ bad)
    {x : E} (hx : Touch root near live x) :
    x ∈ root ++ bad.flatMap near := by
  cases hx with
  | start h => exact List.mem_append.mpr (.inl h)
  | advance h miss adj =>
    exact List.mem_append.mpr (.inr (List.mem_flatMap.mpr ⟨_, all _ h miss, adj⟩))

theorem ports (bad : List E) (near : E → List E) (k : Nat)
    (deg : ∀ x, (near x).length ≤ k) :
    (bad.flatMap near).length ≤ k * bad.length := by
  induction bad with
  | nil => simp
  | cons x xs ih =>
    rw [List.flatMap_cons, List.length_append, List.length_cons, Nat.mul_succ]
    have := deg x
    omega

-- A walk can repeat edges, but reaching depth d in one missing
-- component still requires representatives of all depths through d.
theorem depthCover {root : List E} {near : E → List E} {live : E → Prop}
    (depth : E → Nat) (comp : E → List E)
    (zero : ∀ x ∈ root, depth x = 0)
    (step : ∀ x, ∀ y ∈ near x, depth y ≤ depth x + 1)
    (self : ∀ x, ¬live x → x ∈ comp x)
    (same : ∀ x y, ¬live x → ¬live y → y ∈ near x → comp x = comp y)
    {x : E} (h : Touch root near live x) (miss : ¬live x) :
    List.range (depth x + 1) ⊆ (comp x).map depth := by
  induction h with
  | @start x hx =>
    intro i hi
    have le := List.mem_range.mp hi
    have z := zero x hx
    exact List.mem_map.mpr ⟨x, self x miss, by omega⟩
  | @advance x y _ mx adj ih =>
    intro i hi
    have le := List.mem_range.mp hi
    by_cases eq : depth y = i
    · exact List.mem_map.mpr ⟨y, self y miss, eq⟩
    · have nearDepth := step x y adj
      rw [← same x y mx miss adj]
      exact ih mx (List.mem_range.mpr (by omega))

theorem inside {root : List E} {near : E → List E} {live : E → Prop}
    {radius : Nat} (depth : E → Nat) (comp : E → List E)
    (zero : ∀ x ∈ root, depth x = 0)
    (step : ∀ x, ∀ y ∈ near x, depth y ≤ depth x + 1)
    (self : ∀ x, ¬live x → x ∈ comp x)
    (same : ∀ x y, ¬live x → ¬live y → y ∈ near x → comp x = comp y)
    (small : ∀ x, ¬live x → (comp x).length ≤ radius)
    {x : E} (h : Touch root near live x) : depth x ≤ radius := by
  cases h with
  | start hx => rw [zero _ hx]; exact Nat.zero_le _
  | @advance x y path mx adj =>
    have card := List.nodup_range.length_le_of_subset
      (depthCover depth comp zero step self same path mx)
    rw [List.length_range, List.length_map] at card
    exact Nat.le_trans (step _ _ adj) (Nat.le_trans card (small x mx))

-- Only the edges retained in the local search obey the distance condition.
-- The cap can be one above the proposed bound, even if the target
-- is initially labeled as unreachable in the restricted graph.
theorem localRoute (root bad : List E) (near : E → List E) (live : E → Prop)
    (lo hi depth : E → Nat) (comp : E → List E) (k dist radius : Nat)
    (zero : ∀ x ∈ root, depth x = 0)
    (step : ∀ x, ∀ y ∈ near x, depth y ≤ depth x + 1)
    (self : ∀ x, ¬live x → x ∈ comp x)
    (same : ∀ x y, ¬live x → ¬live y → y ∈ near x → comp x = comp y)
    (small : ∀ x, ¬live x → (comp x).length ≤ radius)
    (deg : ∀ x, (near x).length ≤ k)
    (all : ∀ x, Touch root near live x → ¬live x → x ∈ bad)
    (lip : ∀ x, live x → depth x ≤ radius → hi x ≤ lo x + 1)
    (witness : ∀ i < dist, ∃ x ∈ root, Trail near live (crosses lo hi i) x) :
    dist ≤ root.length + k * bad.length := by
  have subset : List.range dist ⊆ (root ++ bad.flatMap near).map lo := by
    intro i hi'
    obtain ⟨x, hx, trail⟩ := witness i (List.mem_range.mp hi')
    obtain ⟨y, hy, ⟨le, lt⟩, ly⟩ := firstLive trail (.start hx)
    have unit := lip y ly (inside depth comp zero step self same small hy)
    exact List.mem_map.mpr ⟨y, cover all hy, by omega⟩
  have h := List.nodup_range.length_le_of_subset subset
  rw [List.length_range, List.length_map, List.length_append] at h
  exact Nat.le_trans h (Nat.add_le_add_left (ports bad near k deg) _)

end Corridor
