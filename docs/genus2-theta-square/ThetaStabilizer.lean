import RestrictionLaw
import GroupSquare

/-! Translation has trivial stabilizer on the theta line. A finite branch
point moves this line and fixes its tensor square. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open scoped MonoidalCategory MonObj
open Scheme.Modules

theorem theta_classes_injective : Function.Injective (thetaClass c) := by
  intro x y e
  apply theta_difference_injective c
  exact congrArg (· - thetaClass c 0) e

theorem theta_stabilizer (x a : Pic c) :
    Nonempty ((tPull c x).obj (thetaLine c a) ≅ thetaLine c a) ↔ x = 0 := by
  constructor
  · rintro ⟨e⟩
    have d : thetaClass c (x+a) = thetaClass c a :=
      (cartier_module_iff c _ _).mp ⟨(theta_translate c x a).symm ≪≫ e⟩
    exact add_right_cancel ((theta_classes_injective c d).trans (zero_add _).symm)
  rintro rfl
  have d : Nonempty (thetaLine c (0+a) ≅ thetaLine c a) := by rw [zero_add]; exact ⟨Iso.refl _⟩
  exact ⟨theta_translate c 0 a ≪≫ d.some⟩

theorem line_stabilizer (x : KPoints c) (a : Pic c)
    (L : (jacScheme c).Modules) (h : RankOne L)
    (theta : surfaceClasses c (lineClass L h) = thetaClass c a) :
    Nonempty ((pointPull c x).obj L ≅ L) ↔ x = 0 := by
  have u : Nonempty (L ≅ thetaLine c a) := by
    apply (lineClass_eq _ _ h (thetaLine_rank c a)).mp
    apply (surfaceClasses c).injective
    exact theta.trans (surfaceClasses_bundle c _).symm
  obtain ⟨d⟩ := u
  rw [pointPull_eq]
  let F := tPull c ((pointGroup c).symm x)
  have w := theta_stabilizer c ((pointGroup c).symm x) a
  rw [map_eq_zero_iff _ (pointGroup c).symm.injective] at w
  constructor
  · rintro ⟨g⟩
    exact w.mp ⟨F.mapIso d.symm ≪≫ g ≪≫ d⟩
  intro e
  exact ⟨F.mapIso d ≪≫ (w.mpr e).some ≪≫ d.symm⟩

theorem branch_counterexample (p : Aff c) (b : p.val.2 = 0) :
    let x := pointGroup c (addr c p)
    x ≠ 0 ∧ x+x = 0 ∧
      ¬ Nonempty ((pointPull c x).obj (thetaLine c 0) ≅ thetaLine c 0) ∧
      Nonempty ((pointPull c x).obj (thetaDouble c 0) ≅ thetaDouble c 0) := by
  let x := pointGroup c (addr c p)
  have n : x ≠ 0 := fun e => finite_ne c p ((pointGroup c).injective (e.trans (map_zero _).symm))
  have k : x+x = 0 := by
    have h := vertical c p
    rw [branch_fixed c b] at h
    exact (map_add (pointGroup c) _ _).symm.trans
      ((congrArg (pointGroup c) h).trans (map_zero _))
  exact ⟨n,k,fun e => n ((line_stabilizer c x 0 (thetaLine c 0) (thetaLine_rank c 0)
    (surfaceClasses_bundle c _)).mp e),group_two_fixed c x k⟩

theorem two_moves_theta :
    ∃ x : KPoints c, x ≠ 0 ∧ x+x = 0 ∧
      ¬ Nonempty ((pointPull c x).obj (thetaLine c 0) ≅ thetaLine c 0) ∧
      Nonempty ((pointPull c x).obj (thetaDouble c 0) ≅ thetaDouble c 0) := by
  obtain ⟨r,h⟩ := IsAlgClosed.exists_root c.f (by
    intro e
    have a := c.quintic
    simp [Polynomial.natDegree,e] at a)
  change c.f.eval r = 0 at h
  exact ⟨_,branch_counterexample c ⟨(r,0),by simp [h]⟩ rfl⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.line_stabilizer
#print axioms ThetaSquare.Quintic.two_moves_theta
