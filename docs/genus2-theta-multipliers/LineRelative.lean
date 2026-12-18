import LineTensor

/-! Relative Frobenius on local generators and the induced bundle classes. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

open ThetaWitness.OrdinaryModel.FrobField (primeSize)
variable {a' b' : k} [IsCharP k primeSize] (ha : a^primeSize = a') (hb : b^primeSize = b')
  (H : Closed k)
include ha hb

theorem relativeWeight (D : DivZero a' b') (P : Point a b) :
    Often (fun Q => weight D (relative a' b' P) (relative a' b' Q) =
      weight (inverseImage (ThetaWitness.OrdinaryModel.Cubic.pre H ha hb) primeSize D) P Q) := by
  let E := inverseImage (ThetaWitness.OrdinaryModel.Cubic.pre H ha hb) primeSize D
  have h := raisesP ha hb
  apply Generic.mono (Generic.and ((weightGeneric D (relative a' b' P)).pull h)
    ((weightGeneric E P).and (Generic.ordinate a b)))
  intro x y e m
  have w : relative a' b' (point a b x y) = point a' b' (x^primeSize) (y^primeSize) := by
    rw [point_eq e,relativeAff ha hb e,point_eq ((relativeStable ha hb).mpr e)]
  change weight D _ (relative _ _ _) = weight E P _
  rw [w,m.1,m.2.1,parameterPower h _ _ _ m.2.2,powerInt]
  have eq := imageCoeff _ primeSize (preEq H ha hb) P D
  unfold E
  rw [eq,Int.mul_neg]

theorem relativeClass (D : PicZero a' b') :
    back (relativeMap ha hb) (realize H D) = realize H (factorPull H ha hb D) := by
  induction D using Quotient.ind with
  | _ W =>
    change cls (pull (relativeMap ha hb) (line H W)) =
      cls (line H (inverseImage (ThetaWitness.OrdinaryModel.Cubic.pre H ha hb) primeSize W))
    apply sameNear H
    · intro P
      simp only [pull,line,weightSelf]
    exact relativeWeight ha hb H W

theorem relativeWithOrder (d : CurveData a b) (D : PicZero a' b') :
    (∀ (P : Point a b) (i : Int), OrderAt P (substitute primeSize (param (relative a' b' P))) i ↔
      i = (primeSize:Int)) ∧
    back (relativeMap ha hb) (realize H D) = realize H (factorPull H ha hb D) :=
  ⟨factorOrder H ha hb d,relativeClass ha hb H D⟩

#print axioms relativeWeight
#print axioms relativeClass
#print axioms relativeWithOrder
end
end ThetaSections.Line
