import FrameProduct

/-! Horner expressions whose coefficients are polynomial on a fixed chart.
    The leading coefficient may vanish on part or all of the chart. -/
namespace ThetaSections.Descent
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k X I : Type} [Field k] {C : Atlas.Patch k X I}
  {n m : Nat} {a b d : X → k} {f g : X → k → k}

inductive Form (C : Atlas.Patch k X I) : Nat → (X → k) → (X → k → k) → Prop
  | constant {a : X → k} : Atlas.Poly C a → Form C 0 a (fun y _ => a y)
  | step {n : Nat} {a : X → k} {f : X → k → k} {b : X → k} : Form C n a f → Atlas.Poly C b →
      Form C (n+1) a (fun y t => f y t*t+b y)

theorem Form.change (p : Form C n a f) (h : ∀ y t, f y t = g y t) : Form C n a g :=
  (funext fun y => funext (h y)) ▸ p

theorem Form.lead (p : Form C n a f) : Atlas.Poly C a := by
  induction p with
  | constant e => exact e
  | step _ _ ih => exact ih

theorem Form.specialize (p : Form C n a f) (x : k) :
    Atlas.Poly C (fun y => f y x) := by
  induction p with
  | constant e => exact e
  | step _ d ih => exact (ih.mul (.const x)).add d

theorem Form.atPoint (p : Form C n a f) (y : X) : Top n (a y) (f y) := by
  induction p with
  | constant _ => exact Top.constant _
  | step _ _ ih => exact ih.step _

theorem Form.sum (p : Form C n a f) (q : Form C n b g) :
    Form C n (fun y => a y+b y) (fun y t => f y t+g y t) := by
  induction p generalizing b g with
  | constant l =>
    cases q with
    | constant r => exact .constant (l.add r)
  | step _ l ih =>
    cases q with
    | step w r => exact ((ih w).step (l.add r)).change (by intro y t; grind)

theorem Form.scale (p : Form C n a f) (q : Atlas.Poly C b) :
    Form C n (fun y => b y*a y) (fun y t => b y*f y t) := by
  induction p with
  | constant e => exact .constant (q.mul e)
  | step _ d ih => exact (ih.step (q.mul d)).change (by intro y t; grind)

theorem Form.pad (p : Form C n a f) : Form C (n+1) (fun _ => 0) f := by
  induction p with
  | constant e =>
    exact ((Form.constant (Atlas.Poly.const 0)).step e).change (by intro y t; grind)
  | step _ d ih => exact ih.step d

theorem Form.drop (p : Form C (n+1) a f) (zero : ∀ y, a y = 0) :
    ∃ b, Form C n b f := by
  induction n generalizing f with
  | zero =>
    cases p with
    | step w d =>
      cases w
      exact ⟨_,(Form.constant d).change (by intro y t; have := zero y; grind)⟩
  | succ n ih =>
    cases p with
    | step w d =>
      obtain ⟨b,u⟩ := ih w
      exact ⟨b,u.step d⟩

theorem Form.lift {l : k} {r : k → k} (p : Top n l r) :
    Form C n (fun _ => l) (fun _ => r) := by
  induction p with
  | constant c => exact .constant (.const c)
  | step _ c ih => exact ih.step (.const c)

theorem vanishes {c : k} {r : k → k} (p : Top n c r) (l : Fin (n+1) → k)
    (inj : Function.Injective l) (e : ∀ i, r (l i) = 0) : ∀ t, r t = 0 := by
  induction n generalizing c r with
  | zero => cases p; exact fun _ => e 0
  | succ n ih =>
    have zero : c = 0 := by
      apply Classical.byContradiction
      intro nz
      obtain ⟨a,i⟩ := p.roots nz
      let z := fun j => a ⟨l j,e j⟩
      let g := fun j => (z j).succ
      have u : Function.Injective g :=
        fun _ _ eq => inj (congrArg Subtype.val (i (Fin.succ_inj.mp eq)))
      obtain ⟨j,h⟩ := ThetaCover.Diagram.fills g u 0
      exact (Fin.succ_ne_zero _ h).elim
    subst c
    obtain ⟨b,q⟩ := p.drop
    exact ih q (fun i => l i.succ) (fun _ _ eq => Fin.succ_inj.mp (inj eq))
      (fun i => e i.succ)

#print axioms Form.change
#print axioms Form.lead
#print axioms Form.specialize
#print axioms Form.atPoint
#print axioms Form.sum
#print axioms Form.scale
#print axioms Form.pad
#print axioms Form.drop
#print axioms Form.lift
#print axioms vanishes
end
end ThetaSections.Descent
