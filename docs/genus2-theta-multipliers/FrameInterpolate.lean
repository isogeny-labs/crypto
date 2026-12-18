import FramePowers

/-! Interpolation by removing the first node and restoring its value. -/
namespace ThetaSections
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k : Type} [Field k] {n : Nat}

theorem linCombine (s : k) (c d v : Fin n → k) :
    lin (fun i => c i - s*d i) v = lin c v - s*lin d v := by
  induction n with
  | zero => simp [lin]; grind
  | succ n ih => rw [lin,lin,lin,ih]; grind

def push (a : k) (c : Fin n → k) : Fin (n+1) → k := fun i => Fin.cases a c i

def pad : {m : Nat} → (Fin m → k) → Fin (m+1) → k
  | 0,_ => fun _ => 0
  | _+1,v => push (v 0) (pad (fun i => v i.succ))

theorem raiseValue (a : k) (c : Fin n → k) :
    ∀ x, lin (push a c) (powers (n+1) x) = x * value a c x := by
  let p : Fin (n+1) → k := fun i => Fin.cases a c i
  have l : p 0 = a := rfl
  have r : (fun i : Fin n => p i.succ) = c := by funext i; simp [p]
  intro x
  change lin p (powers _ x) = _
  have eq := horner (0:k) p x
  rw [l,r] at eq
  unfold value at *
  grind

theorem extendValue (a : k) (c : Fin n → k) :
    ∀ x, value a (pad c) x = value a c x := by
  induction n generalizing a with
  | zero =>
    intro x; simp [pad,value,lin,Semiring.zero_mul,AddCommMonoid.add_zero]
  | succ n ih =>
    intro x
    rw [pad,horner,horner a c]
    simpa [push] using congrArg (fun t => t*x+a) (ih (c 0) (fun i => c i.succ) x)

theorem restore (a b s : k) (c : Fin n → k) (x : k) :
    value (b-s*a) (fun i => push a c i - s*pad c i) x = b+(x-s)*value a c x := by
  have e := extendValue a c x
  have t := raiseValue a c x
  unfold value at *
  rw [linCombine]
  grind

#print axioms linCombine
#print axioms push
#print axioms pad
#print axioms raiseValue
#print axioms extendValue
#print axioms restore
end
end ThetaSections
