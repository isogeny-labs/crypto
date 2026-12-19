import FiniteDensity
import Avoidance

/-! Generation by ordinary finite points even after finitely many
abscissas have been removed. -/
noncomputable section
open Polynomial Set
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

theorem pair_away {S : Set (Pic c)} {B : Set (Aff c)} (s : S.Finite) (b : B.Finite) :
    ∃ a : Pic c, ∀ x ∈ S, ∃ p q : Aff c,
      p ∉ B ∧ q ∉ B ∧ addr c p + addr c q = x+a := by
  let F := ⋃ y ∈ S, (fun p => y - addr c p) '' B
  have h : F.Finite := s.biUnion fun y _ => b.image _
  obtain ⟨a,u⟩ := move_finite c (s.union h)
  refine ⟨a,fun x hx => ?_⟩
  obtain ⟨p,q,_,e⟩ := out_rep c (u _ (Or.inl hx))
  change addr c p + addr c q = x+a at e
  have k : ∀ t ∈ B, Outside c (x+a - addr c t) := by
    intro t ht
    rw [show x+a-addr c t = x-addr c t+a by abel]
    exact u _ (Or.inr (mem_biUnion hx ⟨t,ht,rfl⟩))
  refine ⟨p,q,fun m => ?_,fun m => ?_,e⟩
  · have j := k p m
    rw [← e,add_sub_cancel_left] at j
    exact j ⟨some q,rfl⟩
  have j := k q m
  rw [← e,add_sub_cancel_right] at j
  exact j ⟨some p,rfl⟩

theorem ordinary_generation {F : Set K} (h : F.Finite) (P : Pic c → Prop)
    (add : ∀ x y, P x → P y → P (x+y))
    (point : ∀ p : Aff c, p.val.1 ∉ F → p.val.2 ≠ 0 → P (addr c p)) (x : Pic c) : P x := by
  let B := {p : Aff c | p.val.1 ∈ F ∨ IsRoot c.f p.val.1}
  have m : B.Finite :=
    (h.union (finite_setOfPred_isRoot (leadingCoeff_ne_zero.mp (lead_ne c)))).preimage'
      (f := fun p : Aff c => p.val.1) (fun t _ => finite_fiber c t)
  obtain ⟨a,k⟩ := pair_away c ((finite_singleton (0 : Pic c)).insert x) m
  have good : ∀ p : Aff c, p ∉ B → P (addr c p) := by
    intro p n
    refine point p (fun t => n (.inl t)) fun e => n (.inr ?_)
    change c.f.eval p.val.1 = 0
    rw [← p.property,e,zero_pow (by decide : 2 ≠ 0)]
  obtain ⟨p,q,u,v,e⟩ := k x (by simp)
  obtain ⟨r,s,w,j,t⟩ := k 0 (by simp)
  have l := add _ _ (add _ _ (good p u) (good q v))
    (add _ _ (good (conjugate c r) w) (good (conjugate c s) j))
  rw [addr_bar,addr_bar,← neg_add,e,t,zero_add,add_neg_cancel_right] at l
  exact l

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.ordinary_generation
