import LineAdjoint

/-! Isolate additivity of pullback of the translated classes. The law
    concerns addition on the four factors and contains no adjoint. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

abbrev Two (h : FieldData k) := Axes (Points h) × Axes (Points h)
def fourAt (z : Two h) := Atlas.combine (productAt h z.1) (productAt h z.2)

omit [IsCharP k FrobField.primeSize] in
theorem leftMap : Line.Map (fourAt h) (productAt h) Prod.fst :=
  fun z => Atlas.fst (c:=productAt h z.1) (d:=productAt h z.2)
    ⟨productHere h z.1,productHere h z.2⟩

omit [IsCharP k FrobField.primeSize] in
theorem rightMap : Line.Map (fourAt h) (productAt h) Prod.snd :=
  fun z => Atlas.snd (c:=productAt h z.1) (d:=productAt h z.2)
    ⟨productHere h z.1,productHere h z.2⟩

include H in
theorem sumMap : Line.Map (fourAt h) (productAt h) (fun z => z.1 + z.2) :=
  fun z => Atlas.locate ((compatible h).prodSpace (compatible h)) (addReg h H) z
    ((Line.side z.1.x,Line.side (across h z.1.y)),(Line.side z.2.x,Line.side (across h z.2.y))) _
    ⟨productHere h z.1,productHere h z.2⟩ (productHere h (z.1+z.2))

def AdditionLaw : Prop :=
  ∀ z, Line.back (sumMap h H) (polarized h H z) =
    Line.times (Line.back (leftMap h) (polarized h H z)) (Line.back (rightMap h) (polarized h H z))

variable {u v w r : Axes (Points h) → Axes (Points h)}

theorem matchId : Matches h H id id := by
  have j : Regular (productSpace h) (productSpace h) id := ⟨fun _ e => e,fun _ _ _ e => e⟩
  exact (matchesIff h H j).mpr fun _ => Line.backId _ _

theorem matchZero : Matches h H (fun _ => 0) (fun _ => 0) := by
  apply (matchesIff h H (Atlas.constant (compatible h) 0)).mpr
  intro z
  rw [Line.constant (productHere h) _ 0 (fun _ => rfl)]
  have d := polarAdd h H 0 0
  rw [AddCommMonoid.zero_add] at d
  apply Line.cancel _ _ (polarized h H 0)
  rw [Line.flatLeft,d.symm]

variable (a : AdditionLaw h H)
include a

theorem matchSum (p : Matches h H u v) (q : Matches h H w r) :
    Matches h H (fun x => u x + w x) (fun x => v x + r x) := by
  have m := p.choose
  have n := q.choose
  have j := (addReg h H).after (pairReg h m n)
  have t : Line.Map (productAt h) (fourAt h) (fun x => (u x,w x)) :=
    fun x => (localMap h m x).pair (localMap h n x)
  apply (matchesIff h H j).mpr
  intro z
  change Line.back (t.comp (sumMap h H)) (polarized h H z) = _
  rw [← Line.backComp t (sumMap h H),a z,Line.backTimes,Line.backComp,Line.backComp]
  change Line.times (Line.back (localMap h m) (polarized h H z))
    (Line.back (localMap h n) (polarized h H z)) = polarized h H (v z + r z)
  rw [(matchesIff h H m).mp p,(matchesIff h H n).mp q,polarAdd]

theorem matchNatural (p : Matches h H u v) (n : Nat) :
    Matches h H (fun x => (n:Int) • u x) (fun x => (n:Int) • v x) := by
  induction n with
  | zero =>
    simp only [Int.ofNat_zero,IntModule.zero_zsmul]
    exact matchZero h H
  | succ n ih =>
    simp only [Int.natCast_succ,IntModule.add_zsmul,IntModule.one_zsmul]
    exact matchSum h H a ih p

theorem matchSeven (m : Regular (productSpace h) (productSpace h) u)
    (e : Matches h H (fun x => (7:Int) • u x) (fun x => v ((7:Int) • x))) :
    Matches h H u v := by
  have t := (actualSquare h H).scale 7
  have w := (matchesIff h H t).mp (matchNatural h H a (matchId h H) 7)
  apply (matchesIff h H m).mpr
  intro z
  obtain ⟨x,rfl⟩ := divideAxes h H z
  change ∀ z, Line.back (localMap h t) (polarized h H z) = polarized h H ((7:Int) • z) at w
  rw [← w x,Line.backComp]
  exact (matchesIff h H (t.after m)).mp e x

#print axioms leftMap
#print axioms rightMap
#print axioms sumMap
#print axioms matchId
#print axioms matchZero
#print axioms matchSum
#print axioms matchNatural
#print axioms matchSeven
end
end ThetaWitness.OrdinaryModel.Example.Geometric
