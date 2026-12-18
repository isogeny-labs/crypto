import AddComplete

/-! Addition on the actual four factors. Use relative Frobenius only in
    the forward direction to read the conjugate point. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic Cubic.Addition ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] (h : FieldData k)
variable {X I : Type} {S : Atlas.Patch k X I} {o : X} {f : X → Axes (Points h)}
  {i : Bool × Bool}

theorem readPair (r : Atlas.LocalMap S o (patches h i) f) :
    Good S o (fun w => (f w).x) ∧ Good S o (fun w => across h (f w).y) :=
  ⟨⟨i.1,r.source,r.dom.mono fun _ b => b.1,fun l => r.coord (false,l)⟩,
   ⟨i.2,r.source,r.dom.mono fun _ b => b.2,fun l => r.coord (true,l)⟩⟩

theorem writePair (p : Good S o (fun w => (f w).x))
    (q : Good S o (fun w => across h (f w).y)) (d : (patches h i).dom (f o)) :
    Atlas.LocalMap S o (patches h i) f := by
  have x := p.atPatch d.1
  have y := q.atPatch d.2
  refine ⟨x.src,x.dom.both y.dom,?_⟩
  rintro ⟨_ | _,l⟩
  · exact x.coords l
  exact y.coords l

variable [IsCharP k FrobField.primeSize] (H : Closed k)
include H

theorem addReg : Regular (four h) (productSpace h) (fun z => z.1 + z.2) := by
  apply Atlas.certify
  intro z i d
  obtain ⟨j,l⟩ := ((compatible h).prodSpace (compatible h)).cover z
  obtain ⟨x,y⟩ := readPair h (i:=j.1) (Atlas.fst l)
  obtain ⟨u,v⟩ := readPair h (i:=j.2) (Atlas.snd l)
  have a := data h
  have b := relativeData rfl rfl H a
  have p := everywhere a H x u
  have q := everywhere b H y v
  refine ⟨j,writePair h (f:=fun w : Axes (Points h) × Axes (Points h) => w.1 + w.2) p ?_ d⟩
  change Good _ z (fun w => across h (plus a w.1.y w.2.y))
  simp only [across,relativeAdd rfl rfl a b]
  exact q

def actualSquare : Square (productSpace h) := chartSquare h (addReg h H)

#print axioms readPair
#print axioms writePair
#print axioms addReg
#print axioms actualSquare
end
end ThetaWitness.OrdinaryModel.Example.Geometric
