import FrameNodes

/-! Enumerate a fiber by regular translates of any lift. -/
namespace ThetaSections
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k : Type} [Field k] {n : Nat}
open Atlas
variable {X I J : Type} {C : J → Patch k X I} {q : X → X}
  {s : X → k} {W U V : X → Prop}

structure Sheets (A : Space k X) (q : X → X) (n : Nat) where
  shift : Fin (n+1) → X → X
  reg : ∀ i, Regular A A (shift i)
  same : ∀ i x, q (shift i x) = q x
  inj : ∀ x, Function.Injective (fun i => shift i x)
  all : ∀ x y, q y = q x → ∃ i, shift i x = y

def Region (q : X → X) (W : X → Prop) (s : X → k) (y : X) : Prop :=
  (∀ x, q x = y → W x) ∧ (∀ x z, q x = y → q z = y → s x = s z → x = z)

theorem onChart (a : Compatible C) {x : X} {j : J} (d : (C j).dom x)
    (p : (space C).reg U s) (h : U x) :
    Near (C j) x U ∧ Frac (C j) x s := by
  obtain ⟨i,⟨t,r,b,w⟩,l⟩ := fromSection p h
  have m := a.change x j i d b.1
  exact ⟨m.near ⟨t,r,b,w⟩,m.frac l⟩

theorem nearAll {T : Type} {c : Patch k X I} {x : X} (d : c.dom x)
    (l : List T) {P : T → X → Prop} (p : ∀ i, Near c x (P i)) :
    Near c x (fun z => ∀ i ∈ l, P i z) := by
  induction l with
  | nil => exact (neighborhood d).mono fun _ _ _ m => (List.not_mem_nil m).elim
  | cons t l ih =>
    refine ((p t).both ih).mono ?_
    intro y h i u
    rcases List.mem_cons.mp u with rfl|v
    · exact h.1
    exact h.2 i v

theorem nearFin {c : Patch k X I} {x : X} (d : c.dom x)
    {P : Fin n → X → Prop} (p : ∀ i, Near c x (P i)) :
    Near c x (fun z => ∀ i, P i z) :=
  (nearAll d (List.finRange n) p).mono fun _ h i => h i (by simp)

variable (a : Compatible C) (r : Sheets (space C) q n)
  (ow : (space C).opened W) (rs : (space C).reg W s)

include r in
theorem Sheets.separate {x : X} (h : Region q W s (q x)) :
    Function.Injective (fun i => s (r.shift i x)) :=
  fun i j e => r.inj x (h.2 _ _ (r.same i x) (r.same j x) e)

include a r ow rs in
theorem regionOpen : (space C).opened (pre q (Region q W s)) := by
  intro x hx
  obtain ⟨j,d⟩ := a.cover x
  have f (i) := onChart a d ((r.reg i).pull _ ow _ rs)
    (show W (r.shift i x) from hx.1 _ (r.same i x))
  have m : Near (C j) x (fun z => ∀ i, W (r.shift i z)) := nearFin d fun i => (f i).1
  have t : Near (C j) x (fun z => ∀ i l, s (r.shift i z) = s (r.shift l z) → i = l) := by
    apply nearFin d
    intro i
    apply nearFin d
    intro l
    by_cases e : i = l
    · exact (neighborhood d).mono fun _ _ _ => e
    have nz : s (r.shift i x)-s (r.shift l x) ≠ 0 :=
      fun h => e (r.separate hx (show s (r.shift i x) = s (r.shift l x) by grind))
    exact ((Addition.diff d (f i).2 (f l).2).nonzero nz).mono fun z b u =>
      (b (show s (r.shift i z)-s (r.shift l z) = 0 by grind)).elim
  refine ⟨j,(m.both t).mono ?_⟩
  intro z h
  constructor
  · intro u e
    obtain ⟨i,rfl⟩ := r.all z u e
    exact h.1 i
  intro u v e g eq
  obtain ⟨i,rfl⟩ := r.all z u e
  obtain ⟨l,rfl⟩ := r.all z v g
  rw [h.2 i l eq]

#print axioms Region
#print axioms onChart
#print axioms nearAll
#print axioms nearFin
#print axioms Sheets.separate
#print axioms regionOpen
end
end ThetaSections
