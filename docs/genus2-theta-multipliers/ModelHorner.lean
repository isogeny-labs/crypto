import ModelQuotient

/-! A degree bound with a specified coefficient in the top slot.
    That coefficient may vanish. No uniqueness of coefficients as
    functions on a finite field is assumed. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

inductive Top : Nat → k → (k → k) → Prop
  | constant (c : k) : Top 0 c (fun _ => c)
  | step {n : Nat} {c : k} {f : k → k} (p : Top n c f) (d : k) :
      Top (n+1) c (fun t => f t*t+d)

namespace Top
variable {n m : Nat} {f g : k → k}

theorem change (p : Top n a f) (eq : ∀ t, f t = g t) : Top n a g := funext eq ▸ p

theorem pad (p : Top n a f) : Top (n+1) 0 f := by
  induction p with
  | constant c => exact ((constant 0).step c).change (by intro t; grind)
  | step p d ih => exact ih.step d

theorem raise (p : Top n a f) (lt : n < m) : Top m 0 f := by
  obtain ⟨i,hi⟩ := Nat.exists_eq_add_of_le lt
  rw [hi]
  clear hi
  induction i with
  | zero => exact p.pad
  | succ i ih => exact ih.pad

theorem sum (p : Top n a f) (q : Top n b g) : Top n (a+b) (fun t => f t+g t) := by
  induction p generalizing b g with
  | constant c => cases q; exact constant _
  | step p d ih =>
    cases q with
    | step q e => exact ((ih q).step (d+e)).change (by intro t; grind)

theorem scale (c : k) (p : Top n a f) : Top n (c*a) (fun t => c*f t) := by
  induction p with
  | constant d => exact constant _
  | step p d ih => exact (ih.step (c*d)).change (by intro t; grind)

theorem sub (p : Top n a f) (q : Top n b g) : Top n (a-b) (fun t => f t-g t) := by
  rw [show a-b = a+(-1)*b by grind]
  exact (p.sum (q.scale (-1))).change (by intro t; grind)

theorem lower (p : Top n a f) (q : Top m b g) (e : m < n) :
    Top n a (fun t => f t+g t) := by
  have v := p.sum (q.raise e)
  rw [AddCommMonoid.add_zero] at v
  exact v

theorem minus (p : Top n a f) (q : Top m b g) (e : m < n) :
    Top n a (fun t => f t-g t) :=
  (p.lower (q.scale (-1)) e).change (by intro t; grind)

theorem times (p : Top n a f) (q : Top m b g) :
    Top (n+m) (a*b) (fun t => f t*g t) := by
  induction p with
  | constant d => rw [Nat.zero_add]; exact q.scale d
  | step p d ih =>
    rw [Nat.succ_add]
    exact ((ih.step 0).lower (q.scale d) (by omega)).change (by intro t; grind)

theorem variableX : Top 1 (1:k) (fun t => t) :=
  ((constant 1).step 0).change (by intro t; grind)

theorem divide (p : Top (n+1) a f) (u : k) :
    ∃ g, Top n a g ∧ ∀ t, f t-f u = (t-u)*g t := by
  induction n generalizing f with
  | zero =>
    cases p with
    | step p d =>
      cases p
      exact ⟨_,constant a,by intro t; grind⟩
  | succ n ih =>
    cases p with
    | step p d =>
      obtain ⟨g,q,eq⟩ := ih p
      refine ⟨_,p.lower (q.scale u) (by omega),fun t => ?_⟩
      have := eq t
      grind

theorem roots (p : Top n a f) (nz : a ≠ 0) :
    ∃ i : {t : k // f t = 0} → Fin n, Function.Injective i := by
  classical
  induction n generalizing f with
  | zero =>
    cases p
    exact ⟨fun t => (nz t.property).elim,fun t => (nz t.property).elim⟩
  | succ n ih =>
    by_cases root : ∃ u, f u = 0
    · obtain ⟨u,hu⟩ := root
      obtain ⟨g,q,hg⟩ := p.divide u
      obtain ⟨i,inj⟩ := ih q
      let rest (t : {t : k // f t = 0}) (h : t.val ≠ u) : {t : k // g t = 0} :=
        ⟨t.val,by
          have e := hg t.val
          rw [t.property,hu] at e
          exact (Field.of_mul_eq_zero (show (t.val-u)*g t.val = 0 by grind)).resolve_left (by grind)⟩
      refine ⟨fun t => if e : t.val = u then 0 else (i (rest t e)).succ,?_⟩
      intro x y e
      dsimp only at e
      split at e <;> split at e
      · exact Subtype.ext (by grind)
      · exact (Fin.succ_ne_zero _ e.symm).elim
      · exact (Fin.succ_ne_zero _ e).elim
      · have d := congrArg Subtype.val (inj (Fin.succ_inj.mp e))
        exact Subtype.ext d
    exact ⟨fun _ => 0,fun t => (root ⟨t.val,t.property⟩).elim⟩

theorem list (p : Top n a f) :
    ∃ cs : List k, cs.length = n ∧ ∀ t, f t = cs.foldl (fun v c => v*t+c) a := by
  induction p with
  | constant c => exact ⟨[],rfl,fun _ => rfl⟩
  | step p d ih =>
    obtain ⟨cs,l,e⟩ := ih
    exact ⟨cs++[d],by simp [l],by intro t; simp [List.foldl_append,e]⟩

end Top

def Closed (k : Type) [Field k] : Prop :=
  ∀ (a : k) (cs : List k), a ≠ 0 → cs ≠ [] →
    ∃ t, cs.foldl (fun v c => v*t+c) a = 0

theorem Closed.root {n : Nat} {f : k → k} (H : Closed k)
    (p : Top n a f) (pos : 0 < n) (nz : a ≠ 0) : ∃ t, f t = 0 := by
  obtain ⟨cs,l,e⟩ := p.list
  obtain ⟨t,h⟩ := H a cs nz (by intro bad; rw [bad] at l; simp at l; omega)
  exact ⟨t,(e t).trans h⟩

theorem Closed.square (H : Closed k) (a : k) : ∃ t, t*t = a := by
  obtain ⟨t,e⟩ := H 1 [0,-a] (Ne.symm Field.zero_ne_one) (by simp)
  change (1*t+0)*t + -a = 0 at e
  exact ⟨t,by grind⟩

#print axioms Top.change
#print axioms Top.pad
#print axioms Top.raise
#print axioms Top.sum
#print axioms Top.scale
#print axioms Top.sub
#print axioms Top.lower
#print axioms Top.minus
#print axioms Top.times
#print axioms Top.variableX
#print axioms Top.divide
#print axioms Top.roots
#print axioms Top.list
#print axioms Closed.root
#print axioms Closed.square
end
end ThetaWitness.OrdinaryModel.Cubic
