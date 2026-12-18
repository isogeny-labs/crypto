import FrameInterpolate

/-! A single interpolation operator for fixed and moving evaluation points. -/
namespace ThetaSections
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k : Type} [Field k] {n : Nat}

def solveNodes : {m : Nat} → (Fin (m+1) → k) → (Fin (m+1) → k) → k × (Fin m → k)
  | 0, _, g => (g 0, fun i => Fin.elim0 i)
  | _+1, f, g =>
    let r := solveNodes (fun i => f i.succ)
      (fun i => (g i.succ-g 0)*(f i.succ-f 0)⁻¹)
    (g 0-f 0*r.1, fun i => push r.1 r.2 i - f 0*pad r.2 i)

theorem interpolate (f : Fin (n+1) → k) (inj : Function.Injective f) (g : Fin (n+1) → k) :
    ∀ i, value (solveNodes f g).1 (solveNodes f g).2 (f i) = g i := by
  induction n with
  | zero =>
    intro i
    have e : i = 0 := by omega
    simp [e,solveNodes,value,lin,AddCommMonoid.add_zero]
  | succ n ih =>
    let r := fun i : Fin (n+1) => f i.succ
    let h := fun i : Fin (n+1) => (g i.succ-g 0)*(r i-f 0)⁻¹
    have q := ih r (fun _ _ e => Fin.succ_inj.mp (inj e)) h
    intro i
    rw [solveNodes,restore]
    refine Fin.cases ?_ (fun t => ?_) i
    · simp only [AddCommGroup.sub_self,Semiring.zero_mul,AddCommMonoid.add_zero]
    have ne : r t-f 0 ≠ 0 := fun e => Fin.succ_ne_zero t (inj (show f t.succ = f 0 from
      show r t = f 0 by grind))
    have iv := Field.mul_inv_cancel ne
    change g 0+(r t-f 0)*value (solveNodes r h).1 (solveNodes r h).2 (r t) = g t.succ
    rw [q]
    unfold h
    grind

open Atlas
variable {X I : Type} {S : Patch k X I} {o : X}
  {a : X → k} {c : X → Fin n → k}

theorem pushReg (p : Frac S o a) (q : ∀ i, Frac S o (fun w => c w i)) :
    ∀ i, Frac S o (fun w => push (a w) (c w) i) := by
  intro i
  exact Fin.cases p (fun j => q j) i

theorem padReg (d : S.dom o) (q : ∀ i, Frac S o (fun w => c w i)) :
    ∀ i, Frac S o (fun w => pad (c w) i) := by
  induction n with
  | zero => exact fun _ => (Atlas.Poly.const 0).frac d
  | succ n ih =>
    simp only [pad]
    exact pushReg (q 0) (ih (c:=fun w i => c w i.succ) (fun i => q i.succ))

theorem solveReg (d : S.dom o) (f g : X → Fin (n+1) → k)
    (inj : Function.Injective (f o)) (p : ∀ i, Frac S o (fun w => f w i))
    (q : ∀ i, Frac S o (fun w => g w i)) :
    Frac S o (fun w => (solveNodes (f w) (g w)).1) ∧
    ∀ i, Frac S o (fun w => (solveNodes (f w) (g w)).2 i) := by
  induction n with
  | zero => exact ⟨q 0,fun i => Fin.elim0 i⟩
  | succ n ih =>
    let F := fun w (i : Fin (n+1)) => f w i.succ
    let G := fun w (i : Fin (n+1)) => (g w i.succ-g w 0)*(f w i.succ-f w 0)⁻¹
    have t (i : Fin (n+1)) : Frac S o (fun w => G w i) := by
      have ne : f o i.succ-f o 0 ≠ 0 :=
        fun e => Fin.succ_ne_zero i (inj (by grind))
      exact (Addition.diff d (q i.succ) (q 0)).mul ((Addition.diff d (p i.succ) (p 0)).inv ne)
    obtain ⟨l,r⟩ := ih F G (fun _ _ e => Fin.succ_inj.mp (inj e)) (fun i => p i.succ) t
    simp only [solveNodes]
    exact ⟨Addition.diff d (q 0) ((p 0).mul l),
      fun i => Addition.diff d (pushReg l r i) ((p 0).mul (padReg d r i))⟩

#print axioms solveNodes
#print axioms interpolate
#print axioms pushReg
#print axioms padReg
#print axioms solveReg
end
end ThetaSections
