import LineAxes

/-! External products of the two elliptic divisor classes. We prove
    injectivity on this family, with no assertion of surjectivity onto
    the group of all line bundles on the surface. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open ThetaSections.Line (back backTimes backComp realize flatLeft flatRight)

def external (d : PairClasses h) : Line.Pic (productAt h) :=
  Line.times (back (mapX h) (realize H d.1)) (back (mapY h) (realize H d.2))

omit [IsCharP k FrobField.primeSize] in
theorem restrictX (d : PairClasses h) :
    back (incX h) (external h H d) = realize H d.1 := by
  rw [external,backTimes,backComp,backComp,
    Line.constant Line.here ((incX h).comp (mapY h)) .origin (fun _ => rfl),flatRight]
  exact Line.backId ((incX h).comp (mapX h)) _

theorem restrictY (d : PairClasses h) :
    back (incY h H) (external h H d) = realize H d.2 := by
  rw [external,backTimes,backComp,backComp,
    Line.constant Line.here ((incY h H).comp (mapX h)) .origin (fun _ => rfl),flatLeft]
  exact (pullEq ((incY h H).comp (mapY h)) Line.curveId (readInsert h H) _).trans
    (Line.backId Line.curveId _)

theorem externalInj : Function.Injective (external h H) := by
  intro d e g
  apply Prod.ext
  · apply Line.faithful H (data h)
    rw [← restrictX h H d,← restrictX h H e,g]
  apply Line.faithful H (relativeData rfl rfl H (data h))
  rw [← restrictY h H d,← restrictY h H e,g]

theorem swapExternal (d : PairClasses h) :
    back (localMap h (swapReg h)) (external h H d) = external h H (swapPull h H d) := by
  have l := Line.relativeWithOrder rfl rfl H (data h) d.2
  have r := Line.relativeWithOrder (backA h) (backB h) H
    (relativeData rfl rfl H (data h)) d.1
  have first : back (localMap h (swapReg h)) (back (mapX h) (realize H d.1)) =
      back (mapY h) (realize H (factorPull H (backA h) (backB h) d.1)) := by
    rw [← r.2,backComp,backComp]
    exact pullEq ((localMap h (swapReg h)).comp (mapX h))
      ((mapY h).comp (Line.relativeMap (backA h) (backB h))) (fun z => (relativeSquare rfl rfl z.y).symm) _
  have last : back (localMap h (swapReg h)) (back (mapY h) (realize H d.2)) =
      back (mapX h) (realize H (factorPull H rfl rfl d.2)) := by
    rw [← l.2,backComp,backComp]
    rfl
  rw [external,backTimes,first,last,Line.flip]
  rfl

omit [IsCharP k FrobField.primeSize] in
theorem projExternal (d : PairClasses h) :
    back (localMap h (projReg h)) (external h H d) = external h H (projPull h d) := by
  rw [external,backTimes,backComp,backComp,Line.constant (productHere h)
    ((localMap h (projReg h)).comp (mapY h)) .origin (fun _ => rfl),flatRight]
  rw [external,projPull]
  dsimp only
  rw [Line.realizeZero]
  have z : back (mapY h) (Line.neutral Line.here) = Line.neutral (productHere h) := rfl
  rw [z,flatRight]
  rfl

#print axioms restrictX
#print axioms restrictY
#print axioms externalInj
#print axioms swapExternal
#print axioms projExternal
end
end ThetaWitness.OrdinaryModel.Example.Geometric
