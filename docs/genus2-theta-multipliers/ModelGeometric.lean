import ModelBounds

/-! The explicit factor over algebraically closed constants.
    Division and torsion use only the cubic group, independently of
    the two nonnegative scalar identities. -/
namespace ThetaWitness.OrdinaryModel
open Lean.Grind
noncomputable section

namespace Cubic
variable {k : Type} [Field k]

theorem Top.powerX (n : Nat) : Top n (1:k) (fun t => t^n) := by
  induction n with
  | zero => exact (Top.constant 1).change (by intro t; rw [Semiring.pow_zero])
  | succ n ih =>
    exact (ih.step 0).change (by intro t; rw [Semiring.pow_succ,AddCommMonoid.add_zero])

theorem Closed.powerRoot (H : Closed k) (n : Nat) (pos : 0 < n) (t : k) :
    ∃ u, u^n = t := by
  have p := (Top.powerX n).minus (Top.constant t) pos
  obtain ⟨u,e⟩ := H.root p pos (Ne.symm Field.zero_ne_one)
  exact ⟨u,by grind⟩

theorem Closed.perfect (H : Closed k) (t : k) : ∃ u, u^FrobField.primeSize = t :=
  H.powerRoot _ (by decide) t

def Closed.data [IsCharP k FrobField.primeSize] (H : Closed k) : FieldData k where
  i := (H.square (-1)).choose
  root := (H.square (-1)).choose_spec
  char := (IsCharP.intCast_eq_zero_iff FrobField.primeSize p).mpr (by decide)

end Cubic

