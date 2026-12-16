import Init

/-! Pullback of functions on open sets. Functions are extended arbitrarily
    away from their domain. All comparisons of sections are on the open. -/
namespace ThetaSections
open Lean.Grind
variable {k X Y : Type} [Field k]

def lin : {n : Nat} → (Fin n → k) → (Fin n → k) → k
  | 0, _, _ => 0
  | _+1, c, e => c 0 * e 0 + lin (fun i => c i.succ) (fun i => e i.succ)

theorem linZero {n : Nat} (e : Fin n → k) : lin (fun _ => 0) e = 0 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [lin,ih]; grind

def pre (q : X → Y) (U : Y → Prop) : X → Prop := fun x => U (q x)

structure Space (k X : Type) where
  opened : (X → Prop) → Prop
  reg : (X → Prop) → (X → k) → Prop
  glue : ∀ {U f}, opened U →
    (∀ x, U x → ∃ V g, opened V ∧ V x ∧ (∀ z, V z → U z) ∧ reg V g ∧
      (∀ z, V z → f z = g z)) → reg U f

structure Regular (A : Space k X) (B : Space k Y) (f : X → Y) : Prop where
  cont : ∀ U, B.opened U → A.opened (pre f U)
  pull : ∀ U, B.opened U → ∀ g, B.reg U g → A.reg (pre f U) (g ∘ f)

/-- On a trivializing open, the module basis begins with 1. Evaluation
    on each geometric fiber separates the coefficients. -/
structure Frame (A : Space k X) (q : X → X) (V : X → Prop) where
  n : Nat
  tail : X → Fin n → k
  unique : ∀ y, V y → ∀ (a b : k) (u v : Fin n → k),
    (∀ x, q x = y → a + lin u (tail x) = b + lin v (tail x)) → a = b ∧ u = v
  expand : ∀ U, A.opened U → (∀ y, V y → U y) → ∀ g, A.reg (pre q U) g →
    ∃ (a : X → k) (c : X → Fin n → k), A.reg V a ∧
      (∀ i, A.reg V (fun y => c y i)) ∧
      ∀ x, V (q x) → g x = a (q x) + lin (c (q x)) (tail x)

structure FiniteCover (A : Space k X) (q : X → X) : Prop where
  quotient : ∀ U, A.opened (pre q U) → A.opened U
  basis : ∀ U, A.opened U → ∀ y, U y → ∃ V, A.opened V ∧ V y ∧
    (∀ z, V z → U z) ∧ Nonempty (Frame A q V)

namespace FiniteCover
variable {A : Space k X} {B : Space k Y} {q : X → X} (h : FiniteCover A q)
include h

theorem descend {U : X → Prop} (hu : A.opened U) (f : X → k)
    (r : A.reg (pre q U) (f ∘ q)) : A.reg U f := by
  apply A.glue hu
  intro y hy
  obtain ⟨V,hv,vy,sub,⟨b⟩⟩ := h.basis U hu y hy
  obtain ⟨a,c,ha,_,exp⟩ := b.expand U hu sub _ r
  refine ⟨V,a,hv,vy,sub,ha,?_⟩
  intro z hz
  refine (b.unique z hz (f z) (a z) (fun _ => 0) (c z) ?_).1
  intro x hx
  have eq := exp x (hx.symm ▸ hz)
  simp only [Function.comp_apply,hx] at eq
  rw [linZero,eq]
  grind

theorem cancel {f : X → Y} (e : Regular A B (f ∘ q)) : Regular A B f where
  cont U hu := h.quotient (pre f U) (e.cont U hu)
  pull U hu g hg := h.descend (h.quotient (pre f U) (e.cont U hu)) (g ∘ f) (e.pull U hu g hg)

end FiniteCover

structure Frobenius (k : Type) [Field k] where
  act : k → k
  zero : act 0 = 0
  add : ∀ a b, act (a+b) = act a + act b
  mul : ∀ a b, act (a*b) = act a * act b

theorem Frobenius.expand (σ : Frobenius k) {n : Nat} (a b : Fin n → k) :
    σ.act (lin a b) = lin (fun i => σ.act (a i)) (fun i => σ.act (b i)) := by
  induction n with
  | zero => exact σ.zero
  | succ n ih =>
    rw [lin,σ.add,σ.mul,ih]
    rfl

