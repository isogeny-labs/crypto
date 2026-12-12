import Std

namespace Reflection
variable {V : Type}

-- The support lists may contain extra labels or repetitions.
def orbit (u : List V) (f : V → V) := u ++ u.map f

def bad (plus : V → V → V) (u w : List V) :=
  u.flatMap fun x => w.map (plus x)

theorem volume (plus : V → V → V) (u w : List V) :
    (bad plus u w).length = u.length * w.length := by
  induction u with
  | nil => simp [bad]
  | cons x xs ih =>
    simp only [bad, List.flatMap_cons, List.length_append, List.length_map] at *
    rw [ih, List.length_cons, Nat.succ_mul, Nat.add_comm]

theorem avoids (plus : V → V → V) (u w : List V) (r : V → V) (z : V)
    (hz : z ∉ bad plus u w) (key : ∀ x, plus x (r x) = z) :
    ∀ y ∈ u.map r, y ∉ w := by
  intro y hy hw
  obtain ⟨x, hx, rfl⟩ := List.mem_map.mp hy
  exact hz (List.mem_flatMap.mpr ⟨x, hx, List.mem_map.mpr ⟨r x, hw, key x⟩⟩)

theorem stable (u : List V) (r : V → V) (inv : ∀ x, r (r x) = x) :
    ∀ x ∈ orbit u r, r x ∈ orbit u r := by
  intro x hx
  rcases List.mem_append.mp hx with h | h
  · exact List.mem_append.mpr (.inr (List.mem_map.mpr ⟨x, h, rfl⟩))
  · obtain ⟨y, hy, rfl⟩ := List.mem_map.mp h
    rw [inv]
    exact List.mem_append.mpr (.inl hy)

inductive Reach (e : V → V → Prop) (s : V) : V → Prop
  | start : Reach e s s
  | step {x y} : Reach e s x → e x y → Reach e s y

def arcs (a b c : V → V) (p q : V → Prop) (x y : V) : Prop :=
  (p x ∧ y = a x) ∨ (q x ∧ y = b x) ∨ y = c x

-- For a fixed first support discard a short list of second sums.
-- With the second support now arbitrary, discard a short list of third sums.
theorem obstruction (s t : V) (a b c : V → V) (p q : V → Prop)
    (plus : V → V → V) (w z : List V) (j k : V)
    (ha : ∀ x, a (a x) = x) (hb : ∀ x, b (b x) = x)
    (hc : ∀ x, c (c x) = x)
    (bj : ∀ x, plus x (b x) = j) (ck : ∀ x, plus x (c x) = k)
    (st : s ≠ t) (at' : a s ≠ t) (tw : t ∈ w)
    (pw : ∀ x, p x → x ∈ w) (qz : ∀ x, q x → x ∈ z)
    (reach : Reach (arcs a b c p q) s t) :
    j ∈ bad plus [s, a s] w ∨ k ∈ bad plus (orbit [s, a s] b) (w ++ z) := by
  apply Classical.byContradiction
  intro h
  let u := [s, a s]
  let v := orbit u b
  have first := avoids plus u w b j (fun hj => h (.inl hj)) bj
  have second := avoids plus v (w ++ z) c k (fun hk => h (.inr hk)) ck
  have close : ∀ x y, x ∈ orbit v c → arcs a b c p q x y → y ∈ orbit v c := by
    intro x y hx e
    rcases e with ⟨hp, rfl⟩ | ⟨hq, rfl⟩ | rfl
    · have hv : x ∈ v := (List.mem_append.mp hx).resolve_right
        (fun hm => second x hm (List.mem_append.mpr (.inl (pw x hp))))
      have hu : x ∈ u := (List.mem_append.mp hv).resolve_right
        (fun hm => first x hm (pw x hp))
      have hu' : a x ∈ u := by
        change x ∈ [s, a s] at hu
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hu
        rcases hu with rfl | rfl <;> simp [u, ha]
      exact List.mem_append.mpr (.inl (List.mem_append.mpr (.inl hu')))
    · have hv : x ∈ v := (List.mem_append.mp hx).resolve_right
        (fun hm => second x hm (List.mem_append.mpr (.inr (qz x hq))))
      exact List.mem_append.mpr (.inl (stable u b hb x hv))
    · exact stable v c hc x hx
  have all : ∀ x, Reach (arcs a b c p q) s x → x ∈ orbit v c := by
    intro x path
    induction path with
    | start => simp [orbit, v, u]
    | step _ e ih => exact close _ _ ih e
  have tv : t ∈ v := (List.mem_append.mp (all t reach)).resolve_right
    (fun hm => second t hm (List.mem_append.mpr (.inl tw)))
  have tu : t ∈ u := (List.mem_append.mp tv).resolve_right
    (fun hm => first t hm tw)
  simp [u, Ne.symm st, Ne.symm at'] at tu

theorem prices (plus : V → V → V) (s : V) (a b : V → V) (w z : List V) :
    (bad plus [s, a s] w).length = 2 * w.length ∧
    (bad plus (orbit [s, a s] b) (w ++ z)).length = 4 * (w.length + z.length) := by
  simp [volume, orbit]
end Reflection
