import FrameCenter

/-! A power basis on a finite fiber. The degree bound is symbolic. -/
namespace ThetaSections
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k : Type} [Field k] {n : Nat}

def powers (n : Nat) (x : k) (i : Fin n) := x^(i.val+1)

def value (a : k) (c : Fin n → k) (x : k) := a + lin c (powers n x)


theorem linRight (c v : Fin n → k) (x : k) :
    lin c (fun i => v i*x) = lin c v*x := by
  induction n with
  | zero => simp [lin,Semiring.zero_mul]
  | succ n ih => rw [lin,lin,ih]; grind

theorem horner (a : k) (c : Fin (n+1) → k) (x : k) :
    value a c x = value (c 0) (fun i => c i.succ) x * x + a := by
  have e : (fun i : Fin n => powers (n+1) x i.succ) = fun i => powers n x i * x :=
    funext fun i => Semiring.pow_succ _ _
  unfold value
  rw [lin,e,linRight]
  have h : powers (n+1) x 0 = x := by simp [powers,Semiring.pow_one]
  rw [h]; grind

theorem detectable (a b : k) (c d : Fin n → k) (ne : ¬ (a=b ∧ c=d)) :
    ∃ m t, m ≤ n ∧ t ≠ 0 ∧ Top m t (fun x => value a c x - value b d x) := by
  induction n generalizing a b with
  | zero =>
    have h : c = d := funext fun i => Fin.elim0 i
    exact ⟨0,a-b,by decide,by grind,(Top.constant _).change (by intro t; simp [value,lin,AddCommMonoid.add_zero])⟩
  | succ n ih =>
    by_cases e : c = d
    · subst d
      exact ⟨0,a-b,by omega,by grind,(Top.constant _).change (by intro t; unfold value; grind)⟩
    have diff : ¬ (c 0 = d 0 ∧ (fun i : Fin n => c i.succ) = (fun i => d i.succ)) := by
      rintro ⟨p,q⟩
      exact e (funext fun i => Fin.cases p (fun j => congrFun q j) i)
    obtain ⟨m,t,l,u,p⟩ := ih _ _ _ _ diff
    refine ⟨m+1,t,by omega,u,(p.step (a-b)).change ?_⟩
    intro x
    rw [horner a,horner b]
    grind

theorem powerUnique (f : Fin (n+1) → k) (inj : Function.Injective f)
    (a b : k) (c d : Fin n → k) (eq : ∀ i, value a c (f i) = value b d (f i)) :
    a=b ∧ c=d := by
  apply Classical.byContradiction
  intro ne
  obtain ⟨m,t,l,u,p⟩ := detectable a b c d ne
  obtain ⟨code,h⟩ := p.roots u
  let index (i : Fin (n+1)) := code ⟨f i,by rw [eq]; grind⟩
  let g (i : Fin (n+1)) : Fin (n+1) := ⟨(index i).val,by have := (index i).isLt; omega⟩
  have unique : Function.Injective g := by
    intro i j e
    have k : index i = index j := Fin.ext (congrArg (fun t : Fin (n+1) => t.val) e)
    exact inj (congrArg Subtype.val (h k))
  obtain ⟨i,hi⟩ := ThetaCover.Diagram.fills _ unique (Fin.last n)
  have e : (index i).val = n := congrArg Fin.val hi
  have := (index i).isLt
  omega

#print axioms powers
#print axioms value
#print axioms linRight
#print axioms horner
#print axioms detectable
#print axioms powerUnique
end
end ThetaSections
