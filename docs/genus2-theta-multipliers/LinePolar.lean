import LineMove
import LineCancel

/-! Polarization by the sum of the two origin divisors. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (back backComp backTimes atom cls translateOrigin shiftMap)
abbrev SurfacePic (h : FieldData k) := Line.Pic (productAt h)

def originLine : SurfacePic h :=
  Line.times (back (mapX h) (cls (atom H .origin))) (back (mapY h) (cls (atom H .origin)))

def movedLine (z : Axes (Points h)) : SurfacePic h :=
  back (localMap h (plusFixed h H z)) (originLine h H)

def polarized (z : Axes (Points h)) := external h H (paired h z)

theorem moved (z : Axes (Points h)) :
    movedLine h H z = Line.times (polarized h H z) (originLine h H) := by
  let s := localMap h (plusFixed h H z)
  have t := relativeData rfl rfl H (data h)
  have x : back s (back (mapX h) (cls (atom H .origin))) =
      back (mapX h) (back (shiftMap H (data h) z.x) (cls (atom H .origin))) := by
    rw [backComp,backComp]
    exact pullEq (s.comp (mapX h)) ((mapX h).comp (shiftMap H (data h) z.x))
      (fun w => comm (data h) w.x z.x) _
  have y : back s (back (mapY h) (cls (atom H .origin))) =
      back (mapY h) (back (shiftMap H t (across h z.y)) (cls (atom H .origin))) := by
    rw [backComp,backComp]
    refine pullEq (s.comp (mapY h)) ((mapY h).comp (shiftMap H t (across h z.y))) ?_ _
    intro w
    exact (relativeAdd rfl rfl (data h) t w.y z.y).trans (comm t _ _)
  change back s (originLine h H) = _
  rw [originLine,backTimes,x,y,translateOrigin,translateOrigin,backTimes,backTimes,
    Line.interchange]
  rfl

theorem polarInj : Function.Injective (polarized h H) :=
  fun _ _ e => pairedInj h H (externalInj h H e)

theorem polarAdd (x y : Axes (Points h)) :
    polarized h H (x+y) = Line.times (polarized h H x) (polarized h H y) := by
  unfold polarized external
  rw [pairedAdd h H]
  dsimp only
  rw [Line.realizeAdd,Line.realizeAdd,backTimes,backTimes,Line.interchange]

theorem polarImage (L : SurfacePic h) :
    (∃ z, polarized h H z = L) ↔ ∃ d, external h H d = L := by
  refine ⟨fun ⟨z,e⟩ => ⟨paired h z,e⟩,?_⟩
  rintro ⟨d,rfl⟩
  obtain ⟨z,t⟩ := pairedOnto h H d
  exact ⟨z,congrArg (external h H) t⟩

#print axioms moved
#print axioms polarInj
#print axioms polarAdd
#print axioms polarImage
end
end ThetaWitness.OrdinaryModel.Example.Geometric