def Stable (π : X → X) (U : X → Prop) := ∀ x, U (π x) ↔ U x

/-- Sections over the ground field on invariant opens. Each geometric
    section is a finite linear combination of independent base sections. -/
structure Model (σ : Frobenius k) (A : Space k X) (π : X → X) where
  onto : Function.Surjective π
  base : (X → Prop) → (X → k) → Prop
  extend : ∀ {U f}, base U f → A.reg U f
  equiv : ∀ {U f}, base U f → ∀ x, U x → f (π x) = σ.act (f x)
  same : ∀ {U f g}, base U f → (∀ x, U x → g x = f x) → base U g
  zero : ∀ U, base U (fun _ => 0)
  add : ∀ {U f g}, base U f → base U g → base U (fun x => f x + g x)
  scale : ∀ {U f a}, σ.act a = a → base U f → base U (fun x => a * f x)
  span : ∀ U, A.opened U → Stable π U → ∀ f, A.reg U f →
    ∃ (n : Nat) (b : X → Fin n → k) (c : Fin n → k),
      (∀ i, base U (fun x => b x i)) ∧
      (∀ a d, (∀ x, U x → lin a (b x) = lin d (b x)) → a = d) ∧
      (∀ x, U x → f x = lin c (b x))

namespace Model
variable {σ : Frobenius k} {A : Space k X} {B : Space k Y}
variable {π : X → X} {ρ : Y → Y}
variable (a : Model σ A π) (b : Model σ B ρ)

theorem combination {U : X → Prop} {n : Nat} (c : Fin n → k) (e : X → Fin n → k)
    (hc : ∀ i, σ.act (c i) = c i) (he : ∀ i, a.base U (fun x => e x i)) :
    a.base U (fun x => lin c (e x)) := by
  induction n with
  | zero => exact a.zero U
  | succ n ih =>
    exact a.add (a.scale (hc 0) (he 0)) (ih (fun i => c i.succ)
      (fun x i => e x i.succ) (fun i => hc i.succ) (fun i => he i.succ))

theorem fixed {U : X → Prop} (hu : A.opened U) (stable : Stable π U)
    {f : X → k} (hf : A.reg U f) (eq : ∀ x, U x → f (π x) = σ.act (f x)) :
    a.base U f := by
  obtain ⟨n,e,c,he,ind,repr⟩ := a.span U hu stable f hf
  have hc : c = (fun i => σ.act (c i)) := by
    apply ind
    intro y hy
    obtain ⟨x,rfl⟩ := a.onto y
    have hx := (stable x).mp hy
    have h : e (π x) = (fun i => σ.act (e x i)) := funext fun i => a.equiv (he i) x hx
    rw [← repr _ hy,eq x hx,repr _ hx,σ.expand,h]
  exact a.same (a.combination c e (fun i => (congrFun hc i).symm) he) repr

structure Defined (f : X → Y) : Prop where
  cont : ∀ U, B.opened U → Stable ρ U → A.opened (pre f U) ∧ Stable π (pre f U)
  pull : ∀ U, B.opened U → Stable ρ U → ∀ g, b.base U g → a.base (pre f U) (g ∘ f)

theorem descend {f : X → Y} (r : Regular A B f)
    (eq : ∀ x, ρ (f x) = f (π x)) : Defined a b f := by
  have stable : ∀ U, Stable ρ U → Stable π (pre f U) := by
    intro U h x
    unfold pre
    rw [← eq,h]
  constructor
  · exact fun U hu h => ⟨r.cont U hu,stable U h⟩
  · intro U hu h g hg
    apply a.fixed (r.cont U hu) (stable U h) (r.pull U hu g (b.extend hg))
    intro x hx
    simp only [Function.comp_apply,← eq]
    exact b.equiv hg _ hx

end Model

#print axioms linZero
#print axioms FiniteCover.descend
#print axioms FiniteCover.cancel
#print axioms Frobenius.expand
#print axioms Model.combination
#print axioms Model.fixed
#print axioms Model.descend

end ThetaSections
