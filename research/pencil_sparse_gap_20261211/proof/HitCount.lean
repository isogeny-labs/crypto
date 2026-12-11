import Std

/-! Discrete sums for #7834. A prefix accounts for one free nonnegative
exponent with the remaining total degree passed to the next factor.
The connection with pivot events is proved separately on paper. -/
namespace PencilGap

def partialSum (f : Nat → Nat) : Nat → Nat
  | 0 => f 0
  | n + 1 => partialSum f n + f (n+1)

def triangle := partialSum (fun j => j+1)
def triples := partialSum triangle
def hits := partialSum triples
def through := partialSum hits

theorem triangleCount (n : Nat) :
    2 * triangle n = (n+1)*(n+2) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 2 * (triangle n + (n+1+1)) = _
    rw [Nat.mul_add, ih]
    grind

theorem triplesCount (n : Nat) :
    6 * triples n = (n+1)*(n+2)*(n+3) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 6 * (triples n + triangle (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := triangleCount (n+1)
    grind

theorem hitsCount (n : Nat) :
    24 * hits n = (n+1)*(n+2)*(n+3)*(n+4) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 24 * (hits n + triples (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := triplesCount (n+1)
    grind

theorem throughCount (n : Nat) :
    120 * through n = (n+1)*(n+2)*(n+3)*(n+4)*(n+5) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 120 * (through n + hits (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := hitsCount (n+1)
    grind

-- Field work of the priced first-block visits plus any later work.
-- At d = n+2 the support bound is triangle n.
theorem workLower (n support later : Nat) (h : triangle n ≤ support) :
    ((n+1)*(n+2)) * ((n+1)*(n+2)*(n+3)*(n+4)*(n+5)) ≤
      120 * (2 * support * through n + later) := by
  rw [← throughCount, ← triangleCount]
  calc
    _ = 120 * (2 * triangle n * through n) := by ac_rfl
    _ ≤ _ := Nat.mul_le_mul_left _ (Nat.le_trans
      (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left 2 h)) (Nat.le_add_right _ _))

-- A canceled coefficient of total degree m deletes m+1 monomials
-- (the whole homogeneous layer). Sum their multiplicity through n.
def layers (f : Nat → Nat) :=
  partialSum (partialSum (partialSum (partialSum (fun m => (m+1)*f m))))

def wTriangle := partialSum (fun m => (m+1)*m)
def wTriples := partialSum wTriangle
def wHits := partialSum wTriples
def moment := partialSum wHits

theorem wTriangleCount (n : Nat) :
    3 * wTriangle n = n*(n+1)*(n+2) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 3 * (wTriangle n + (n+1+1)*(n+1)) = _
    rw [Nat.mul_add, ih]
    grind

theorem wTriplesCount (n : Nat) :
    12 * wTriples n = n*(n+1)*(n+2)*(n+3) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 12 * (wTriples n + wTriangle (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := wTriangleCount (n+1)
    grind

theorem wHitsCount (n : Nat) :
    60 * wHits n = n*(n+1)*(n+2)*(n+3)*(n+4) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 60 * (wHits n + wTriples (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := wTriplesCount (n+1)
    grind

theorem momentCount (n : Nat) :
    360 * moment n = n*(n+1)*(n+2)*(n+3)*(n+4)*(n+5) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change 360 * (moment n + wHits (n+1)) = _
    rw [Nat.mul_add, ih]
    have h := wHitsCount (n+1)
    grind

theorem momentRatio (n : Nat) :
    3 * moment n = n * through n := by
  have h : 120 * (3 * moment n) = 120 * (n * through n) := by
    calc
      _ = 360 * moment n := by rw [← Nat.mul_assoc]
      _ = n * ((n+1)*(n+2)*(n+3)*(n+4)*(n+5)) := by rw [momentCount]; ac_rfl
      _ = _ := by rw [← throughCount]; ac_rfl
  omega

theorem partialMono (f g : Nat → Nat) (n : Nat) (h : ∀ j ≤ n, f j ≤ g j) :
    partialSum f n ≤ partialSum g n := by
  induction n with
  | zero => exact h 0 (by decide)
  | succ n ih =>
    exact Nat.add_le_add (ih (fun j hj => h j (by omega))) (h _ (Nat.le_refl _))

theorem lossBound (bad : Nat → Nat) (n : Nat) (h : ∀ j ≤ n, bad j ≤ j) :
    layers bad n ≤ moment n := by
  unfold layers moment wHits wTriples wTriangle
  apply partialMono
  intro i hi
  apply partialMono
  intro j hj
  apply partialMono
  intro k hk
  apply partialMono
  intro m hm
  exact Nat.mul_le_mul_left _ (h m (by omega))

-- Conditional on the per-layer polynomial root bound and the partition
-- of hits into surviving and lost ones across all generator mixtures.
theorem someMixture (n : Nat) (counts : List Nat) (bad : Nat → Nat)
    (many : n < counts.length)
    (roots : ∀ j ≤ n, bad j ≤ j)
    (partition : counts.sum + layers bad n = counts.length * through n) :
    ∃ v ∈ counts, 2 * through n ≤ 3 * v := by
  have loss := Nat.mul_le_mul_left 3 (lossBound bad n roots)
  rw [momentRatio] at loss
  have bound := Nat.mul_le_mul_right (through n) (Nat.le_of_lt many)
  have total : counts.length * (2 * through n) ≤ 3 * counts.sum := by
    rw [Nat.mul_left_comm]
    omega
  by_cases good : ∃ v ∈ counts, 2 * through n ≤ 3 * v
  · exact good
  · have gap : ∀ l : List Nat, (∀ v ∈ l, 3 * v < 2 * through n) →
        3 * l.sum + l.length ≤ l.length * (2 * through n) := by
      intro l
      induction l with
      | nil => simp
      | cons x xs ih =>
        intro hx
        have xlt := hx x (by simp)
        have tail := ih (fun v hv => hx v (by simp [hv]))
        rw [List.sum_cons, List.length_cons, Nat.mul_add, Nat.add_mul xs.length 1, Nat.one_mul]
        omega
    have strict := gap counts (fun v hv => Nat.lt_of_not_ge (fun h => good ⟨v, hv, h⟩))
    omega

-- Dense indexing of one merge. Zero residues denote absent keys.
-- A tuple consists of a current-row entry and a normalized pivot entry.
def writes (p a : Nat) (e : Nat × Nat) : Nat :=
  if e.2 = 0 then (if e.1 = 0 then 0 else 1)
  else if (e.1 + p - a * e.2 % p) % p = 0 then 0 else 1

def deletes (p a : Nat) (e : Nat × Nat) : Nat :=
  if e.2 = 0 then 0 else if (e.1 + p - a * e.2 % p) % p = 0 then 1 else 0

def visits (e : Nat × Nat) : Nat := if e.2 = 0 then 0 else 1
def copies (e : Nat × Nat) : Nat := if e.2 = 0 ∧ e.1 ≠ 0 then 1 else 0

theorem entryBalance (p a : Nat) (e : Nat × Nat) :
    writes p a e + deletes p a e = visits e + copies e := by
  unfold writes deletes visits copies
  split <;> simp_all <;> split <;> simp_all

theorem mergeBalance (p a : Nat) (es : List (Nat × Nat)) :
    (es.map (writes p a)).sum + (es.map (deletes p a)).sum =
      (es.map visits).sum + (es.map copies).sum := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    simp only [List.map_cons, List.sum_cons]
    have h := entryBalance p a e
    omega

-- B is the number of multiples per generator in the last degree.
-- The first B pivots and their input each have at least B terms.
theorem peakComparison (B given centered : Nat)
    (first : (B+1)*B ≤ given) (sparse : centered = 8*(B+1)) :
    B * centered ≤ 8 * given := by
  rw [sparse]
  calc
    _ = 8 * ((B+1)*B) := by ac_rfl
    _ ≤ _ := Nat.mul_le_mul_left 8 first

end PencilGap

#print axioms PencilGap.triangleCount
#print axioms PencilGap.triplesCount
#print axioms PencilGap.hitsCount
#print axioms PencilGap.throughCount
#print axioms PencilGap.workLower
#print axioms PencilGap.wTriangleCount
#print axioms PencilGap.wTriplesCount
#print axioms PencilGap.wHitsCount
#print axioms PencilGap.momentCount
#print axioms PencilGap.momentRatio
#print axioms PencilGap.partialMono
#print axioms PencilGap.lossBound
#print axioms PencilGap.someMixture
#print axioms PencilGap.entryBalance
#print axioms PencilGap.mergeBalance
#print axioms PencilGap.peakComparison
