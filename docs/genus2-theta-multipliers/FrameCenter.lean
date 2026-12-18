import FrameMove

/-! At the geometric product one fiber suffices, with arbitrarily small
    frame neighborhoods in the quotient topology. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

include H

theorem plusFixed (v : Axes (Points h)) :
    Regular (productSpace h) (productSpace h) (fun x => x + v) := by
  have r : Regular (productSpace h) (productSpace h) id :=
    ⟨fun _ e => e,fun _ _ _ e => e⟩
  exact (addReg h H).after (pairReg h r (Atlas.constant (compatible h) v))

omit [IsCharP k FrobField.primeSize] in
theorem divideAxes (z : Axes (Points h)) : ∃ x, (7:Int) • x = z := by
  obtain ⟨p,e⟩ := sevenths h H z.x
  obtain ⟨q,f⟩ := sevenths h H z.y
  exact ⟨⟨p,q⟩,Axes.ext e f⟩

theorem oneFiber (v : Axes (Points h)) :
    FiniteCover (productSpace h) (fun x => (7:Int) • x) ↔
      BasisAt (productSpace h) (fun x => (7:Int) • x) v := by
  have reg := (actualSquare h H).scale 7
  refine ⟨fun p => p.atPoint v,fun p => coverFromBasis reg ?_⟩
  exact moveBasis (plusFixed h H) reg (IntModule.zsmul_add 7) (divideAxes h H) p

#print axioms plusFixed
#print axioms divideAxes
#print axioms oneFiber
end
end ThetaWitness.OrdinaryModel.Example.Geometric
