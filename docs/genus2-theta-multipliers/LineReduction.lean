import LineOpen
import LineSum

/-! Reduce the four-factor identity to two one-curve open conditions. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)


open ThetaSections.Line (OpenSlices addFromSlices backTimes backComp)

theorem addSlices (p : OpenSlices H (data h))
    (q : OpenSlices H (relativeData rfl rfl H (data h))) : AdditionLaw h H := by
  intro z
  unfold polarized external
  rw [backTimes,backTimes,backTimes,backComp,backComp,backComp,backComp,backComp,backComp]
  have x := addFromSlices H (data h) p ((leftMap h).comp (mapX h))
    ((rightMap h).comp (mapX h)) ((sumMap h H).comp (mapX h)) (fun _ => rfl) (paired h z).1
  have y := addFromSlices H _ q ((leftMap h).comp (mapY h))
    ((rightMap h).comp (mapY h)) ((sumMap h H).comp (mapY h))
    (fun w => relativeAdd rfl rfl (data h) (relativeData rfl rfl H (data h)) w.1.y w.2.y)
    (paired h z).2
  rw [x,y,Line.interchange]

#print axioms addSlices
end
end ThetaWitness.OrdinaryModel.Example.Geometric
