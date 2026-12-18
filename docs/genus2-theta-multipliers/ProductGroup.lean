import ProductOverlap

/-! Reduce Square on the chart product to regularity of addition. -/
namespace ThetaSections.Atlas
open Lean.Grind
variable {k X I J : Type} [Field k] [IntModule X] {C : J → Patch k X I}
  (a : Compatible C)
  (plus : Regular (space (prod C C)) (space C) (fun z => z.1 + z.2))
  (minus : Regular (space C) (space C) (fun x => -x))

omit [IntModule X] in
include a in
theorem constant (x : X) : Regular (space C) (space C) (fun _ => x) := by
  apply certify
  intro z i d
  obtain ⟨j,s⟩ := a.cover z
  exact ⟨j,s,(neighborhood s).mono (fun _ _ => d),fun l => (Poly.const _).frac s⟩

include a plus in
theorem natural (n : Nat) : Regular (space C) (space C) (fun x => (n:Int) • x) := by
  induction n with
  | zero =>
    simp only [Int.ofNat_zero,IntModule.zero_zsmul]
    exact constant a _
  | succ n ih =>
    have r : Regular (space C) (space C) id :=
      ⟨fun _ h => h,fun _ _ _ h => h⟩
    simp only [Int.natCast_succ,IntModule.add_zsmul,IntModule.one_zsmul]
    exact plus.after (pairing a ih r)

include a plus minus in
theorem integer (n : Int) : Regular (space C) (space C) (fun x => n • x) := by
  cases n with
  | ofNat m => exact natural a plus m
  | negSucc m =>
    rw [show Int.negSucc m = -((m+1:Nat):Int) by omega]
    simp only [IntModule.neg_zsmul]
    exact minus.after (natural a plus (m+1))

def groupSquare (a : Compatible C)
    (plus : Regular (space (prod C C)) (space C) (fun z => z.1 + z.2))
    (minus : Regular (space C) (space C) (fun x => -x)) : Square (space C) where
  space := space (prod C C)
  first := first a
  second := second a
  pair := pairing a
  pairSquare := pairing (a.prodSpace a)
  sum := plus
  scale := integer a plus minus

#print axioms constant
#print axioms natural
#print axioms integer
#print axioms groupSquare
end ThetaSections.Atlas

namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b : k}

theorem oppositePatch (i : Bool) (P : Point a b) :
    onPatch i (opp P) ↔ onPatch i P := by
  cases P with
  | origin => cases i <;> exact Iff.rfl
  | aff x y p =>
    cases i
    · exact Iff.rfl
    change -y ≠ 0 ↔ y ≠ 0
    grind

def sign (k : Type) [Field k] (i j : Bool) : k := if i || j then -1 else 1

theorem oppositeEntry (i j : Bool) (P : Point a b) (d : onPatch i P) :
    entry i j (opp P) = sign k i j * entry i j P := by
  cases P with
  | origin => cases i <;> cases j <;> simp [opp,entry,Semiring.mul_zero]
  | aff x y e =>
    cases i
    · cases j <;> simp [opp,entry,sign] <;> grind
    change y ≠ 0 at d
    have nz : -y ≠ 0 := by grind
    have m := Field.mul_inv_cancel d
    have n := Field.mul_inv_cancel nz
    have f : (-y)⁻¹ = -(y⁻¹) := by grind
    cases j <;> simp [opp,entry,sign,f] <;> grind

#print axioms oppositePatch
#print axioms oppositeEntry
end
end ThetaWitness.OrdinaryModel.Cubic

namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k)

theorem acrossOpp (P : Points h) : across h (opp P) = opp (across h P) := by
  cases P with
  | origin => rfl
  | aff x y e =>
    unfold across
    rw [relativeAff rfl rfl e,opp,relativeAff rfl rfl,opp]
    simp only [negP]

theorem negReg : Regular (productSpace h) (productSpace h) (fun z => -z) := by
  have eq (i : Bool × Bool) (z : Axes (Points h)) :
      (patches h i).dom (-z) ↔ (patches h i).dom z := by
    change (onPatch i.1 (opp z.x) ∧ onPatch i.2 (across h (opp z.y))) ↔ _
    rw [acrossOpp,oppositePatch,oppositePatch]
    exact Iff.rfl
  apply Atlas.regular
  intro z i d
  refine ⟨i,(eq i z).mp d,fun w => (eq i w).mpr,?_⟩
  rintro ⟨_ | _,l⟩
  · refine ((Atlas.Poly.const (c:=patches h i) (Cubic.sign k i.1 l)).mul
      (.var (false,l))).agree ?_
    exact fun w hw => (oppositeEntry _ _ w.x hw.1).symm
  refine ((Atlas.Poly.const (c:=patches h i) (Cubic.sign k i.2 l)).mul
    (.var (true,l))).agree ?_
  intro w hw
  change _ = entry i.2 l (across h (opp w.y))
  rw [acrossOpp]
  exact (oppositeEntry _ _ _ hw.2).symm

def chartSquare (sum : Regular (four h) (productSpace h) (fun z => z.1 + z.2)) :
    Square (productSpace h) := Atlas.groupSquare (compatible h) sum (negReg h)

#print axioms acrossOpp
#print axioms negReg
#print axioms chartSquare
end
end ThetaWitness.OrdinaryModel.Example.Geometric
