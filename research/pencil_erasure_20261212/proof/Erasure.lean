import Std

namespace Erasure

-- H ranges over the prefixes reaching one state, F over common continuations.
-- E is a row identity, T a signed term, V a running vector sum.
variable {E T V H F : Type}

structure Rule (E T V : Type) where
  edge : T → E
  step : V → T → V
  start : V
  target : V
  pos : E → T
  neg : E → T
  posEdge : ∀ e, edge (pos e) = e
  negEdge : ∀ e, edge (neg e) = e
  undo : ∀ v e, step (step v (pos e)) (neg e) = v
  cap : Nat

variable (r : Rule E T V)

def Valid (seen : E → Prop) (xs : List T) : Prop :=
  xs.foldl r.step r.start = r.target ∧ ∀ t ∈ xs, seen (r.edge t)

def extendList (xs : List T) (e : E) := xs ++ [r.pos e, r.neg e]

theorem extension (seen : E → Prop) (xs : List T) (e : E) :
    Valid r seen (extendList r xs e) ↔ Valid r seen xs ∧ seen e := by
  simp [Valid, extendList, List.foldl_append, r.undo, and_assoc]
  intro _
  constructor
  · intro h
    refine ⟨fun t ht => h t (Or.inl ht), ?_⟩
    simpa [r.posEdge] using h (r.pos e) (Or.inr (Or.inl rfl))
  · rintro ⟨h, he⟩ t (ht | rfl | rfl)
    · exact h t ht
    · simpa [r.posEdge] using he
    · simpa [r.negEdge] using he

-- A judge is the acceptance predicate on one frozen record. No adaptive queries.
def Exact (judge : List T → Prop) (seen : E → Prop) : Prop :=
  ∀ xs, xs.length ≤ r.cap + 2 → (judge xs ↔ Valid r seen xs)

theorem test (judge : List T → Prop) (seen : E → Prop) (ok : Exact r judge seen)
    (xs : List T) (len : xs.length ≤ r.cap) (yes : judge xs) (e : E) :
    judge (extendList r xs e) ↔ seen e := by
  have hit := (ok xs (by omega)).mp yes
  have size : (extendList r xs e).length ≤ r.cap + 2 := by
    simp [extendList, len]
  rw [ok _ size, extension]
  simp [hit]

-- The premises are required only for a successful suffix. In particular
-- this relation says nothing about what a recorder does upon erasure.
def Productive (past : H → E → Prop) (later : F → E → Prop) (f : F) : Prop :=
  ∃ (judge : List T → Prop) (xs : List T), xs.length ≤ r.cap ∧ judge xs ∧
    ∀ h, Exact r judge (fun e => past h e ∨ later f e)

variable (past : H → E → Prop) (later : F → E → Prop)

theorem agreement {f : F} (ok : Productive r past later f)
    (x y : H) (e : E) :
    (past x e ∨ later f e) ↔ (past y e ∨ later f e) := by
  obtain ⟨judge, xs, len, yes, exactAll⟩ := ok
  exact (test r judge _ (exactAll x) xs len yes e).symm.trans
    (test r judge _ (exactAll y) xs len yes e)

theorem resolve {f : F} (ok : Productive r past later f)
    (x : H) (e : E) (hx : past x e) (diff : ¬∀ y, past y e) :
    later f e := by
  apply Classical.byContradiction
  intro absent
  exact diff (fun y => ((agreement r past later ok x y e).mp
    (Or.inl hx)).resolve_right absent)

theorem splitCount (a : List E) (b : E → Bool) :
    (a.filter b).length + (a.filter (fun e => !(b e))).length = a.length := by
  induction a with
  | nil => simp
  | cons e a ih =>
    cases h : b e <;> simp [h] <;> omega

-- Either many fixed rows must be present on every prefix in the cell,
-- or many fixed rows must occur on every productive continuation.
-- The selected list is chosen before quantifying over continuations.
theorem denseCell (x : H) (keys : List E) (m : Nat)
    (many : 2 * m ≤ keys.length) (nd : keys.Nodup)
    (present : ∀ e ∈ keys, past x e) :
    (∃ a : List E, a.Nodup ∧ m ≤ a.length ∧ ∀ e ∈ a, ∀ y, past y e) ∨
    (∃ a : List E, a.Nodup ∧ m ≤ a.length ∧
      ∀ f, Productive r past later f → ∀ e ∈ a, later f e) := by
  classical
  let b : E → Bool := fun e => decide (∀ y, past y e)
  by_cases large : m ≤ (keys.filter b).length
  · left
    refine ⟨_, List.filter_sublist.nodup nd, large, ?_⟩
    intro e he
    simpa [b] using (List.mem_filter.mp he).2
  · right
    have count := splitCount keys b
    have size : m ≤ (keys.filter (fun e => !(b e))).length := by omega
    refine ⟨_, List.filter_sublist.nodup nd, size, ?_⟩
    intro f hf e he
    obtain ⟨hmem, hbit⟩ := List.mem_filter.mp he
    apply resolve r past later hf x e (present e hmem)
    intro all
    simp [b, all] at hbit

end Erasure

#print axioms Erasure.extension
#print axioms Erasure.test
#print axioms Erasure.agreement
#print axioms Erasure.resolve
#print axioms Erasure.splitCount
#print axioms Erasure.denseCell
