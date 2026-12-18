import ScalarQuotient
import FrameCoeffs

/-! Transfer an open and all scalar sections on the same neighborhood. -/
namespace ThetaSections.Descent
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k X I : Type} [Field k] {C : Atlas.Patch k X I}
  {n m : Nat} {a b d : X → k} {f g : X → k → k}

open Atlas
variable {J : Type} {D : J → Patch k X I} {j : J} {q : X → X} {G U : X → Prop}

theorem chosen (c : Compatible D) (h : (space D).opened U) {x : X}
    (u : U x) (d : (D j).dom x) : Near (D j) x U := by
  obtain ⟨i,w,p,b,l⟩ := h x u
  exact (c.change x j i d b.1).near ⟨w,p,b,l⟩

theorem Transfer.scalar (p : Transfer (D j) q G) (c : Compatible D)
    (o : (space D).opened G) (t : ∀ z, G z → (D j).dom z)
    (s : ∀ z, G (q z) → (D j).dom z) (onto : ∀ y, ∃ z, q z = y)
    {y : X} (h : G y) : ScalarAt (space D) q y := by
  intro U op hy
  obtain ⟨z,rfl⟩ := onto y
  obtain ⟨w,r,b,l⟩ := chosen c op (show pre q U z from hy) (s z h)
  obtain ⟨A,B,_,pb,n,e⟩ := p z h w w r r b.2
  let V := fun x => G x ∧ B x ≠ 0
  have v : ∀ x, V x → Near (D j) x V := fun x hx =>
    (chosen c o hx.1 (t x hx.1)).both ((pb.frac (t x hx.1)).nonzero hx.2)
  refine ⟨V,fun x hx => ⟨j,v x hx⟩,⟨h,n⟩,?_,?_⟩
  · intro x hx
    apply Classical.byContradiction
    intro m
    have f := e x hx.1 1 (fun _ _ => (Semiring.one_mul _).symm)
    have g : A x = 0*B x := by
      apply e x hx.1
      intro i hi
      rw [Semiring.zero_mul]
      apply Classical.byContradiction
      intro nw
      exact m (hi ▸ (show U (q i) from l i ⟨s i (hi.symm ▸ hx.1),nw⟩))
    rw [Semiring.one_mul] at f
    rw [Semiring.zero_mul] at g
    exact hx.2 (f.symm.trans g)
  intro g hg x hx
  obtain ⟨i,rfl⟩ := onto x
  obtain ⟨_,a,d,pa,pd,w',pw,b',l'⟩ := onChart c (s i hx.1) hg (show pre q V i from hx)
  obtain ⟨F,L,pf,pl,n',e'⟩ := p i hx.1 _ _ (pw.mul pa) (pw.mul pd)
    (nonzeroMul.mpr ⟨b'.2,(l' i b').1⟩)
  refine asSection (v _ hx) ⟨F,L,pf,pl,?_⟩
  apply ((v _ hx).both ((pl.frac (t _ hx.1)).nonzero n')).mono
  intro y hy
  refine ⟨hy.2,(e' y hy.1.1 (g y) ?_).symm⟩
  intro j hj
  change w' j * a j = g y * (w' j * d j)
  by_cases k : w' j = 0
  · rw [k,Semiring.zero_mul,Semiring.zero_mul,Semiring.mul_zero]
  have m := (l' j ⟨s j (hj.symm ▸ hy.1.1),k⟩).2
  change g (q j) * d j = a j at m
  rw [hj] at m
  grind

#print axioms chosen
#print axioms Transfer.scalar
end
end ThetaSections.Descent
