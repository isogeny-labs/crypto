import PicardFactor

/-! The two actual elliptic divisor-class groups and the pullback
    exchanging them. This computation concerns factor classes. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic
open FrobField (primeSize)
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k primeSize] (h : FieldData k) (H : Closed k)

omit [IsCharP k primeSize] in
theorem squared (x : k) (e : x^size = x) : (x^primeSize)^primeSize = x := by
  rw [← FrobField.nested]; exact e

omit [IsCharP k primeSize] in
theorem backA : ((h.read curve.A)^primeSize)^primeSize = h.read curve.A :=
  squared _ (geometry h).2.1

omit [IsCharP k primeSize] in
theorem backB : ((h.read curve.B)^primeSize)^primeSize = h.read curve.B :=
  squared _ (geometry h).2.2.1

abbrev Other (h : FieldData k) :=
  Cubic.Point ((h.read curve.A)^primeSize) ((h.read curve.B)^primeSize)

abbrev PairClasses (h : FieldData k) :=
  Classes h × PicZero ((h.read curve.A)^primeSize) ((h.read curve.B)^primeSize)

def across (h : FieldData k) : Points h → Other h := relative _ _

def paired (h : FieldData k) (z : Axes (Points h)) : PairClasses h :=
  (abel (opp z.x),abel (opp (across h z.y)))

def swapPull (h : FieldData k) (H : Closed k) (z : PairClasses h) : PairClasses h :=
  (factorPull H rfl rfl z.2,factorPull H (backA h) (backB h) z.1)

def backExchange (h : FieldData k) (H : Closed k) (z : Axes (Points h)) : Axes (Points h) :=
  ⟨p • z.y,p • (action h H.perfect).inverse z.x⟩

include H

theorem pairedInj : Function.Injective (paired h) := by
  intro z w e
  have l := congrArg (sumClass H (data h)) (congrArg Prod.fst e)
  have r := congrArg (sumClass H (relativeData rfl rfl H (data h))) (congrArg Prod.snd e)
  simp only [paired,sumAbel] at l r
  apply Axes.ext
  · exact (twice _).symm.trans ((congrArg opp l).trans (twice _))
  exact relativeInj (a:=h.read curve.A) (b:=h.read curve.B) rfl rfl
    ((twice _).symm.trans ((congrArg opp r).trans (twice _)))

theorem pairedOnto (d : PairClasses h) : ∃ z, paired h z = d := by
  have c := relativeData rfl rfl H (data h)
  obtain ⟨y,e⟩ := relativeOnto (a:=h.read curve.A) (b:=h.read curve.B) rfl rfl H
    (opp (sumClass H c d.2))
  refine ⟨⟨opp (sumClass H (data h) d.1),y⟩,?_⟩
  simp only [paired,across,e,twice,abelSum]

theorem swapNorm (z : Axes (Points h)) :
    swapPull h H (paired h (exchange (phi h) z)) = paired h (p • z) := by
  have c := relativeData rfl rfl H (data h)
  apply Prod.ext
  · exact factorSigned H rfl rfl (data h) z.x
  change factorPull H (backA h) (backB h) (abel (opp (powerMap z.y))) =
    abel (opp (across h (Cubic.times (data h) z.y primeSize)))
  rw [← relativeSquare (a:=h.read curve.A) (b:=h.read curve.B) rfl rfl z.y,
    factorSigned H (backA h) (backB h) c,across,relativeTimes rfl rfl (data h) c]

theorem backNorm (z : Axes (Points h)) :
    backExchange h H (exchange (phi h) z) = p • z := by
  apply Axes.ext
  · rfl
  change p • (action h H.perfect).inverse (phi h z.y) = p • z.y
  rw [(action h H.perfect).left]

theorem exchangeBack (z : Axes (Points h)) :
    exchange (phi h) (backExchange h H z) = p • z := by
  apply Axes.ext
  · change phi h (p • (action h H.perfect).inverse z.x) = p • z.x
    rw [mapCoeff (action h H.perfect).add,(action h H.perfect).right]
  rfl

theorem swapAdjoint (z : Axes (Points h)) :
    swapPull h H (paired h z) = paired h (backExchange h H z) := by
  let u : Axes (Points h) := ⟨z.y,(action h H.perfect).inverse z.x⟩
  have e : exchange (phi h) u = z := Axes.ext ((action h H.perfect).right _) rfl
  rw [← e,backNorm,swapNorm]

theorem swapUnique (v : Axes (Points h) → Axes (Points h))
    (e : ∀ z, swapPull h H (paired h z) = paired h (v z)) : v = backExchange h H := by
  funext z
  exact pairedInj h H ((e z).symm.trans (swapAdjoint h H z))

theorem pairedAdd (z w : Axes (Points h)) :
    paired h (z+w) = (picAdd (paired h z).1 (paired h w).1,
      picAdd (paired h z).2 (paired h w).2) := by
  have d := relativeData rfl rfl H (data h)
  have oppPlus {a b : k} (c : CurveData a b) (P Q : Cubic.Point a b) :
      opp (plus c P Q) = plus c (opp P) (opp Q) := by
    letI := group c
    change -(P+Q) = -P + -Q
    grind
  apply Prod.ext
  · change abel (opp (plus (data h) z.x w.x)) = picAdd (abel (opp z.x)) (abel (opp w.x))
    rw [oppPlus,abelAddition H (data h)]
  change abel (opp (across h (plus (data h) z.y w.y))) =
    picAdd (abel (opp (across h z.y))) (abel (opp (across h w.y)))
  rw [across,relativeAdd rfl rfl (data h) d,oppPlus,abelAddition H d]

def projPull (h : FieldData k) (z : PairClasses h) : PairClasses h := (z.1,abel .origin)

omit H [IsCharP k primeSize] in
theorem projAdjoint (z : Axes (Points h)) : projPull h (paired h z) = paired h (Axes.proj z) :=
  rfl

theorem projUnique (v : Axes (Points h) → Axes (Points h))
    (e : ∀ z, projPull h (paired h z) = paired h (v z)) : v = Axes.proj := by
  funext z
  exact pairedInj h H ((e z).symm.trans (projAdjoint h z))

#print axioms squared
#print axioms backA
#print axioms backB
#print axioms pairedInj
#print axioms pairedOnto
#print axioms swapNorm
#print axioms backNorm
#print axioms exchangeBack
#print axioms swapAdjoint
#print axioms swapUnique
#print axioms pairedAdd
#print axioms projAdjoint
#print axioms projUnique
end
end ThetaWitness.OrdinaryModel.Example.Geometric
