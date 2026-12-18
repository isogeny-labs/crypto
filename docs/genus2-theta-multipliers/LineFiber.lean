import LineHalves

/-! The regular map F(1+S) is onto with at most four geometric
    kernel points. This bound does not assert separability. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (times back backTimes backComp)
variable {L M N : SurfacePic h} {u v w : Axes (Points h) → Axes (Points h)}

variable (r : Conjugates (exchange (phi h)))

include H in
omit [IsCharP k FrobField.primeSize] in
theorem clearOnto (z : Axes (Points h)) : ∃ w, clearing h r w = z := by
  obtain ⟨x,rfl⟩ := r.onto z
  obtain ⟨u,a⟩ := halves (data h) H x.x
  obtain ⟨v,b⟩ := halves (data h) H x.y
  let y : Axes (Points h) := ⟨u,v⟩
  have d : (2:Int) • y = x := Axes.ext a b
  refine ⟨r.real y - y,?_⟩
  unfold clearing
  apply congrArg (exchange (phi h))
  rw [AddCommGroup.sub_eq_add_neg,r.realAdd,ThetaCover.Diagram.mapNeg r.realAdd,r.realSquare]
  grind

include H in
theorem clearZero (z : Axes (Points h)) (e : clearing h r z = 0) : z + r.real z = 0 := by
  have inj : Function.Injective (exchange (phi h)) := by
    intro x y eq
    exact Axes.ext (congrArg Axes.y eq) ((action h H.perfect).inj (congrArg Axes.x eq))
  exact inj (e.trans (ThetaCover.Diagram.mapZero r.fAdd).symm)

include H in
theorem clearTwo (z : Axes (Points h)) (e : clearing h r z = 0) : (2:Int) • z = 0 := by
  have t := clearZero h H r z e
  have w := congrArg r.real t
  rw [r.realAdd,r.realSquare,ThetaCover.Diagram.mapZero r.realAdd] at w
  grind

theorem clearCap (v : r.V = backExchange h H) :
    ∃ i : {z // clearing h r z = 0} → Fin 4, Function.Injective i := by
  obtain ⟨i,inj⟩ := capTwo (data h)
  let key (z : {z // clearing h r z = 0}) : {x : Points h // (2:Int) • x = 0} :=
    ⟨z.val.x,congrArg Axes.x (clearTwo h H r z.val z.property)⟩
  have eq (z : {z // clearing h r z = 0}) :
      z.val.y + (z.val.x + p • (action h H.perfect).inverse z.val.x) = 0 := by
    have g := clearZero h H r z.val z.property
    rw [Conjugates.real,v] at g
    exact congrArg Axes.y g
  refine ⟨fun z => i (key z),?_⟩
  intro z w e
  have m : z.val.x = w.val.x := congrArg Subtype.val (inj e)
  have a := eq z
  rw [m] at a
  have b := eq w
  exact Subtype.ext (Axes.ext m (by grind))

#print axioms clearOnto
#print axioms clearZero
#print axioms clearTwo
#print axioms clearCap
end
end ThetaWitness.OrdinaryModel.Example.Geometric
