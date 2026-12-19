import JacobianPoints
import Mathlib.Algebra.Polynomial.Roots

noncomputable section
open Filter Topology Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem finite_polynomial {g : Aff c → K} (h : g ∈ finiteRing c) :
    ∃ z : R c, ∀ p, g p = atPoint c p z := by
  induction h using Algebra.adjoin_induction with
  | mem u e =>
    obtain ⟨j,rfl⟩ := e
    fin_cases j
    · exact ⟨i c X,fun p => by simp [atPoint,i]⟩
    · exact ⟨Y c,fun p => by simp [atPoint,Y]⟩
  | algebraMap k => exact ⟨i c (C k),fun p => by simp [atPoint,i]⟩
  | add _ _ _ _ h k =>
    obtain ⟨a,e⟩ := h
    obtain ⟨b,f⟩ := k
    exact ⟨a+b,fun p => by rw [Pi.add_apply,e,f,map_add]⟩
  | mul _ _ _ _ h k =>
    obtain ⟨a,e⟩ := h
    obtain ⟨b,f⟩ := k
    exact ⟨a*b,fun p => by rw [Pi.mul_apply,e,f,map_mul]⟩

theorem finite_fiber (t : K) : {p : Aff c | p.val.1 = t}.Finite := by
  classical
  by_cases h : ∃ p : Aff c, p.val.1 = t
  · obtain ⟨p,rfl⟩ := h
    apply ((Set.finite_singleton (conjugate c p)).insert p).subset
    intro q hq
    change q.val.1 = p.val.1 at hq
    have e : q.val.2 ^ 2 = p.val.2 ^ 2 := by rw [q.property,p.property,hq]
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp e with a|a
    · exact Or.inl (Subtype.ext (Prod.ext hq a))
    · exact Or.inr (show q = conjugate c p from Subtype.ext (Prod.ext hq a))
  · exact (Set.finite_empty.subset (fun q e => (h ⟨q,e⟩).elim))

theorem finite_zero (z : R c) (ne : z ≠ 0) : {p | atPoint c p z = 0}.Finite := by
  have h := finite_setOfPred_isRoot (mt (norm_zero_iff c z).mp ne)
  apply (h.preimage' (f := fun p : Aff c => p.val.1) (fun t _ => finite_fiber c t)).subset
  intro p e
  change (z.norm).eval p.val.1 = 0
  change z.re.eval p.val.1 + z.im.eval p.val.1 * p.val.2 = 0 at e
  simp only [QuadraticAlgebra.norm_def,zero_mul,add_zero,eval_sub,eval_mul,← p.property]
  rw [eq_neg_of_add_eq_zero_left e]
  ring

theorem affine_density (p : Aff c) : (cofinite : Filter (Aff c)) ≤ around (finiteRing c) p := by
  rintro S ⟨g,hg,ne,m⟩
  obtain ⟨z,h⟩ := finite_polynomial c hg
  have nz : z ≠ 0 := by intro e; simp [h,e] at ne
  apply mem_cofinite.mpr
  apply (finite_zero c z nz).subset
  intro q e
  change atPoint c q z = 0
  exact by_contra fun nq => e (m q (by rw [h]; exact nq))

end ThetaSquare.Quintic
