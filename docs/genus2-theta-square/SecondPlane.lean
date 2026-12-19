import Reflected
import Mathlib.AlgebraicGeometry.Morphisms.Smooth
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem read_reflection (a : K[X]) (n : ℕ) (h : a.natDegree ≤ n) :
    readU c a = inc c (i c (reflect n a)) * recip c ^ n := by
  have d : (reflect n a).natDegree ≤ n := natDegree_reflect_le.trans (max_le le_rfl h)
  rw [reflect_scaled c _ n d,reflect_reflect]

theorem normal_unique (a b : K[X])
    (h : polyChart c a + polyChart c b * vChart c = 0) : a = 0 ∧ b = 0 := by
  let m := a.natDegree + b.natDegree
  have first : a.natDegree ≤ m+3 := by unfold m; omega
  have second : b.natDegree ≤ m := by unfold m; omega
  let z : R c := ⟨reflect (m+3) a,reflect m b⟩
  have e : inc c z * recip c ^ (m+3) = 0 := by
    have w : readU c a + readU c b * ordinate c = 0 := congrArg Subtype.val h
    rw [read_reflection c _ _ first,read_reflection c _ _ second,ordinate,
      mul_mul_mul_comm _ (recip c^m) (inc c (Y c)),← pow_add,← add_mul,
      ← map_mul,← map_add] at w
    rw [decompose c z]
    exact w
  have eq : z = 0 := IsFractionRing.injective (R c) (FF c)
    (((mul_eq_zero.mp e).resolve_right (pow_ne_zero _ (recip_ne c))).trans (map_zero _).symm)
  have r : reflect (m+3) a = 0 := congrArg QuadraticAlgebra.re eq
  have s : reflect m b = 0 := congrArg QuadraticAlgebra.im eq
  exact ⟨by simpa using congrArg (reflect (m+3)) r,by simpa using congrArg (reflect m) s⟩

local instance secondAlgebra : Algebra K (second c) := (scalarChart c).toAlgebra

theorem poly_eval : (aeval (uChart c)).toRingHom = polyChart c := by
  ext a
  · exact congrArg Subtype.val ((aeval_C (uChart c) a).trans (polyChart_C c a).symm)
  · exact congrArg Subtype.val ((aeval_X (uChart c)).trans (polyChart_X c).symm)

def evalSecond : Plane.A (reflect 6 c.f) →ₐ[K] second c :=
  Plane.evaluate _ (uChart c) (vChart c) ((chart_square c).trans
    (congrArg (fun h : K[X] →+* second c => h (reflect 6 c.f)) (poly_eval c).symm))

theorem evalSecond_apply (a b : K[X]) :
    evalSecond c ⟨a,b⟩ = polyChart c a + polyChart c b * vChart c := by
  rw [← poly_eval]
  rfl

def secondEquiv : Plane.A (reflect 6 c.f) ≃ₐ[K] second c := by
  refine AlgEquiv.ofBijective (evalSecond c) ⟨(injective_iff_map_eq_zero _).mpr ?_,?_⟩
  · rintro ⟨a,b⟩ h
    rw [evalSecond_apply] at h
    obtain ⟨rfl,rfl⟩ := normal_unique c a b h
    rfl
  · intro z
    obtain ⟨a,b,h⟩ := normalForm c z
    exact ⟨⟨a,b⟩,(evalSecond_apply c a b).trans h.symm⟩

theorem secondSmooth [CharZero K] [IsAlgClosed K] : RingHom.Smooth (scalarChart c) := by
  have : Algebra.Smooth K (Plane.A (reflect 6 c.f)) :=
    Plane.smooth _ (reflected_coprime c)
  exact RingHom.smooth_algebraMap.mpr (Algebra.Smooth.of_equiv (secondEquiv c))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.secondSmooth
