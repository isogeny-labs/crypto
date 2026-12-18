import ProductPair
import ProductCharts

/-! The transition between the affine and the origin charts divides by
    the second coordinate in either direction. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind ThetaSections.Atlas
noncomputable section
variable {k : Type} [Field k] {a b : k}

theorem inverseFacts {t : k} (n : t ≠ 0) : t⁻¹ ≠ 0 ∧ (t⁻¹)⁻¹ = t := by
  have u := Field.mul_inv_cancel n
  have v := (nonzeroMul.mp (show t*t⁻¹ ≠ 0 by rw [u]; exact Ne.symm Field.zero_ne_one)).2
  have := Field.mul_inv_cancel v
  exact ⟨v,by grind⟩

theorem overlap (P : Point a b) {i j : Bool} (ne : i ≠ j) (hi : onPatch i P) :
    onPatch j P ↔ entry i true P ≠ 0 := by
  cases i <;> cases j <;> try contradiction
  · cases P with
    | origin => exact False.elim hi
    | aff _ _ _ => exact Iff.rfl
  · cases P with
    | origin => simp [onPatch,entry]
    | aff _ _ _ => exact ⟨fun _ => (inverseFacts hi).1,fun _ => True.intro⟩

theorem transition (P : Point a b) {i j : Bool} (ne : i ≠ j)
    (hi : onPatch i P) (hj : onPatch j P) (l : Bool) :
    entry j l P = (if l then 1 else entry i false P) * (entry i true P)⁻¹ := by
  cases i <;> cases j <;> try contradiction
  · cases P with
    | origin => exact False.elim hi
    | aff _ _ _ => cases l <;> simp [entry,Semiring.one_mul]
  · cases P with
    | origin => exact False.elim hj
    | aff x y _ =>
      change y ≠ 0 at hi
      cases l <;> simp only [entry, (inverseFacts hi).2,Semiring.mul_assoc,
        Field.inv_mul_cancel hi,Semiring.mul_one,Semiring.one_mul, Bool.false_eq_true, ite_false,ite_true]

theorem localChange {X I : Type} {c : Patch k X I} {z : X} {i : Bool}
    {f : X → Point a b} (j : Bool)
    (d : ThetaSections.Atlas.Near c z (fun w => onPatch i (f w)))
    (s : ∀ l, Frac c z (fun w => entry i l (f w))) (h : onPatch j (f z)) :
    ThetaSections.Atlas.Near c z (fun w => onPatch j (f w)) ∧
      ∀ l, Frac c z (fun w => entry j l (f w)) := by
  by_cases e : i = j
  · subst j; exact ⟨d,s⟩
  have n := (overlap _ e d.here).mp h
  have t := d.both ((s true).nonzero n)
  have b := t.mono (V:=fun w => onPatch j (f w)) fun _ p =>
    (overlap _ e p.1).mpr p.2
  refine ⟨b,fun l => ?_⟩
  have num : Frac c z (fun w => if l then 1 else entry i false (f w)) := by
    cases l
    · exact s false
    obtain ⟨_,_,p,_⟩ := d
    exact (ThetaSections.Atlas.Poly.const 1).frac p.1
  exact (num.mul ((s true).inv n)).agree
    ((d.both b).mono fun _ p => (transition _ e p.1 p.2 l).symm)

#print axioms inverseFacts
#print axioms overlap
#print axioms transition
#print axioms localChange
end
end ThetaWitness.OrdinaryModel.Cubic

namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
open ThetaSections.Atlas
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] (h : FieldData k)

theorem compatible : Compatible (patches h) where
  cover z := by
    obtain ⟨i,d⟩ := covers z.x
    obtain ⟨j,e⟩ := covers (across h z.y)
    exact ⟨(i,j),d,e⟩
  change z i j s t := by
    have a := localChange (i:=i.1) (f:=fun w : Axes (Points h) => w.x) j.1
      ((neighborhood s).mono fun _ b => b.1)
      (fun l => (Atlas.Poly.var (c:=patches h i) (false,l)).frac s) t.1
    have b := localChange (i:=i.2) (f:=fun w : Axes (Points h) => across h w.y) j.2
      ((neighborhood s).mono fun _ b => b.2)
      (fun l => (Atlas.Poly.var (c:=patches h i) (true,l)).frac s) t.2
    refine ⟨s,a.1.both b.1,?_⟩
    rintro ⟨_ | _,l⟩
    · exact a.2 l
    exact b.2 l

def four := Atlas.space (Atlas.prod (patches h) (patches h))

theorem pairReg {f g : Axes (Points h) → Axes (Points h)}
    (p : Regular (productSpace h) (productSpace h) f)
    (q : Regular (productSpace h) (productSpace h) g) :
    Regular (productSpace h) (four h) (fun w => (f w,g w)) :=
  pairing (compatible h) p q

theorem fourReg {f g : Axes (Points h) × Axes (Points h) → Axes (Points h)}
    (p : Regular (four h) (productSpace h) f)
    (q : Regular (four h) (productSpace h) g) :
    Regular (four h) (four h) (fun w => (f w,g w)) :=
  pairing ((compatible h).prodSpace (compatible h)) p q

#print axioms compatible
#print axioms pairReg
#print axioms fourReg
end
end ThetaWitness.OrdinaryModel.Example.Geometric
