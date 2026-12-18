import AddPatch

/-! The two line pairs cover the finite locus, including vertical tangencies. -/
namespace ThetaWitness.OrdinaryModel.Cubic.Addition
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v m c z r t N D : k} {P Q : Point a b}
open ThetaSections.Atlas
variable {X I : Type} {S : Patch k X I} {o : X} {f g : X → Point a b} {i j : Bool}
  {F G : X → k}

variable (h : CurveData a b)
include h

theorem finiteLine (p : Has S o f false) (q : Has S o g false)
    (n : Frac S o F) (d : Frac S o G) (ok : F o ≠ 0 ∨ G o ≠ 0)
    (l : ∀ w, linePair a (entry false false (f w)) (entry false true (f w))
      (entry false false (g w)) (entry false true (g w)) (F w) (G w)) :
    Good S o (fun w => plus h (f w) (g w)) := by
  have s := p.src
  have x := p.coords false
  have u := q.coords false
  have v := q.coords true
  by_cases nz : G o ≠ 0
  · have slope := n.mul (d.inv nz)
    have third := diff s (diff s (slope.mul slope) x) u
    have out := diff s (slope.mul (diff s u third)) v
    apply byView (i:=false) s third out
    exact ((p.view.both q.view).both (d.nonzero nz)).mono fun w b =>
      direct h b.1.1 b.1.2 (l w) b.2 rfl rfl
  have zero : G o = 0 := Classical.byContradiction nz
  have ne := ok.resolve_right nz
  have r := d.mul (n.inv ne)
  have B := diff s (num s 1) (((x.add u).mul r).mul r)
  let E := fun w =>
    let R := G w * (F w)⁻¹
    let J := 1 - (entry false false (f w) + entry false false (g w))*R*R
    entry false false (g w)*R*R - J - entry false true (g w)*R*R*R
  have e : Frac S o E := diff s (diff s ((u.mul r).mul r) B) (((v.mul r).mul r).mul r)
  have ee : E o ≠ 0 := by
    simp only [E,zero,Semiring.zero_mul,Semiring.mul_zero]
    have := Field.zero_ne_one (α:=k)
    grind
  have inv := e.inv ee
  apply byView (i:=true) s ((r.mul B).mul inv) (((r.mul r).mul r).mul inv)
  exact ((p.view.both q.view).both ((n.nonzero ne).both (e.nonzero ee))).mono fun w b =>
    reciprocal h b.1.1 b.1.2 (l w) b.2.1 rfl rfl rfl b.2.2

theorem finitePair (p : Has S o f false) (q : Has S o g false) :
    Good S o (fun w => plus h (f w) (g w)) := by
  have s := p.src
  have x := p.coords false
  have y := p.coords true
  have u := q.coords false
  have v := q.coords true
  rcases usable h p.view.here (entry false false (g o)) (entry false true (g o)) with e | e
  · exact finiteLine h p q (diff s y v) (diff s x u) e fun _ => .inl ⟨rfl,rfl⟩
  have K := (((x.mul x).add (x.mul u)).add (u.mul u)).add (num s a)
  exact finiteLine h p q K (y.add v) e fun _ => .inr ⟨rfl,rfl⟩

#print axioms finiteLine
#print axioms finitePair
end
end ThetaWitness.OrdinaryModel.Cubic.Addition
