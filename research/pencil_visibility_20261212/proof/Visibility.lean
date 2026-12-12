import Std

namespace Visibility

abbrev Pt := Nat × Nat
abbrev Arc := Pt × Pt

-- Dual coordinates index face centers including one exterior layer.
def Start (m n : Nat) (u : Pt) : Prop :=
  (u.2 = 0 ∧ 1 ≤ u.1 ∧ u.1 ≤ m) ∨
  (u.1 = m + 1 ∧ 1 ≤ u.2 ∧ u.2 ≤ n)

def Finish (m n : Nat) (u : Pt) : Prop :=
  (u.1 = 0 ∧ 1 ≤ u.2 ∧ u.2 ≤ n) ∨
  (u.2 = n + 1 ∧ 1 ≤ u.1 ∧ u.1 ≤ m)

def UnitStep (u v : Pt) : Prop :=
  (u.1 = v.1 ∧ v.2 = u.2 + 1) ∨ (u.2 = v.2 ∧ u.1 = v.1 + 1) ∨
  (u.1 = v.1 ∧ u.2 = v.2 + 1) ∨ (u.2 = v.2 ∧ v.1 = u.1 + 1)

-- North and west cross outgoing primal edges.
def charge (u v : Pt) : Nat := if v.2 > u.2 ∨ v.1 < u.1 then 1 else 0

-- Origins in reverse order. The freshness check prevents duplicate tails.
inductive Walk (arcs : List Arc) (s : Pt) : Pt → List Pt → Nat → Prop
  | nil : Walk arcs s s [] 0
  | step {u v xs k} : Walk arcs s u xs k → (u,v) ∈ arcs → u ∉ xs →
      Walk arcs s v (u :: xs) (k + charge u v)

variable {arcs : List Arc} {m n : Nat} {s u v : Pt} {xs : List Pt} {k : Nat}

theorem truncate (w : Walk arcs s u xs k) (h : v ∈ xs) :
    ∃ ys j, Walk arcs s v ys j ∧ v ∉ ys := by
  induction w with
  | nil => simp at h
  | step path _ fresh ih =>
    rcases List.mem_cons.mp h with rfl | tail
    · exact ⟨_, _, path, fresh⟩
    · exact ih tail

def Reach (m n : Nat) (arcs : List Arc) (v : Pt) : Prop :=
  ∃ s xs k, Start m n s ∧ Walk arcs s v xs k ∧ v ∉ xs

theorem advance (h : Reach m n arcs u) (a : (u,v) ∈ arcs) :
    Reach m n arcs v := by
  obtain ⟨s, xs, k, start, path, hu⟩ := h
  have w := path.step a hu
  by_cases mem : v ∈ u :: xs
  · obtain ⟨ys, j, p, fresh⟩ := truncate w mem
    exact ⟨s, ys, j, start, p, fresh⟩
  · exact ⟨s, _, _, start, w, mem⟩

def flux (arcs : List Arc) (f : Pt → Int) : Int :=
  (arcs.map (fun a => f a.1 - f a.2)).sum

theorem nonpositive (f : Pt → Int) (mono : ∀ a ∈ arcs, f a.1 ≤ f a.2) :
    flux arcs f ≤ 0 := by
  induction arcs with
  | nil => simp [flux]
  | cons a rest ih =>
    have one := mono a (by simp)
    have tail := ih (fun e he => mono e (by simp [he]))
    change f a.1 - f a.2 + flux rest f ≤ 0
    omega

-- The mixed boundary satisfies this identity by telescoping around faces.
def Balance (m n : Nat) (arcs : List Arc) : Prop :=
  ∀ f : Pt → Int, (∀ x, Start m n x → f x = 1) →
    (∀ x, Finish m n x → f x = 0) → flux arcs f = 1

theorem crossing (bal : Balance m n arcs) :
    ∃ v, Finish m n v ∧ Reach m n arcs v := by
  classical
  apply Classical.byContradiction
  intro no
  let f := fun x => if Reach m n arcs x then (1 : Int) else 0
  have pos : flux arcs f = 1 := by
    apply bal
    · intro x hx
      have yes : Reach m n arcs x := ⟨x, [], 0, hx, .nil, by simp⟩
      simp [f, yes]
    · intro x hx
      have neg : ¬ Reach m n arcs x := fun h => no ⟨x, hx, h⟩
      simp [f, neg]
  have neg : flux arcs f ≤ 0 := by
    apply nonpositive
    intro a ha
    by_cases h : Reach m n arcs a.1
    · have h' : Reach m n arcs a.2 := advance h ha
      simp [f, h, h']
    · simp [f, h]
      split <;> omega
  omega

theorem drift (unit : ∀ a ∈ arcs, UnitStep a.1 a.2) (w : Walk arcs s v xs k) :
    xs.Nodup ∧ k ≤ xs.length ∧
    xs.length + v.2 + s.1 = 2*k + s.2 + v.1 ∧
    s.1 ≤ v.1 + k ∧ v.2 ≤ s.2 + k := by
  induction w with
  | nil => simp
  | @step x y l j path a fresh ih =>
    refine ⟨List.nodup_cons.mpr ⟨fresh, ih.1⟩, ?_⟩
    have dirs : UnitStep x y := unit (x,y) a
    rw [List.length_cons]
    unfold UnitStep at dirs
    unfold charge
    split <;> omega

-- A balanced cut forces a simple dual trail, a bounded set of possible
-- origins for each length and at least a third of its steps charged.
theorem obstruction (bal : Balance m n arcs)
    (unit : ∀ a ∈ arcs, UnitStep a.1 a.2) (wide : m ≤ 2*n) (tall : n ≤ 2*m) :
    ∃ s v xs k, Start m n s ∧ Finish m n v ∧ Walk arcs s v xs k ∧
      xs.Nodup ∧ v ∉ xs ∧ 0 < xs.length ∧ xs.length ≤ 3*k ∧
      ((s.2 = 0 ∧ s.1 ≤ 2*xs.length) ∨
       (s.1 = m+1 ∧ n+1 ≤ s.2 + 2*xs.length)) := by
  obtain ⟨v, last, s, xs, k, first, path, fresh⟩ := crossing bal
  obtain ⟨nd, bound, eq, x, y⟩ := drift unit path
  refine ⟨s, v, xs, k, first, last, path, nd, fresh, ?_⟩
  unfold Start at first
  unfold Finish at last
  omega

end Visibility

#print axioms Visibility.truncate
#print axioms Visibility.advance
#print axioms Visibility.nonpositive
#print axioms Visibility.crossing
#print axioms Visibility.drift
#print axioms Visibility.obstruction
