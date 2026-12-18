import FrameCoeffs
import FrameSeparate

/-! The product frame problem reduces to scalar descent at one point.
    The separator and all source regularity are proved on the product. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

include H

theorem translations : Nonempty
    (Sheets (productSpace h) (fun x => (7:Int) • x) 2400) := by
  obtain ⟨f,inj,k,all⟩ := grid h H 0
  refine ⟨⟨fun i x => x + f i,fun i => plusFixed h H (f i),?_,?_,?_⟩⟩
  · intro i x
    rw [IntModule.zsmul_add,k,AddCommMonoid.add_zero]
  · intro x i j e
    exact inj (by grind)
  intro x y e
  have z : (7:Int) • (y-x) = 0 := by
    rw [AddCommGroup.sub_eq_add_neg,IntModule.zsmul_add,IntModule.zsmul_neg,e]
    grind
  obtain ⟨i,l⟩ := all _ z
  exact ⟨i,by change x + f i = y; rw [l]; clear all k inj; grind⟩

omit [IsCharP k FrobField.primeSize] in
theorem center : ∃ t : Points h, t ≠ -t ∧ (7:Int) • t = 0 := by
  obtain ⟨t,n,e,_⟩ := sevenPoint h (H.square (h.read curve.D)).choose_spec
  refine ⟨t,?_,e⟩
  intro m
  have d : (2:Int) • t = 0 := by
    rw [show (2:Int) = 1+1 by decide,IntModule.add_zsmul,IntModule.one_zsmul]
    exact (congrArg (fun z => z+t) m).trans (AddCommGroup.neg_add_cancel t)
  have w : (7:Int) • t = t := by
    rw [show (7:Int) = 2+2+2+1 by decide]
    simp only [IntModule.add_zsmul,IntModule.one_zsmul,d,AddCommMonoid.zero_add]
  exact n (w.symm.trans e)

theorem sourceRegion (p : Axes (Points h)) (x : p.x ≠ -p.x) (y : p.y ≠ -p.y) :
    ∃ c, Region (fun z => (7:Int) • z) (affinePair h) (separator h c) p ∧
      (productSpace h).opened (pre (fun z => (7:Int) • z)
        (Region (fun z => (7:Int) • z) (affinePair h) (separator h c))) := by
  obtain ⟨c,inj⟩ := sepFiber h H p x y
  obtain ⟨r⟩ := translations h H
  exact ⟨c,⟨fun _ => pairAffine h x y,inj⟩,regionOpen (compatible h) r
    (Atlas.domOpen (patches h) (false,false)) (sepRegular h c)⟩

theorem scalarIff (p : Axes (Points h)) (x : p.x ≠ -p.x) (y : p.y ≠ -p.y) :
    FiniteCover (productSpace h) (fun z => (7:Int) • z) ↔
      ScalarAt (productSpace h) (fun z => (7:Int) • z) p := by
  refine ⟨fun d => d.scalar p,fun t => (oneFiber h H p).mpr ?_⟩
  obtain ⟨c,f,_⟩ := sourceRegion h H p x y
  obtain ⟨r⟩ := translations h H
  exact basisFromScalar (compatible h) r (Atlas.domOpen (patches h) (false,false))
    (sepRegular h c) ((actualSquare h H).scale 7) (divideAxes h H) f t

theorem atSeven :
    ∃ t : Points h, t ≠ -t ∧ (7:Int) • t = 0 ∧
      (FiniteCover (productSpace h) (fun z => (7:Int) • z) ↔
        ScalarAt (productSpace h) (fun z => (7:Int) • z) ⟨t,t⟩) := by
  obtain ⟨t,x,e⟩ := center h H
  exact ⟨t,x,e,scalarIff h H ⟨t,t⟩ x x⟩

#print axioms translations
#print axioms center
#print axioms sourceRegion
#print axioms scalarIff
#print axioms atSeven
end
end ThetaWitness.OrdinaryModel.Example.Geometric
