import ProductAtlas
import PicardExchange
import PairTest

/-! Use the charts Z ≠ 0 and Y ≠ 0 on both factors. The second
    coordinate of Axes is transported to the conjugate curve first. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
open FrobField (primeSize)
noncomputable section
variable {k : Type} [Field k] {a b a' b' : k}

def onPatch : Bool → Point a b → Prop
  | false, .origin => False
  | false, .aff .. => True
  | true, .origin => True
  | true, .aff _ y _ => y ≠ 0

def entry : Bool → Bool → Point a b → k
  | _, _, .origin => 0
  | false, false, .aff x _ _ => x
  | false, true, .aff _ y _ => y
  | true, false, .aff x y _ => x * y⁻¹
  | true, true, .aff _ y _ => y⁻¹

theorem covers (P : Point a b) : ∃ i, onPatch i P := by
  cases P with
  | origin => exact ⟨true,True.intro⟩
  | aff _ _ _ => exact ⟨false,True.intro⟩

variable [IsCharP k primeSize] (ha : a^primeSize = a') (hb : b^primeSize = b')
include ha hb

theorem patchPower (i : Bool) (P : Point a b) :
    onPatch i (relative a' b' P) ↔ onPatch i P := by
  cases P with
  | origin => cases i <;> exact Iff.rfl
  | aff x y e =>
    rw [relativeAff ha hb e]
    cases i
    · exact Iff.rfl
    change y^primeSize ≠ 0 ↔ y ≠ 0
    exact ⟨fun ne eq => ne (by rw [eq,zeroP]), fun nz => powerNonzero nz _⟩

theorem entryPower (i j : Bool) (P : Point a b) (d : onPatch i P) :
    entry i j (relative a' b' P) = (entry i j P)^primeSize := by
  cases P with
  | origin => cases i <;> cases j <;> exact zeroP.symm
  | aff x y e =>
    rw [relativeAff ha hb e]
    cases i
    · cases j <;> rfl
    change y ≠ 0 at d
    cases j <;> simp only [entry,CommSemiring.mul_pow,powerInv d]

#print axioms covers
#print axioms patchPower
#print axioms entryPower
end
end ThetaWitness.OrdinaryModel.Cubic

namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
open FrobField (primeSize)
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] (h : FieldData k)

def patches (i : Bool × Bool) : Atlas.Patch k (Axes (Points h)) (Bool × Bool) where
  dom z := onPatch i.1 z.x ∧ onPatch i.2 (across h z.y)
  coord j z := if j.1 then entry i.2 j.2 (across h z.y) else entry i.1 j.2 z.x

def productSpace := Atlas.space (patches h)

theorem projReg : Regular (productSpace h) (productSpace h) Axes.proj := by
  apply Atlas.regular
  intro z i d
  obtain ⟨t,ht⟩ := covers (across h z.y)
  refine ⟨(i.1,t),⟨d.1,ht⟩,fun _ hz => ⟨hz.1,d.2⟩,?_⟩
  rintro ⟨_ | _,j⟩
  · exact .var (false,j)
  exact .const 0

variable [IsCharP k primeSize]

theorem swapReg : Regular (productSpace h) (productSpace h) (exchange (phi h)) := by
  have eq (P : Points h) : phi h P = relative _ _ (across h P) :=
    (relativeSquare (a':=(h.read curve.A)^primeSize) (b':=(h.read curve.B)^primeSize)
      rfl rfl P).symm
  have left (i : Bool) (P : Points h) :
      onPatch i (phi h P) ↔ onPatch i (across h P) := by
    rw [eq]; exact patchPower (backA h) (backB h) i _
  have right (i : Bool) (P : Points h) :
      onPatch i (across h P) ↔ onPatch i P := patchPower rfl rfl _ _
  apply Atlas.regular
  intro z i d
  refine ⟨(i.2,i.1),⟨(right _ _).mp d.2,(left _ _).mp d.1⟩,
    fun w hw => ⟨(left _ _).mpr hw.2,(right _ _).mpr hw.1⟩,?_⟩
  rintro ⟨_ | _,j⟩
  · refine ((Atlas.Poly.var (c:=patches h (i.2,i.1)) (true,j)).pow primeSize).agree ?_
    intro w hw
    change (entry i.1 j (across h w.y))^primeSize = entry i.1 j (phi h w.y)
    rw [eq,entryPower (backA h) (backB h) _ _ _ hw.2]
  refine ((Atlas.Poly.var (c:=patches h (i.2,i.1)) (false,j)).pow primeSize).agree ?_
  intro w hw
  exact (entryPower rfl rfl i.2 j w.x hw.1).symm

omit [IsCharP k primeSize] in
theorem affineOpen : (productSpace h).opened (fun z => z.x ≠ .origin) := by
  intro z hz
  obtain ⟨t,ht⟩ := covers (across h z.y)
  have aff (P : Points h) : onPatch false P ↔ P ≠ .origin := by
    cases P <;> simp [onPatch]
  exact ⟨(false,t),_,.const 1,⟨⟨(aff _).mpr hz,ht⟩,Ne.symm Field.zero_ne_one⟩,
    fun w hw => (aff _).mp hw.1.1⟩

omit [IsCharP k primeSize] in
theorem noUniversal (H : Closed k) (S : Space k (Axes (Points h) × Axes (Points h)))
    (sum : Regular S (productSpace h) (fun z => z.1 + z.2)) :
    ¬ PairTest.Universal (productSpace h) S := by
  intro u
  obtain ⟨P,np,_⟩ := sevenPoint h (H.square (h.read curve.D)).choose_spec
  exact PairTest.collapse _ u sum (affineOpen h) ⟨P,0⟩ np ⟨0,0⟩ rfl

#print axioms affineOpen
#print axioms noUniversal
#print axioms projReg
#print axioms swapReg
end
end ThetaWitness.OrdinaryModel.Example.Geometric
