import LocalSpan
import Vanishing
import Mathlib.RingTheory.Nakayama

/-! A curve through a point of an affine surface. If a local pair of
parameters contains an equation in the prime of the curve, Nakayama
makes it a generator on a whole principal open. -/
noncomputable section
open Filter
namespace ThetaSquare.Affine
variable {K T : Type} [Field K] {A : Coord K T} {S : Set T} {x : T}

def Parameters (A : Coord K T) (x : T) (e t : T → K) : Prop :=
  ∀ f ∈ A, SpanAt A x e t (fun z => f z - f x)

structure Cuts (A : Coord K T) (S : Set T) (x : T) (e : T → K) : Prop where
  polynomial : e ∈ A
  zero : ∀ y ∈ S, e y = 0
  principal : ∃ d ∈ A, d x ≠ 0 ∧
    ∀ f ∈ A, (∀ y ∈ S, f y = 0) → ∃ a ∈ A, ∀ z, d z * f z = e z * a z

theorem Parameters.change {e t u v : T → K} (h : Parameters A x e t)
    (a : SpanAt A x u v e) (b : SpanAt A x u v t) : Parameters A x u v :=
  fun f hf => (h f hf).trans a b

theorem Parameters.clear {e t : A} (h : Parameters A x e.val t.val)
    (f : A) (m : f.val x = 0) :
    ∃ d a b : A, d.val x = 1 ∧ d * f = a * e + b * t := by
  obtain ⟨d,a,b,n,j⟩ := (h f.val f.property).clear
  let u := algebraMap K A (d.val x)⁻¹
  refine ⟨u*d,u*a,u*b,inv_mul_cancel₀ n,?_⟩
  have eq : d*f = a*e + b*t := by
    apply Subtype.ext
    funext z
    change d.val z * f.val z = a.val z * e.val z + b.val z * t.val z
    simpa only [m,sub_zero] using j z
  rw [mul_assoc,eq,mul_add,mul_assoc,mul_assoc]

theorem Parameters.principal [IsNoetherianRing A] {e t : A}
    (h : Parameters A x e.val t.val) (hx : x ∈ S)
    (i : (vanish A S).IsPrime) (proper : ∃ f : A, f.val x = 0 ∧ f ∉ vanish A S)
    (he : e ∈ vanish A S) (htx : t.val x = 0) : Cuts A S x e.val := by
  let I := vanish A S
  let M := vanish A {x}
  have ht : t ∉ I := by
    obtain ⟨f,hf,nf⟩ := proper
    obtain ⟨d,a,b,u,k⟩ := h.clear f hf
    intro jt
    have hd : d ∉ I := fun w => one_ne_zero (u.symm.trans (w x hx))
    apply nf
    refine (i.mem_or_mem (x := d) ?_).resolve_left hd
    rw [k]
    exact I.add_mem (I.mul_mem_left _ he) (I.mul_mem_left _ jt)
  have t0 : t ∈ M := by
    intro z hz
    obtain rfl : z = x := hz
    exact htx
  have inc : I ≤ Ideal.span {e} ⊔ M • I := by
    intro f hf
    obtain ⟨d,a,b,u,k⟩ := h.clear f (hf x hx)
    have g : b*t ∈ I := by
      rw [show b*t = d*f - a*e from by rw [k,add_sub_cancel_left]]
      exact I.sub_mem (I.mul_mem_left _ hf) (I.mul_mem_left _ he)
    have j : b ∈ I := (i.mem_or_mem g).resolve_right ht
    have z : 1-d ∈ M := by
      intro y hy
      obtain rfl : y = x := hy
      exact sub_eq_zero.mpr u.symm
    rw [Ideal.smul_eq_mul]
    exact Submodule.mem_sup.mpr ⟨a*e,Ideal.mem_span_singleton.mpr (dvd_mul_left _ _),
      t*b+(1-d)*f,(M*I).add_mem (Ideal.mul_mem_mul t0 j) (Ideal.mul_mem_mul z hf),
      by linear_combination -k⟩
  obtain ⟨d,g,w⟩ := Submodule.exists_sub_one_mem_and_smul_le_of_fg_of_le_sup
    (IsNoetherian.noetherian I) le_rfl inc
  have v : d.val x = 1 := sub_eq_zero.mp (g x rfl)
  refine ⟨e.property,he,d.val,d.property,v.trans_ne one_ne_zero,?_⟩
  intro f hf hS
  let F : A := ⟨f,hf⟩
  have j : d * F ∈ Ideal.span {e} := w (Submodule.smul_mem_pointwise_smul F d I hS)
  obtain ⟨a,eq⟩ := Ideal.mem_span_singleton.mp j
  exact ⟨a.val,a.property,fun z => congrArg (fun r : A => r.val z) eq⟩

end ThetaSquare.Affine
