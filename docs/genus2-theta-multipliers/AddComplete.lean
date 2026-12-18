import AddFinite

/-! At the double origin use opposite translations to enter finite charts. -/
namespace ThetaWitness.OrdinaryModel.Cubic.Addition
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v m c z r t N D : k} {P Q : Point a b}
open ThetaSections.Atlas
variable {X I : Type} {S : Patch k X I} {o : X} {f g : X → Point a b} {i j : Bool}
  {F G : X → k}

variable (h : CurveData a b)
include h

theorem mixedPair (p : Has S o f true) (q : Has S o g false) (eq : f o = .origin) :
    Good S o (fun w => plus h (f w) (g w)) := by
  have l := p.src
  let w := fun z => entry true false (f z)
  let s := fun z => entry true true (f z)
  let u := fun z => entry false false (g z)
  let v := fun z => entry false true (g z)
  let A := fun z => 1-v z*s z
  let r := fun z => (w z-u z*s z)*(A z)⁻¹
  let t := fun z => s z*(A z)⁻¹
  let C := fun z => r z*(3*u z*u z+a)-2*v z
  let E := fun z => 1-3*u z*r z*r z-C z*t z
  have zero : s o = 0 := by simp only [s,eq,entry]
  have zero' : w o = 0 := by simp only [w,eq,entry]
  have an : A o ≠ 0 := by unfold A; have := Field.zero_ne_one (α:=k); grind
  have rn : r o = 0 := by unfold r; grind
  have tn : t o = 0 := by unfold t; grind
  have en : E o ≠ 0 := by unfold E; have := Field.zero_ne_one (α:=k); grind
  have U := q.coords false
  have V := q.coords true
  have Y := p.coords true
  have af : Frac S o A := diff l (num l 1) (V.mul Y)
  have rf : Frac S o r := (diff l (p.coords false) (U.mul Y)).mul (af.inv an)
  have tf : Frac S o t := Y.mul (af.inv an)
  have b3 := (num l 3).mul U
  have cf : Frac S o C := diff l (rf.mul ((b3.mul U).add (num l a))) ((num l 2).mul V)
  have ef : Frac S o E := diff l (diff l (num l 1) ((b3.mul rf).mul rf)) (cf.mul tf)
  have df := cf.mul (ef.inv en)
  apply byView (i:=false) l (U.add (rf.mul df)) (minus l (V.add df))
  exact ((p.view.both q.view).both ((af.nonzero an).both (ef.nonzero en))).mono fun _ b =>
    mixed h b.1.1 b.1.2 rfl b.2.1 rfl rfl rfl rfl b.2.2 rfl

theorem translate (P Q T : Point a b) :
    plus h (plus h P T) (plus h Q (opp T)) = plus h P Q := by
  rw [assoc h,comm h Q (opp T),← assoc h T, inverse h]
  rfl

theorem atBoth (H : Closed k) (p : Good S o f) (q : Good S o g)
    (e : f o = .origin) (d : g o = .origin) :
    Good S o (fun w => plus h (f w) (g w)) := by
  obtain ⟨y,j⟩ := H.square (poly a b 0)
  let T : Point a b := .aff 0 y j
  have l := p.infinity e
  have r := q.infinity d
  have P := mixedPair h l ((Good.constant l.src T).finite (by simp [T])) e
  have Q := mixedPair h r ((Good.constant r.src (opp T)).finite (by simp [T,opp])) d
  have a1 := P.finite (by rw [e]; simp [plus,T])
  have a2 := Q.finite (by rw [d]; simp [plus,T,opp])
  have pair := finitePair h a1 a2
  simp only [translate] at pair
  exact pair

theorem everywhere (H : Closed k) (p : Good S o f) (q : Good S o g) :
    Good S o (fun w => plus h (f w) (g w)) := by
  by_cases e : f o = .origin
  · by_cases d : g o = .origin
    · exact atBoth h H p q e d
    exact mixedPair h (p.infinity e) (q.finite d) e
  by_cases d : g o = .origin
  · have pair := mixedPair h (q.infinity d) (p.finite e) d
    rw [show (fun w => plus h (f w) (g w)) = (fun w => plus h (g w) (f w))
      from funext fun _ => comm h _ _]
    exact pair
  exact finitePair h (p.finite e) (q.finite d)

#print axioms mixedPair
#print axioms translate
#print axioms atBoth
#print axioms everywhere
end
end ThetaWitness.OrdinaryModel.Cubic.Addition
