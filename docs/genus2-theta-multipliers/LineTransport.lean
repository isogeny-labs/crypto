import LineChange

/-! Compare pullbacks using the translated classes of the newly
    constructed line. The comparison detects the partner uniquely. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (times back backTimes backComp)
variable {L M N : SurfacePic h} {u v w : Axes (Points h) → Axes (Points h)}

variable (r : Conjugates (exchange (phi h)))

def relativeTo (L : SurfacePic h) (u w : Axes (Points h) → Axes (Points h)) :=
  ∃ m : Regular (productSpace h) (productSpace h) u, ∀ z,
    times (back (localMap h m) (back (localMap h (plusFixed h H z)) L)) L =
    times (back (localMap h (plusFixed h H (w z))) L) (back (localMap h m) L)

theorem transportIff (l : Induces h H L r.H) (m : Matches h H u v) :
    relativeTo h H L u w ↔ ∀ z, v (r.H z) = r.H (w z) := by
  constructor
  · rintro ⟨d,p⟩ z
    have e := p z
    rw [l z,l (w z),backTimes,(matchesIff h H d).mp m,Line.assoc,Line.assoc,
      Line.flip L] at e
    exact polarInj h H (Line.cancel _ _ _ e)
  intro p
  refine ⟨m.choose,fun z => ?_⟩
  rw [l z,l (w z),backTimes,(matchesIff h H m.choose).mp m,p z,Line.assoc,Line.assoc,
    Line.flip L]

theorem partner (l : Induces h H L r.H) (m : Matches h H u v) :
    relativeTo h H L u w ↔ w = r.Hinv ∘ v ∘ r.H := by
  rw [transportIff h H r l m]
  constructor
  · intro e
    funext z
    simp only [Function.comp_apply,e,(r.changeInverse _).2]
  rintro rfl z
  exact (r.changeInverse _).1.symm

theorem changedInj (l : Induces h H L r.H) :
    Function.Injective (fun z => back (localMap h (plusFixed h H z)) L) := by
  intro x y e
  change back (localMap h (plusFixed h H x)) L = back (localMap h (plusFixed h H y)) L at e
  rw [l x,l y] at e
  have d := congrArg r.Hinv (polarInj h H (Line.cancel _ _ _ e))
  rwa [(r.changeInverse _).2,(r.changeInverse _).2] at d

theorem changedImage (l : Induces h H L r.H) (M : SurfacePic h) :
    (∃ z, back (localMap h (plusFixed h H z)) L = times M L) ↔ ∃ d, external h H d = M := by
  rw [← polarImage h H]
  constructor
  · rintro ⟨z,e⟩
    rw [l z] at e
    exact ⟨r.H z,Line.cancel _ _ _ e⟩
  rintro ⟨z,rfl⟩
  exact ⟨r.Hinv z,by rw [l _,(r.changeInverse _).1]⟩

#print axioms transportIff
#print axioms partner
#print axioms changedInj
#print axioms changedImage
end
end ThetaWitness.OrdinaryModel.Example.Geometric
