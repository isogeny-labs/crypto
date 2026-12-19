import PlaneIdeal

/-! Principal ideals modulo one parameter. This works on the chart ring.
A multiplier of value one clears all denominators at the chosen point. -/
noncomputable section
open Filter Topology
namespace ThetaSquare.Affine
variable {K T : Type} [Field K] {A : Coord K T} {x : T} {e t : A}

theorem clear_generator [IsNoetherianRing A] (I : Ideal A)
    (v : e.val x = 0)
    (h : ∀ f ∈ I, ∃ d a b : A, d.val x = 1 ∧ b ∈ I ∧ d*f = t*a + e*b) :
    ∃ d : A, d.val x = 1 ∧ ∀ f ∈ I, ∃ a : A, d*f = t*a := by
  let M := vanish A {x}
  have m : e ∈ M := by
    intro y hy
    obtain rfl : y = x := hy
    exact v
  have inc : I ≤ Ideal.span {t} ⊔ M • I := by
    intro f hf
    obtain ⟨d,a,b,u,k,j⟩ := h f hf
    have z : 1 - d ∈ M := by
      intro y hy
      obtain rfl : y = x := hy
      exact sub_eq_zero.mpr u.symm
    rw [Ideal.smul_eq_mul]
    exact Submodule.mem_sup.mpr ⟨t*a,Ideal.mem_span_singleton.mpr (dvd_mul_right _ _),
      e*b+(1-d)*f,(M*I).add_mem (Ideal.mul_mem_mul m k) (Ideal.mul_mem_mul z hf),
      by linear_combination -j⟩
  obtain ⟨d,g,w⟩ := Submodule.exists_sub_one_mem_and_smul_le_of_fg_of_le_sup
    (IsNoetherian.noetherian I) le_rfl inc
  exact ⟨d,sub_eq_zero.mp (g x rfl),fun f hf =>
    Ideal.mem_span_singleton.mp (w (Submodule.smul_mem_pointwise_smul f d I hf))⟩

theorem Parameters.modulo [IsNoetherianRing A]
    (h : Parameters A x e.val t.val) (v : e.val x = 0)
    (I : Ideal A) (i : t ∈ I) :
    ∃ q ∈ I, ∀ f ∈ I, ∃ d a b : A, d.val x = 1 ∧ d*f = q*a + t*b := by
  induction I using WellFoundedGT.induction with
  | ind I ih =>
  by_cases n : ∀ f ∈ I, f.val x = 0
  case neg =>
    push Not at n
    obtain ⟨g,u,w⟩ := n
    let r := algebraMap K A (g.val x)⁻¹
    refine ⟨g,u,fun f _ => ⟨r*g,r*f,0,inv_mul_cancel₀ w,?_⟩⟩
    ring
  let J := I.colon {e}
  have le : I ≤ J := fun f hf => Submodule.mem_colon_singleton.mpr (I.mul_mem_right _ hf)
  have clear (f : A) (hf : f ∈ I) : ∃ d a b : A,
      d.val x = 1 ∧ a ∈ J ∧ d*f = e*a + t*b := by
    obtain ⟨d,a,b,u,k⟩ := h.clear f (n f hf)
    have w : a*e ∈ I := by
      rw [show a*e = d*f - b*t from by rw [k,add_sub_cancel_right]]
      exact I.sub_mem (I.mul_mem_left _ hf) (I.mul_mem_left _ i)
    exact ⟨d,a,b,u,Submodule.mem_colon_singleton.mpr w,by rw [k,mul_comm a,mul_comm b]⟩
  rcases le.eq_or_lt with r|r
  · obtain ⟨d,w,k⟩ := clear_generator (x := x) (t := t) I v (by
      intro f hf
      obtain ⟨d,a,b,u,g,l⟩ := clear f hf
      exact ⟨d,b,a,u,r.symm ▸ g,l.trans (add_comm _ _)⟩)
    refine ⟨0,I.zero_mem,fun f hf => ?_⟩
    obtain ⟨b,g⟩ := k f hf
    exact ⟨d,0,b,w,by rw [g,zero_mul,zero_add]⟩
  obtain ⟨q,u,w⟩ := ih J r (le i)
  refine ⟨q*e,Submodule.mem_colon_singleton.mp u,fun f hf => ?_⟩
  obtain ⟨d,a,b,v,g,l⟩ := clear f hf
  obtain ⟨d',a',b',v',l'⟩ := w a g
  refine ⟨d'*d,a',e*b'+d'*b,show d'.val x * d.val x = 1 by rw [v,v',one_mul],?_⟩
  linear_combination d' * l + e * l'

end ThetaSquare.Affine
#print axioms ThetaSquare.Affine.Parameters.modulo
