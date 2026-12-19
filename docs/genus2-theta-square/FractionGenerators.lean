import RelativeForms

/-! A comparison of relative derivations on chart generators extends
to all opens by the unit denominator rule. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
variable {K : Type} [Field K] {k : K →+* Ring (⊤ : X.Opens)}

variable {R : Type} [CommRing R] (φ : R →+* Ring U)

def LocalFractions : Prop :=
  ∀ V (i : V ≤ U) (s : Ring V) (x : V),
    ∃ W : X.Opens, ∃ j : W ≤ V, x.val ∈ W ∧ ∃ a b : R,
      IsUnit (remap (j.trans i) (φ b)) ∧
      remap (j.trans i) (φ b) * remap j s = remap (j.trans i) (φ a)

namespace RelativeD
variable (d : RelativeD k M) (e : RelativeD k N) (g : On M N U)

theorem factors_of_fractions (f : LocalFractions φ)
    (h : ∀ a, g.app U le_rfl (d.app U (φ a)) = e.app U (φ a)) :
    d.Factors e g := by
  have p (W : X.Opens) (j : W ≤ U) (a : R) :
      g.app W j (d.app W (remap j (φ a))) = e.app W (remap j (φ a)) := by
    rw [← d.natural,← e.natural,← g.natural le_rfl j,h]
  intro V i s
  apply local_ext
  intro x
  obtain ⟨W,j,hx,a,b,u,t⟩ := f V i s x
  refine ⟨W,j,hx,?_⟩
  rw [g.natural,d.natural,e.natural]
  have w := p W (j.trans i) a
  rw [← t,d.mul,e.mul,map_add,map_smul,map_smul,p] at w
  exact u.smul_left_cancel.mp (add_right_cancel w)

end RelativeD

theorem span_pair (a b x y : R) (h : a*x+b*y = 1) (s : Sec M U) :
    φ a • (φ x • s) + φ b • (φ y • s) = s := by
  rw [← mul_smul,← mul_smul,← add_smul,← map_mul,← map_mul,← map_add,h,map_one,one_smul]

theorem recover_first (a b x y : R) (h : a*x+b*y = 1) (v w : Sec M U)
    (e : φ x • w = φ y • v) :
    φ x • (φ a • v + φ b • w) = v := by
  rw [smul_add,← mul_smul,← mul_smul,← map_mul,← map_mul,mul_comm x a,mul_comm x b,
    map_mul,map_mul,mul_smul,mul_smul,e]
  exact span_pair φ a b x y h v

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.RelativeD.factors_of_fractions
