import ScalarForms

/-! Reduction along one finite axis over an open target. -/
namespace ThetaSections.Descent
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k X I : Type} [Field k] {C : Atlas.Patch k X I}
  {n m : Nat} {a b d : X → k} {f g : X → k → k}
variable {q : X → X} {G : X → Prop} {u F L R : X → k}

structure Stage (C : Atlas.Patch k X I) (q : X → X) (G : X → Prop) (u : X → k)
    (n : Nat) : Prop where
  relation : ∃ p, Form C (n+1) (fun _ => 1) p ∧ ∀ z, G (q z) → p (q z) (u z) = 0
  points : ∀ y, G y → ∃ l : Fin (n+1) → X, (∀ i, q (l i) = y) ∧ Function.Injective (u ∘ l)
  source : ∀ z, G (q z) → C.dom z

variable (s : Stage C q G u n)

def Reduced (_ : Stage C q G u n) (F : X → k) :=
  ∃ a f, Form C n a f ∧ ∀ z, G (q z) → F z = f (q z) (u z)

theorem Form.up (p : Form C m a f) (l : m ≤ n) : ∃ b, Form C n b f := by
  obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le l
  clear l
  induction d with
  | zero => exact ⟨a,p⟩
  | succ _ ih =>
    obtain ⟨b,g⟩ := ih
    exact ⟨_,g.pad⟩

theorem pull (p : Atlas.Poly C F) : Reduced s (F ∘ q) := by
  obtain ⟨b,e⟩ := (Form.constant p).up (Nat.zero_le n)
  exact ⟨b,_,e,fun _ _ => rfl⟩

theorem literal (t : k) : Reduced s (fun _ => t) :=
  pull s (.const t)

variable {s}

theorem Reduced.agree (p : Reduced s F) (h : ∀ z, G (q z) → F z = L z) : Reduced s L := by
  obtain ⟨a,f,w,e⟩ := p
  exact ⟨a,f,w,fun z d => (h z d).symm.trans (e z d)⟩

theorem Reduced.add (p : Reduced s F) (r : Reduced s L) :
    Reduced s (fun z => F z+L z) := by
  obtain ⟨a,f,w,e⟩ := p
  obtain ⟨b,g,v,l⟩ := r
  exact ⟨_,_,w.sum v,fun z d => by dsimp only; rw [e z d,l z d]⟩

theorem Reduced.scale (p : Reduced s F) (h : Atlas.Poly C L) :
    Reduced s (fun z => L (q z)*F z) := by
  obtain ⟨a,f,w,e⟩ := p
  exact ⟨_,_,w.scale h,fun z d => by dsimp only; rw [e z d]⟩

theorem Reduced.next (p : Reduced s F) : Reduced s (fun z => F z*u z) := by
  obtain ⟨a,f,w,e⟩ := p
  obtain ⟨r,l,h⟩ := s.relation
  have neg := (Atlas.Poly.const (c:=C) (-1)).mul w.lead
  have sum := (w.step (.const 0)).sum (l.scale neg)
  obtain ⟨b,t⟩ := sum.drop (by intro y; grind)
  refine ⟨b,_,t,fun z d => ?_⟩
  dsimp only
  rw [h z d,e z d]; grind

theorem Reduced.byForm (p : Reduced s F) (l : Form C m a f) :
    Reduced s (fun z => f (q z) (u z)*F z) := by
  induction l with
  | constant e => exact p.scale e
  | step _ e ih =>
    exact (ih.next.add (p.scale e)).agree fun _ _ => by grind

theorem Reduced.mul (p : Reduced s F) (r : Reduced s L) :
    Reduced s (fun z => F z*L z) := by
  obtain ⟨a,f,w,e⟩ := p
  exact (r.byForm w).agree fun z d => by rw [e z d]

theorem Reduced.sub (p : Reduced s F) (r : Reduced s L) :
    Reduced s (fun z => F z-L z) :=
  (p.add (r.scale (.const (-1)))).agree fun _ _ => by grind

theorem Reduced.top {c : k} {r : k → k} (p : Top m c r) :
    Reduced s (fun z => r (u z)) := by
  exact ((literal s 1).byForm (Form.lift p)).agree fun _ _ => Semiring.mul_one _

#print axioms Form.up
#print axioms pull
#print axioms literal
#print axioms Reduced.agree
#print axioms Reduced.add
#print axioms Reduced.scale
#print axioms Reduced.next
#print axioms Reduced.byForm
#print axioms Reduced.mul
#print axioms Reduced.sub
#print axioms Reduced.top
end
end ThetaSections.Descent
