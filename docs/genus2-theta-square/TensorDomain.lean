import AffinePoints
import Mathlib.LinearAlgebra.TensorProduct.Basis
import Mathlib.RingTheory.TensorProduct.Basic
import Mathlib.RingTheory.TensorProduct.Nontrivial

/-! Scalar extension of an integral algebra of K-valued functions. -/
noncomputable section
open scoped TensorProduct
namespace ThetaSquare.Affine
variable {K T : Type} [Field K] (A : Coord K T)
variable (B : Type) [CommRing B] [Algebra K B]

def specialize (t : T) : (A ⊗[K] B) →ₐ[K] B :=
  (Algebra.TensorProduct.lid K B).toAlgHom.comp
    (Algebra.TensorProduct.map (atPoint A t) (AlgHom.id K B))

theorem specialize_coeff {ι : Type} [DecidableEq ι] (b : Module.Basis ι K B)
    (x : A ⊗[K] B) (t : T) (i : ι) :
    b.repr (specialize A B t x) i =
      ((TensorProduct.equivFinsuppOfBasisRight b x) i).val t := by
  induction x using TensorProduct.inductionOn with
  | add x y a d =>
    rw [map_add,map_add,Finsupp.add_apply,a,d,map_add,Finsupp.add_apply]
    rfl
  | tmul x y =>
    rw [TensorProduct.equivFinsuppOfBasisRight_apply_tmul_apply]
    have w : specialize A B t (x ⊗ₜ[K] y) = x.val t • y := by
      simp only [specialize,AlgHom.comp_apply,Algebra.TensorProduct.map_tmul,
        AlgEquiv.coe_toAlgHom,Algebra.TensorProduct.lid_tmul]
      rfl
    rw [w,map_smul,Finsupp.smul_apply,smul_eq_mul,mul_comm]
    rfl

theorem nonzero_specialization {x : A ⊗[K] B} (h : x ≠ 0) :
    ∃ a : A, a ≠ 0 ∧ ∀ t, a.val t ≠ 0 → specialize A B t x ≠ 0 := by
  classical
  let b := Module.Free.chooseBasis K B
  let e := TensorProduct.equivFinsuppOfBasisRight (M := A) b
  have u : ∃ i, e x i ≠ 0 := by
    by_contra! a
    apply h
    exact e.injective (by rw [map_zero]; exact Finsupp.ext a)
  obtain ⟨i,n⟩ := u
  refine ⟨e x i,n,fun t ht m => ht ?_⟩
  exact (specialize_coeff A B b x t i).symm.trans (by rw [m,map_zero]; rfl)

theorem tensor_domain [IsDomain A] [IsDomain B] : IsDomain (A ⊗[K] B) := by
  have : NoZeroDivisors (A ⊗[K] B) := by
    constructor
    intro x y e
    by_contra! h
    obtain ⟨a,u,g⟩ := nonzero_specialization A B h.1
    obtain ⟨b,v,f⟩ := nonzero_specialization A B h.2
    apply mul_ne_zero u v
    apply Subtype.ext
    funext t
    have w := congrArg (specialize A B t) e
    rw [map_mul,map_zero] at w
    rcases mul_eq_zero.mp w with l | r
    · exact mul_eq_zero_of_left (by_contra fun n => g t n l) (b.val t)
    · exact mul_eq_zero_of_right (a.val t) (by_contra fun n => f t n r)
  obtain ⟨t⟩ : Nonempty T := by
    by_contra n
    exact (zero_ne_one : (0 : A) ≠ 1) (Subtype.ext (funext fun t => (n ⟨t⟩).elim))
  have : Nontrivial (A ⊗[K] B) := ⟨0,1,fun e => zero_ne_one (α := B) (by
    have m := congrArg (specialize A B t) e
    rwa [map_zero,map_one] at m)⟩
  exact NoZeroDivisors.to_isDomain (A ⊗[K] B)

end ThetaSquare.Affine
#print axioms ThetaSquare.Affine.tensor_domain
