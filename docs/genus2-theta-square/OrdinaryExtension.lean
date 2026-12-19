import CartierSquare

/-! An affine law on classes is determined by ordinary pairs with distinct
abscissas. The proof works without dividing by any integer in the target. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Polynomial Set

omit [CharZero K] in
theorem third_ordinary (a b : K) : ∃ p : Aff c, p.val.1 ≠ a ∧ p.val.1 ≠ b ∧ p.val.2 ≠ 0 := by
  obtain ⟨x,h⟩ := (((finite_setOfPred_isRoot (nonzero c)).insert b).insert a).exists_notMem
  obtain ⟨p,rfl⟩ := affine_at c x
  refine ⟨p,fun e => h (.inl e),fun e => h (.inr (.inl e)),fun e => h (.inr (.inr ?_))⟩
  change c.f.eval p.val.1 = 0
  rw [← p.property,e]
  simp

theorem ordinary_constant {G : Type} [AddCommGroup G]
    (f : Pic c →+ G) (m : ∀ p q : Aff c, p.val.2 ≠ 0 → q.val.2 ≠ 0 →
      f (addr c p) = f (addr c q)) (x : Pic c) : f x = 0 := by
  let B := {p : Aff c | IsRoot c.f p.val.1}
  have b : B.Finite :=
    (finite_setOfPred_isRoot (nonzero c)).preimage' (f := fun p : Aff c => p.val.1)
      (fun t _ => finite_fiber c t)
  obtain ⟨a,w⟩ := pair_away c ((finite_singleton (0 : Pic c)).insert x) b
  have g (p : Aff c) (h : p ∉ B) : p.val.2 ≠ 0 := by
    intro e
    apply h
    change c.f.eval p.val.1 = 0
    rw [← p.property,e]
    simp
  obtain ⟨p,q,v,u,i⟩ := w x (by simp)
  obtain ⟨r,s,j,k,l⟩ := w 0 (by simp)
  have e : f (x+a) = f (0+a) := by
    rw [← i,← l,map_add,map_add,m p r (g p v) (g r j),m q s (g q u) (g s k)]
  rw [zero_add,map_add] at e
  exact add_right_cancel (e.trans (zero_add _).symm)

theorem affine_extension {G : Type} [AddCommGroup G]
    (f : Pic c →+ G) (k : G)
    (w : ∀ p q : Aff c, p.val.1 ≠ q.val.1 → p.val.2 ≠ 0 → q.val.2 ≠ 0 →
      f (-(pairSum c p q)) + k = 0) (x : Pic c) : f x + k = 0 := by
  have m (p q : Aff c) (a : p.val.2 ≠ 0) (b : q.val.2 ≠ 0) :
      f (addr c p) = f (addr c q) := by
    obtain ⟨r,i,j,t⟩ := third_ordinary c p.val.1 q.val.1
    have e := add_right_cancel ((w p r i.symm a t).trans (w q r j.symm b t).symm)
    change f (-(addr c p + addr c r)) = f (-(addr c q + addr c r)) at e
    rw [map_neg,map_neg,neg_inj,map_add,map_add] at e
    exact add_right_cancel e
  obtain ⟨p,_,o⟩ := ordinary_away c 0
  obtain ⟨q,n,g⟩ := ordinary_away c p.val.1
  have v := w p q n.symm o g
  simpa only [ordinary_constant c f m] using v

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.affine_extension
