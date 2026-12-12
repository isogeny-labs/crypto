import Std
namespace RelationCost
variable {E : Type}

def tally (es : List E) (f : E → Nat) := (es.map f).sum

theorem tally_congr (es : List E) (f g : E → Nat)
    (eq : ∀ x ∈ es, f x = g x) : tally es f = tally es g := by
  unfold tally
  rw [List.map_congr_left eq]

theorem tally_add (es : List E) (f g : E → Nat) :
    tally es (fun e => f e + g e) = tally es f + tally es g := by
  induction es with
  | nil => simp [tally]
  | cons e es ih =>
    simp [tally] at *
    omega

theorem tally_perm {xs ys : List E} (f : E → Nat) (h : xs.Perm ys) :
    tally xs f = tally ys f := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [tally] at *; omega
  | swap => simp [tally]; omega
  | trans _ _ ih ij => exact ih.trans ij

-- Sum over all words including repeats, newest letter at the head.
def words (es : List E) : Nat → (List E → Nat) → Nat
  | 0, f => f []
  | n+1, f => tally es (fun x => words es n (fun h => f (x::h)))

theorem add (es : List E) (n : Nat) (f g : List E → Nat) :
    words es n (fun h => f h + g h) = words es n f + words es n g := by
  induction n generalizing f g with
  | zero => rfl
  | succ n ih =>
    rw [words, words, words, ← tally_add]
    apply tally_congr
    intro x _
    exact ih (fun h => f (x::h)) (fun h => g (x::h))

theorem invariant (es : List E) (n : Nat) (σ : E → E)
    (perm : (es.map σ).Perm es) (f : List E → Nat) :
    words es n (fun h => f (h.map σ)) = words es n f := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih =>
    rw [words, words, ← tally_perm (fun x => words es n (fun h => f (x::h))) perm]
    simp only [tally, List.map_map, Function.comp_def, List.map_cons]
    congr 1
    apply List.map_congr_left
    intro x _
    exact ih (fun h => f (σ x :: h))

def waited (gap : List E → E → Nat) (t : E) : List E → Nat
  | [] => 0
  | _::h => waited gap t h + gap h t

-- The symmetry moves any proposed next pair to the fixed target.
theorem balance (es : List E) (gap : List E → E → Nat) (t : E)
    (symm : ∀ e ∈ es, ∃ σ : E → E, (es.map σ).Perm es ∧
      ∀ h : List E, gap h e = gap (h.map σ) t)
    (rank : List E → Nat) (base : rank [] = 0)
    (step : ∀ e ∈ es, ∀ h, rank (e::h) = rank h + gap h e) (n : Nat) :
    words es n rank = words es n (waited gap t) := by
  induction n with
  | zero => exact base
  | succ n ih =>
    rw [words, words]
    apply tally_congr
    intro e he
    obtain ⟨σ,perm,action⟩ := symm e he
    have eq : (fun h => rank (e::h)) =
        (fun h => rank h + gap (h.map σ) t) := by
      funext h
      rw [step e he, action]
    rw [eq]
    change words es n (fun h => rank h + gap (h.map σ) t) =
      words es n (fun h => waited gap t h + gap h t)
    rw [add, add, ih, invariant es n σ perm (fun h => gap h t)]

open Lean.Grind
variable {V K : Type} [Field K]

inductive Path (A : V → V → Prop) : V → V → Prop
  | stay (x) : Path A x x
  | edge {x y} : A x y → Path A x y
  | rev {x y} : Path A x y → Path A y x
  | join {x y z} : Path A x y → Path A y z → Path A x z

-- Incidence rows act on arbitrary column tests.
def row (x y : V) (p : V → K) := p x - p y

inductive Span (A : V → V → Prop) : ((V → K) → K) → Prop
  | zero : Span A (fun _ => 0)
  | edge {x y} : A x y → Span A (row x y)
  | scale (a : K) {f} : Span A f → Span A (fun p => a * f p)
  | plus {f g} : Span A f → Span A g → Span A (fun p => f p + g p)

theorem certificate (A : V → V → Prop) (s t : V) :
    Span A (row (K := K) s t) ↔ Path A s t := by
  constructor
  · intro cert
    classical
    let p : V → K := fun x => if Path A s x then 1 else 0
    have vanish : ∀ f : (V → K) → K, Span A f → f p = 0 := by
      intro f hf
      induction hf with
      | zero => rfl
      | @edge x y edge =>
        have eq : Path A s x ↔ Path A s y :=
          ⟨fun h => h.join (.edge edge), fun h => h.join (.rev (.edge edge))⟩
        simp only [row, p, eq]
        grind
      | scale a _ ih => simp only [ih]; grind
      | plus _ _ ih ij => simp only [ih, ij]; grind
    have v := vanish _ cert
    apply Classical.byContradiction
    intro h
    simp only [row, p, Path.stay, h, ite_true, ite_false] at v
    grind
  · intro path
    induction path with
    | stay x =>
      have eq : row (K := K) x x = (fun _ => 0) := by
        funext p; unfold row; grind
      rw [eq]
      exact .zero
    | edge h => exact .edge h
    | @rev x y _ ih =>
      have eq : row (K := K) y x = (fun p => -1 * row x y p) := by
        funext p; unfold row; grind
      rw [eq]
      exact .scale _ ih
    | @join x y z _ _ ih ij =>
      have eq : row (K := K) x z = (fun p => row x y p + row y z p) := by
        funext p; unfold row; grind
      rw [eq]
      exact .plus ih ij

end RelationCost
#print axioms RelationCost.certificate
#print axioms RelationCost.balance
