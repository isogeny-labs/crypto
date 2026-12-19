import ChartGenerators
import AffinePoints

/-! The seven generators account for every geometric point of the affine algebra. -/
noncomputable section
open Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def generator (i : Fin 7) : datumRing c := ⟨_,coord_mem (fun i d => encode c d i) i⟩

instance datum_finite : Algebra.FiniteType K (datumRing c) :=
  Algebra.FiniteType.adjoin_of_finite (Set.finite_range _)

theorem generator_identity (x : K) :
    let g := generator c
    let r := algebraMap K (datumRing c)
    (g 0 + g 1 * r x + (r x)^2) *
      (g 4 + g 5 * r x + g 6 * (r x)^2 + r c.f.leadingCoeff * (r x)^3)
      + (g 2 + g 3 * r x)^2 = r (c.f.eval x) := by
  dsimp only
  apply Subtype.ext
  funext d
  have u : (quad (encode c d) * cube c (encode c d) + lin (encode c d) ^ 2).eval x =
      c.f.eval x := congrArg (Polynomial.eval x)
        ((affine_equations c _).mp ⟨d,rfl⟩)
  simp only [quad,lin,cube,eval_add,eval_mul,eval_C,eval_pow,eval_X] at u
  exact u

variable [CharZero K]

theorem datum_points : EnoughPoints (datumRing c) := by
  intro φ
  have : Infinite K := Infinite.of_injective (fun n : ℕ => (n : K)) Nat.cast_injective
  let z := fun i => φ (generator c i)
  have m : z ∈ Set.range (encode c) := by
    apply (affine_equations c z).mpr
    apply Polynomial.funext
    intro x
    have u := congrArg φ (generator_identity c x)
    simp only [map_add,map_mul,map_pow,AlgHom.commutes,Algebra.algebraMap_self_apply] at u
    simp only [quad,lin,cube,eval_add,eval_mul,eval_C,eval_pow,eval_X]
    exact u
  obtain ⟨d,h⟩ := m
  exact ⟨d,determined (fun i d => encode c d i) fun i => congrFun h i⟩

theorem datum_power [IsAlgClosed K] (I : Ideal (datumRing c)) (f : datumRing c)
    (v : ∀ d, (∀ a ∈ I, a.val d = 0) → f.val d = 0) :
    ∃ n : ℕ, f^n ∈ I :=
  (datum_points c).power I f v

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.datum_power
