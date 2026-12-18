import ScalarOpen

/-! Apply univariate transfer twice. The second axis uses the conjugate curve. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open Cubic.Addition ThetaSections.Descent
include H

theorem firstTransfer : Transfer (patches h (false,false)) (firstSeven h) (locus h) := by
  have a : Axis (patches h (false,false)) (firstSeven h) (locus h) (data h) Axes.x := by
    refine ⟨fun _ => rfl,fun _ g => g.1,fun z g => inAffine h z (firstSafe h z g),?_,
      .var (false,false),.var (false,true)⟩
    intro z hz
    obtain ⟨l,r,i⟩ := axisPoints h H hz.1
    exact ⟨fun j => ⟨l j,z.y⟩,fun j => Axes.ext (r j) rfl,i⟩
  apply transfer (s:=a.stage)
  rintro ⟨_ | _,_ | _⟩
  · exact a.x.quot
  · exact a.y
  · exact (pull a.stage (.var (true,false))).quot
  exact (pull a.stage (.var (true,true))).quot

theorem lastTransfer : Transfer (patches h (false,false)) (lastSeven h) (locus h) := by
  have D := relativeData rfl rfl H (data h)
  have a : Axis (patches h (false,false)) (lastSeven h) (locus h) D
      (fun z => across h z.y) := by
    refine ⟨fun z => relativeTimes rfl rfl (data h) D z.y 7,?_,
      fun z g => inAffine h z (lastSafe h z g),?_,.var (true,false),.var (true,true)⟩
    · intro z g
      refine ⟨(patchPower rfl rfl false z.y).mpr g.2.1,
        (patchPower rfl rfl true z.y).mpr g.2.2.1,?_⟩
      change onPatch false (times D (relative _ _ z.y) 6)
      rw [← relativeTimes rfl rfl (data h) D]
      exact (patchPower rfl rfl false _).mpr g.2.2.2
    intro z hz
    obtain ⟨l,r,i⟩ := axisPoints h H hz.2
    refine ⟨fun j => ⟨z.x,l j⟩,fun j => Axes.ext rfl (r j),?_⟩
    have nx : z.y ≠ -z.y := ((safeIff (data h)).mp hz.2).1
    have power (j) : entry false false (across h (l j)) = (ab l j)^FrobField.primeSize :=
      entryPower rfl rfl _ _ _ (affineLift h nx (r j))
    intro j k eq
    change entry false false (across h (l j)) = entry false false (across h (l k)) at eq
    rw [power,power] at eq
    exact i (injP eq)
  apply transfer (s:=a.stage)
  rintro ⟨_ | _,_ | _⟩
  · exact (pull a.stage (.var (false,false))).quot
  · exact (pull a.stage (.var (false,true))).quot
  · exact a.x.quot
  exact a.y

theorem localScalar {z : Axes (Points h)} (hz : locus h z) :
    ScalarAt (productSpace h) (fun x => (7:Int) • x) z := by
  have s := (firstTransfer h H).comp (lastTransfer h H) (lastSafe h)
  exact s.scalar (compatible h) (locusOpen h H) (inAffine h)
    (fun x l => inAffine h x (firstSafe h x (lastSafe h _ l))) (divideAxes h H) hz

theorem scalarSeven {t : Points h} (x : t ≠ -t) (e : (7:Int) • t = 0) :
    ScalarAt (productSpace h) (fun z => (7:Int) • z) ⟨t,t⟩ :=
  localScalar h H ⟨centerSafe h x e,centerSafe h x e⟩

theorem actualCover : FiniteCover (productSpace h) (fun z => (7:Int) • z) := by
  obtain ⟨t,x,e⟩ := center h H
  exact (scalarIff h H ⟨t,t⟩ x x).mpr (scalarSeven h H x e)

#print axioms firstTransfer
#print axioms lastTransfer
#print axioms localScalar
#print axioms scalarSeven
#print axioms actualCover
end
end ThetaWitness.OrdinaryModel.Example.Geometric
