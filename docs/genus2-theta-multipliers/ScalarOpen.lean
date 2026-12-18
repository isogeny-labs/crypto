import ScalarAxis

/-! The common open for the two projections, before and after transport. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

open Cubic.Addition ThetaSections.Descent

def locus (z : Axes (Points h)) := Safe (data h) z.x ∧ Safe (data h) z.y

def firstSeven (z : Axes (Points h)) : Axes (Points h) := ⟨(7:Int) • z.x,z.y⟩
def lastSeven (z : Axes (Points h)) : Axes (Points h) := ⟨z.x,(7:Int) • z.y⟩

omit [IsCharP k FrobField.primeSize] in
theorem firstSafe (z : Axes (Points h)) (g : locus h (firstSeven h z)) : locus h z :=
  ⟨safeLift (data h) g.1,g.2⟩

omit [IsCharP k FrobField.primeSize] in
theorem lastSafe (z : Axes (Points h)) (g : locus h (lastSeven h z)) : locus h z :=
  ⟨g.1,safeLift (data h) g.2⟩

theorem charts (i : Bool) (z : Axes (Points h)) :
    (patches h (i,i)).dom z ↔ onPatch i z.x ∧ onPatch i z.y :=
  and_congr_right fun _ => patchPower rfl rfl i z.y

theorem inAffine (z : Axes (Points h)) (g : locus h z) : (patches h (false,false)).dom z :=
  (charts h false z).mpr ⟨g.1.1,g.2.1⟩

omit [IsCharP k FrobField.primeSize] in
theorem centerSafe {t : Points h} (x : t ≠ -t) (k : (7:Int) • t = 0) :
    Safe (data h) t := by
  refine (safeIff (data h)).mpr ⟨x,?_⟩
  change (6:Int) • t ≠ 0
  intro e
  rw [show (7:Int) = 6+1 by decide,IntModule.add_zsmul,e,IntModule.one_zsmul,
    AddCommMonoid.zero_add] at k
  exact x (by rw [k]; rfl)

include H

theorem locusOpen : (productSpace h).opened (locus h) := by
  intro z hz
  have d := inAffine h z hz
  have b := (charts h true z).mpr ⟨hz.1.2.1,hz.2.2.1⟩
  have m := (charts h false ((6:Int) • z)).mpr ⟨hz.1.2.2,hz.2.2.2⟩
  have o := ((actualSquare h H).scale 6).cont _ (Atlas.domOpen (patches h) (false,false))
  have l := chosen (compatible h) (Atlas.domOpen (patches h) (true,true)) b d
  have r := chosen (compatible h) o (x:=z) m d
  refine ⟨(false,false),((Atlas.neighborhood d).both (l.both r)).mono ?_⟩
  intro w hw
  have a := (charts h false w).mp hw.1
  have f := (charts h true w).mp hw.2.1
  have s := (charts h false ((6:Int) • w)).mp hw.2.2
  exact ⟨⟨a.1,f.1,s.1⟩,⟨a.2,f.2,s.2⟩⟩

theorem axisPoints {x : Points h} (s : Safe (data h) x) :
    ∃ l : Fin 49 → Points h, (∀ i, (7:Int) • l i = x) ∧
      Function.Injective (ab l) := by
  have nx : x ≠ -x := ((safeIff (data h)).mp s).1
  obtain ⟨u,e⟩ := sevenths h H x
  obtain ⟨f,inj,_,_⟩ := labels h H
  let l := fun i => u+(f i).val
  have a (i) : (7:Int) • l i = x := by
    unfold l
    rw [IntModule.zsmul_add,e,(f i).property,AddCommMonoid.add_zero]
  refine ⟨l,a,?_⟩
  intro i j eq
  have b := separateLift h nx (a i) (a j) eq
  apply inj
  apply Subtype.ext
  unfold l at b
  grind

#print axioms firstSafe
#print axioms lastSafe
#print axioms charts
#print axioms inAffine
#print axioms centerSafe
#print axioms locusOpen
#print axioms axisPoints
end
end ThetaWitness.OrdinaryModel.Example.Geometric
