import BackForms

/-! The coefficient of the rational differential of a regular function
belongs to the local lattice at every point of the completed curve. -/
noncomputable section
open Polynomial AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
open ThetaSquare.Sections
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra

private theorem quotient_calc {L : Type} [Field L] {a b d z w v : L}
    (n : b ≠ 0) (e : a*w = b*d + z*(v*w)) :
    d = w * (b⁻¹ * (a - z*v)) := by
  apply mul_left_cancel₀ n
  rw [mul_left_comm b w,← mul_assoc b, mul_inv_cancel₀ n,one_mul]
  linear_combination -e

theorem FormChart.regular_diff {U : (scheme c).Opens} (B : FormChart c U)
    (x : scheme c) (hx : x ∈ U) (r : FF c) (h : r ∈ stalkRing c x) :
    germ c (canonicalPatch c) x (diff c r) := by
  obtain ⟨a,b,u,t⟩ := B.fraction x hx r h
  have e := (diff_along c).product (B.p b) r
  rw [t,B.scaled,B.scaled] at e
  rw [quotient_calc u.1 e]
  apply (B.test x hx _).mp
  apply (structure_test c _ _).mp
  exact (stalkRing c x).mul_mem u.2 ((stalkRing c x).sub_mem (B.regular _ x hx)
    ((stalkRing c x).mul_mem h (B.regular _ x hx)))

variable [CharZero K] [IsAlgClosed K]

theorem form_cover (x : scheme c) :
    ∃ U : (scheme c).Opens, x ∈ U ∧ Nonempty (FormChart c U) := by
  have h : x ∈ firstOpen c ⊔ secondOpen c := by rw [chart_union]; exact Opens.mem_top _
  exact h.elim (fun e => ⟨_,e,⟨frontForms c⟩⟩) (fun e => ⟨_,e,⟨backForms c⟩⟩)

theorem diff_regular (x : scheme c) (r : FF c) (h : r ∈ stalkRing c x) :
    germ c (canonicalPatch c) x (diff c r) := by
  obtain ⟨_,e,⟨B⟩⟩ := form_cover c x
  exact B.regular_diff c _ e _ h

def dSection (U : (scheme c).Opens) (s : Γ(scheme c, U)) : Sections.Sec (forms c) U :=
  show moduleSection c (canonicalPatch c) U from
    ⟨fun x => diff c (s.val x),fun p q => congrArg (diff c) (s.property.1 p q),
      fun x => diff_regular c _ _ (s.property.2 x)⟩

omit [CharZero K] [IsAlgClosed K] in
theorem form_ext {U : (scheme c).Opens} (s t : Sections.Sec (forms c) U)
    (h : ∀ x : U,
      (show moduleSection c (canonicalPatch c) U from s).val x =
      (show moduleSection c (canonicalPatch c) U from t).val x) : s = t :=
  Subtype.ext (funext h)

def differential : RelativeD (scalars c) (forms c) where
  app := dSection c
  constant _ a := form_ext c _ _ fun _ => (diff_along c).constant a
  add U r s := form_ext c _ _ fun x => (diff_along c).add
    ((show Γ(scheme c, U) from r).val x) ((show Γ(scheme c, U) from s).val x)
  mul U r s := form_ext c _ _ fun x => (diff_along c).product
    ((show Γ(scheme c, U) from r).val x) ((show Γ(scheme c, U) from s).val x)
  natural _ _ := rfl

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.differential