theorem pairBound {E : Type} [IntModule E]
    (cap : ∃ i : {x : E // x+x+x = 0} → Fin 9, Function.Injective i) :
    ∃ j : {z : Axes E // z+z+z = 0} → Fin 81, Function.Injective j := by
  obtain ⟨i,inj⟩ := cap
  let first (z : {z : Axes E // z+z+z = 0}) : {x : E // x+x+x = 0} :=
    ⟨z.val.x,congrArg Axes.x z.property⟩
  let second (z : {z : Axes E // z+z+z = 0}) : {x : E // x+x+x = 0} :=
    ⟨z.val.y,congrArg Axes.y z.property⟩
  refine ⟨fun z => ⟨(i (first z)).val+9*(i (second z)).val,by omega⟩,?_⟩
  intro z w eq
  have e := congrArg Fin.val eq
  dsimp only at e
  have f := congrArg Subtype.val (inj (show i (first z) = i (first w) from Fin.ext (by omega)))
  have g := congrArg Subtype.val (inj (show i (second z) = i (second w) from Fin.ext (by omega)))
  exact Subtype.ext (Axes.ext f g)

namespace Example.Geometric
open Realized
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k)
    (H : Cubic.Closed k)

private theorem triple {E : Type} [IntModule E] (x : E) :
    (3:Int) • x = x+x+x := by grind

theorem cap3 : ∃ i : {x : Points h // x+x+x = 0} → Fin 9, Function.Injective i := by
  have nz : (3:k) ≠ 0 := by
    rw [Ne,IsCharP.ofNat_eq_zero_iff FrobField.primeSize 3]
    decide
  obtain ⟨i,inj⟩ := Cubic.capThree (data h) nz
  let lift (x : {x : Points h // x+x+x = 0}) :
      {x : Points h // (3:Int) • x = 0} := ⟨x.val,(triple x.val).trans x.property⟩
  refine ⟨fun x => i (lift x),?_⟩
  intro x y eq
  have e : lift x = lift y := inj eq
  have f := congrArg Subtype.val e
  exact Subtype.ext f

theorem cap7 : ∃ i : {x : Points h // (7:Int) • x = 0} → Fin 49, Function.Injective i :=
  Cubic.capSeven (data h) (by
    rw [Ne,IsCharP.ofNat_eq_zero_iff FrobField.primeSize 7]
    decide)

theorem axesBound :
    ∃ i : {x : Axes (Points h) // x+x+x = 0} → Fin 81, Function.Injective i :=
  pairBound (cap3 h)

theorem imageBound (r : SevenFactor (exchange (phi h))) :
    ∃ i : {x : SevenFactor.Image r // x+x+x = 0} → Fin 81, Function.Injective i :=
  SevenFactor.Image.boundThree r (axesBound h)

include H
omit [IsCharP k FrobField.primeSize] in
theorem thirds (x : Points h) : ∃ y, y+y+y = x := by
  obtain ⟨y,e⟩ := Cubic.divideThree (data h) H x
  exact ⟨y,(triple (E:=Points h) y).symm.trans e⟩

omit [IsCharP k FrobField.primeSize] in
theorem sevenths (x : Points h) : ∃ y, (7:Int) • y = x :=
  Cubic.divideSeven (data h) H x

/-- Label the entire geometric kernel first. Neither shifted identity
    is used here. The coordinate action negates every label. -/
theorem labels :
    ∃ f : Fin 49 → {x : Points h // (7:Int) • x = 0}, Function.Injective f ∧
      (∀ x, ∃ i, f i = x) ∧ ∀ i, phi h (f i).val = -(f i).val := by
  let chart := (lines h).model.axes (show phi h 0 = 0 from rfl)
  obtain ⟨b⟩ := basis chart (signed h (H.square (h.read curve.D)).choose_spec)
    sevenX sevenY independent
  have addP (x y : Axes (Points h)) : Axes.proj (x+y) = Axes.proj x + Axes.proj y :=
    Axes.ext rfl (AddCommMonoid.add_zero _).symm
  have addF (x y : Axes (Points h)) :
      exchange (phi h) (x+y) = exchange (phi h) x + exchange (phi h) y :=
    Axes.ext ((action h H.perfect).add x.y y.y) rfl
  let f (i : Fin 49) : {x : Points h // (7:Int) • x = 0} :=
    ⟨(b.point i).x,congrArg Axes.x (b.killed i)⟩
  have inj : Function.Injective f := by
    intro i j e
    apply b.injective
    rw [← b.inAxis addP i,← b.inAxis addP j]
    exact Axes.ext (congrArg Subtype.val e) rfl
  obtain ⟨code,uniq⟩ := cap7 h
  refine ⟨f,inj,fun x => ?_,fun i => congrArg Axes.x (b.minus addF i)⟩
  have full : Function.Injective (fun i => code (f i)) := fun _ _ e => inj (uniq e)
  obtain ⟨i,hi⟩ := ThetaCover.Diagram.fills _ full (code x)
  exact ⟨i,uniq hi⟩

theorem onSeven (x : Points h) (e : (7:Int) • x = 0) : phi h x = -x := by
  obtain ⟨f,_,onto,anti⟩ := labels h H
  obtain ⟨i,hi⟩ := onto ⟨x,e⟩
  have eq := anti i
  rw [hi] at eq
  exact eq

theorem exchangeFour (z : Axes (Points h)) (e : (7:Int) • z = 0) :
    exchange (phi h) (exchange (phi h) (exchange (phi h) (exchange (phi h) z))) = z := by
  have fixes (x : Points h) (killed : (7:Int) • x = 0) : phi h (phi h x) = x := by
    rw [onSeven h H x killed,ThetaCover.Diagram.mapNeg (action h H.perfect).add,
        onSeven h H x killed,AddCommGroup.neg_neg]
  exact Axes.ext (fixes z.x (congrArg Axes.x e)) (fixes z.y (congrArg Axes.y e))

structure Shifts : Prop where
  first : (action h H.perfect).Shift p
  second : (action h H.perfect).Shift (1-p)

variable (r : Shifts h H)
include r

theorem inputs : Inputs h H.perfect := ⟨r.first,r.second,sevenths h H⟩

theorem trace : ∀ x, phi h x + (action h H.perfect).dual x = (3-2*p) • x :=
  Inputs.trace h H.perfect (H.square (h.read curve.D)).choose_spec (inputs h H r)

theorem both :
    ∃ a : Conjugates (exchange (phi h)), a.P = Axes.proj ∧ a.t = 3 ∧ a.s = -6320350935 ∧
      ∃ u v : Jordan.Seed (exchange (phi h)), u.P = Axes.proj ∧ v.P = Axes.proj ∧ u.x = v.x ∧
        ∀ e w, u.read e w = v.read (-e) (w.2,w.1) :=
  Inputs.both h H.perfect (H.square (h.read curve.D)).choose_spec (inputs h H r)
    (cap7 h) (thirds h H)

theorem product
    {A : ThetaSections.Space k (Axes (Points h))} (S : ThetaSections.Square A)
    (L : ThetaIntersection.Adjoints (OrdinarySites (Axes (Points h))))
    (m : SevenFactor.ProductModel A L)
    {v : Axes (Points h) → Axes (Points h)}
    (frob : L.rel () () (exchange (phi h)) v) (norm : ∀ z, v (exchange (phi h) z) = p • z)
    (projection : L.rel () () Axes.proj Axes.proj) :
    ∃ r : SevenFactor (exchange (phi h)), ∃ yes : r.RationalSeven,
      r.P = Axes.proj ∧ r.V = v ∧ L.rel () () (r.U yes) (r.W yes) ∧
      L.rel () () (r.pair yes).lam (fun x => (3:Int) • x - (r.pair yes).lam x) ∧
      Function.Injective (SevenFactor.Image.a : SevenFactor.Image r → Axes (Points h)) ∧
      ThetaSections.Regular A (SevenFactor.Image.space r S)
        (SevenFactor.Image.sectionMap r yes) := by
  exact Inputs.product h H.perfect (H.square (h.read curve.D)).choose_spec (inputs h H r)
    (cap7 h) S L m frob norm projection

#print axioms Cubic.Top.powerX
#print axioms Cubic.Closed.powerRoot
#print axioms Cubic.Closed.perfect
#print axioms Cubic.Closed.data
#print axioms pairBound
#print axioms cap3
#print axioms cap7
#print axioms axesBound
#print axioms imageBound
#print axioms thirds
#print axioms sevenths
#print axioms labels
#print axioms onSeven
#print axioms exchangeFour
#print axioms inputs
#print axioms trace
#print axioms both
#print axioms product
end Example.Geometric
end
end ThetaWitness.OrdinaryModel
