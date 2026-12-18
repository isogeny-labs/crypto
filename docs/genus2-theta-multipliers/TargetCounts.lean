import Transit
import Torsion

namespace ThetaIntersection
open Lean.Grind ThetaWitness ThetaCover
open ThetaCover.Diagram (mapZero)

/-- A second route to surjectivity uses only finite torsion on the target.
    It needs the trace formula there to return through the three factors. -/
def CountInput (s t : Diagram) : Prop :=
  Levels s.Z t.Z ∨ (t.ReflectionTrace ∧ Levels t.Z t.Z)

namespace CountInput
variable {s t : Diagram}

theorem ofTarget (s : Diagram) (tr : t.ReflectionTrace)
    (finite : ∀ n : Int, 0 < n → ∃ ys : List t.Z,
      ys.Nodup ∧ ∀ y, y ∈ ys ↔ n • y = 0)
    (torsion : ∀ y : t.Z, ∃ n : Int, 0 < n ∧ n • y = 0)
    (divide : ∀ n : Int, 0 < n → ∀ y : t.Z, ∃ z, n • z = y) : CountInput s t := by
  refine Or.inr ⟨tr,⟨?_,torsion,divide⟩⟩
  intro n pos
  obtain ⟨ys,nd,mem⟩ := finite n pos
  exact ⟨ys,ys,nd,rfl,mem,mem⟩

theorem onto (counts : CountInput s t)
    {a : t.A → s.A} {b : t.D → s.D} {c : s.A → t.A} {d : s.D → t.D}
    (ha : ∀ x y, a (x+y) = a x + a y) (hb : ∀ x y, b (x+y) = b x + b y)
    (hc : ∀ x y, c (x+y) = c x + c y) (hd : ∀ x y, d (x+y) = d x + d y)
    (ca : ∀ x, c (a x) = x) (db : ∀ x, d (b x) = x)
    {F : s.Z → t.Z} (add : ∀ x y, F (x+y) = F x + F y)
    {k : Int} (pos : 0 < k) (ker : ∀ x, F x = 0 → k • x = 0)
    (y : t.Z) : ∃ x, F x = y := by
  rcases counts with both | ⟨tr,self⟩
  · exact both.onto add pos ker y
  let R := t.transit s a b
  have linear : ∀ x z, R (x+z) = R x + R z := t.transitAdd s ha hb
  have sum (x z) : F (R (x+z)) = F (R x) + F (R z) := by rw [linear,add]
  have kill (z) (e : F (R z) = 0) : (9*k) • z = 0 := by
    have eq : R (k • z) = 0 := by rw [mapCoeff linear,ker _ e]
    have comp : s.transit t c d (R (k • z)) = (9:Int) • (k • z) :=
      t.transitTwice s tr hc hd ca db _
    rw [IntModule.mul_zsmul,← comp,eq,mapZero (s.transitAdd t hc hd)]
  obtain ⟨z,hz⟩ := self.onto (F:=fun z => F (R z)) sum (k:=9*k) (by omega) kill y
  exact ⟨R z,hz⟩

#print axioms ofTarget
#print axioms onto

end CountInput
end ThetaIntersection
