import Plane

/-! A K-derivation of R with coefficients in a module on a second ring.
The action of R is through the specified ring map i. -/
noncomputable section
open Polynomial
namespace ThetaSquare
variable {K R S M : Type} [Field K] [CommRing R] [Ring S] [AddCommGroup M] [Module S M]

structure Along (k : K →+* R) (i : R →+* S) (d : R → M) : Prop where
  constant : ∀ a, d (k a) = 0
  add : ∀ x y, d (x+y) = d x + d y
  mul : ∀ x y, d (x*y) = i x • d y + i y • d x

namespace Along
variable {k : K →+* R} {i : R →+* S} {d : R → M}

theorem chain (h : Along k i d) (p : K[X] →+* R)
    (c : ∀ a, p (C a) = k a) (f : K[X]) :
    d (p f) = i (p (derivative f)) • d (p X) := by
  induction f using Polynomial.induction_on with
  | C a => rw [c,h.constant,derivative_C,map_zero,map_zero,zero_smul]
  | add f g a b => rw [map_add,h.add,a,b,map_add,map_add,map_add,add_smul]
  | monomial n a m =>
    rw [pow_succ,← mul_assoc,derivative_mul,derivative_X,mul_one,map_add,map_mul,
      map_add,add_smul,h.mul,m,← mul_smul,← map_mul,← map_mul,
      mul_comm X,add_comm]

theorem pull {T : Type} [CommRing T] (h : Along k i d)
    (l : K →+* T) (a : T →+* R) (e : ∀ b, a (l b) = k b) :
    Along l (i.comp a) (d ∘ a) where
  constant b := by rw [Function.comp_apply,e,h.constant]
  add x y := by simp only [Function.comp_apply,map_add,h.add]
  mul x y := by simp only [Function.comp_apply,RingHom.comp_apply,map_mul,h.mul]

end Along
namespace Plane
variable (f : K[X])

abbrev incl := algebraMap K[X] (A f)
abbrev base := algebraMap K (A f)
abbrev dxFactor := 2 * py f
abbrev dyFactor := incl f (derivative f)

theorem incl_C (a : K) : incl f (C a) = base f a :=
  ((eval_px f _).symm.trans (aeval_C _ _))

variable {i : A f →+* S} {d g : A f → M}

theorem derivative_relation (h : Along (base f) i d) :
    i (dxFactor f) • d (py f) = i (dyFactor f) • d (px f) := by
  have w := h.chain (incl f) (incl_C f) f
  rw [← eval_px,equation f |>.symm,pow_two,h.mul] at w
  rw [dxFactor,map_mul,map_ofNat,mul_smul,two_smul]
  exact w

theorem derivative_ext (h : Along (base f) i d) (k : Along (base f) i g)
    (x : d (px f) = g (px f)) (y : d (py f) = g (py f)) : d = g := by
  have a (p : K[X]) : d (incl f p) = g (incl f p) :=
    (h.chain (incl f) (incl_C f) p).trans ((congrArg (i (incl f (derivative p)) • ·) x).trans
      (k.chain (incl f) (incl_C f) p).symm)
  funext z
  obtain ⟨u,v⟩ := z
  rw [QuadraticAlgebra.mk_eq_add_smul_omega,Algebra.smul_def,h.add,k.add,h.mul,k.mul]
  rw [show d QuadraticAlgebra.omega = g QuadraticAlgebra.omega from y]
  exact congrArg₂ (· + ·) (a u) (congrArg (fun t => _ + _ • t) (a v))

end Plane
end ThetaSquare
#print axioms ThetaSquare.Plane.derivative_ext
