import ImageSpace

/-! When the seven-torsion test already holds, the ordinary image is
    the graph of the integral generator over the source group. -/
namespace ThetaWitness.SevenFactor.Image
open Lean.Grind ThetaSections ThetaIntersection

variable {k X : Type} [IntModule X] {F : X → X} (r : SevenFactor F)
  (yes : r.RationalSeven)

theorem graphPoint (x : X) : (r.pair yes).lam ((7:Int) • x) = num F x := by
  rw [mapCoeff (r.pair yes).lamAdd,(r.pair yes).order,shift,num,IntModule.add_zsmul,
    AddCommMonoid.add_assoc]

theorem graph (z : Image r) : z.b = (r.pair yes).lam z.a := by
  obtain ⟨x,rfl⟩ := onto z
  exact (graphPoint r yes x).symm

include yes in
theorem injFirst : Function.Injective (a : Image r → X) := by
  intro x y e
  exact ext e (by rw [graph r yes x,graph r yes y,e])

noncomputable def sectionMap (x : X) : Image r := ⟨x,(r.pair yes).lam x,by
  obtain ⟨u,rfl⟩ := r.sevenths x
  exact ⟨u,rfl,(graphPoint r yes u).symm⟩⟩

theorem atFirst (x : X) : (sectionMap r yes x).a = x := rfl

theorem atSection (z : Image r) : sectionMap r yes z.a = z := injFirst r yes rfl

theorem chartSection (x : X) : sectionMap r yes ((7:Int) • x) = point r x :=
  injFirst r yes rfl

theorem intertwine (x : X) :
    frob r (sectionMap r yes x) = sectionMap r yes (F x) ∧
    versch r (sectionMap r yes x) = sectionMap r yes (r.V x) ∧
    proj r (sectionMap r yes x) = sectionMap r yes (r.P x) ∧
    generator r (sectionMap r yes x) = sectionMap r yes ((r.pair yes).lam x) :=
  ⟨injFirst r yes rfl,injFirst r yes rfl,injFirst r yes rfl,injFirst r yes rfl⟩

variable [Field k] {A : Space k X} (S : Square A)

/-- The regular inverse to the first coordinate descends from the
    original chart. The only frame required here is on the source. -/
theorem sectionRegular (f : Regular A A F)
    (cover : FiniteCover A (fun x => (7:Int) • x)) :
    Regular A (space r S) (sectionMap r yes) := by
  apply cover.cancel
  have e : sectionMap r yes ∘ (fun x => (7:Int) • x) = point r := funext (chartSection r yes)
  rw [e]
  exact chart r S f

include S in
theorem generatorRegular (f : Regular A A F)
    (cover : FiniteCover A (fun x => (7:Int) • x)) :
    Regular A A (r.pair yes).lam :=
  (second r S).after (sectionRegular r yes S f cover)

#print axioms graph
#print axioms injFirst
#print axioms atSection
#print axioms chartSection
#print axioms intertwine
#print axioms sectionRegular
#print axioms generatorRegular
end ThetaWitness.SevenFactor.Image
