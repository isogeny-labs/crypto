import LocalPrincipal

/-! Every nonmaximal prime on a chart with a pair of local parameters
has one generator near the point. -/
noncomputable section
open Filter Topology
namespace ThetaSquare.Affine
variable {K T : Type} [Field K] {A : Coord K T} {x : T} {e t : A}
variable {S : Set T}

theorem Parameters.cut_of_avoid [IsNoetherianRing A]
    (h : Parameters A x e.val t.val) (v : e.val x = 0) (w : t.val x = 0)
    (a : (vanish A S).IsPrime) (n : t ∉ vanish A S) :
    ∃ g, Cuts A S x g := by
  let I := vanish A S
  let J := I ⊔ Ideal.span {t}
  obtain ⟨q,hq,k⟩ := h.modulo v J ((show Ideal.span {t} ≤ J from le_sup_right) (Ideal.subset_span (by simp)))
  obtain ⟨r,u,s,b,l⟩ := Submodule.mem_sup.mp hq
  obtain ⟨y,rfl⟩ := Ideal.mem_span_singleton.mp b
  have g (f : A) (hf : f ∈ I) :
      ∃ d a b : A, d.val x = 1 ∧ b ∈ I ∧ d*f = r*a + t*b := by
    obtain ⟨d,p,z,m,o⟩ := k f ((show I ≤ J from le_sup_left) hf)
    have j : d*f = r*p+t*(y*p+z) := by rw [o,← l]; ring
    have z' : t*(y*p+z) ∈ I := by
      rw [show t*(y*p+z) = d*f-r*p from by rw [j,add_sub_cancel_left]]
      exact I.sub_mem (I.mul_mem_left _ hf) (I.mul_mem_right _ u)
    exact ⟨d,p,_,m,(a.mem_or_mem z').resolve_left n,j⟩
  obtain ⟨d,m,j⟩ := clear_generator I w g
  refine ⟨r.val,r.property,u,d.val,d.property,m.trans_ne one_ne_zero,?_⟩
  intro f hf v
  obtain ⟨p,k⟩ := j ⟨f,hf⟩ v
  exact ⟨p.val,p.property,fun z => congrArg (fun h : A => h.val z) k⟩

theorem Parameters.curve_cut [IsNoetherianRing A]
    (h : Parameters A x e.val t.val) (v : e.val x = 0) (w : t.val x = 0)
    (hx : x ∈ S) (a : (vanish A S).IsPrime)
    (proper : ∃ f : A, f.val x = 0 ∧ f ∉ vanish A S) :
    ∃ g, Cuts A S x g := by
  by_cases n : t ∈ vanish A S
  · have b := h.change (SpanAt.right A x t.val e.val) (SpanAt.left A x t.val e.val)
    exact ⟨_,Parameters.principal (e := t) (t := e) b hx a proper n v⟩
  exact h.cut_of_avoid v w a n

end ThetaSquare.Affine
#print axioms ThetaSquare.Affine.Parameters.curve_cut
