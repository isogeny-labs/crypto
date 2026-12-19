import PointAddition
import SurfaceIntegral
import Mathlib.AlgebraicGeometry.Group.Abelian

/-! The smooth integral powers in the category of schemes over the field. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory

abbrev OverK (K : Type) [Field K] := Over (Spec (CommRingCat.of K))
abbrev FieldPoint (T : OverK K) := 𝟙_ (OverK K) ⟶ T

def JObj : OverK K := Over.mk (jacBase c)

theorem jo_smooth : Smooth (JObj c).hom := jac_smooth c
theorem jo_proper : IsProper (JObj c).hom := jac_proper c
theorem jo_geo : GeometricallyIntegral (JObj c).hom := jac_geometrically_integral c
theorem jo_integral : AlgebraicGeometry.IsIntegral (JObj c).left := integral_surface c

omit [CharZero K] [IsAlgClosed K] in
theorem smooth_product (S T : OverK K) [Smooth S.hom] [Smooth T.hom] :
    Smooth (S ⊗ T).hom := by
  rw [Over.tensorObj_hom]
  infer_instance

omit [CharZero K] [IsAlgClosed K] in
theorem integral_product (S T : OverK K) [Smooth S.hom] [Smooth T.hom]
    [AlgebraicGeometry.IsIntegral S.left] [GeometricallyIntegral T.hom] :
    AlgebraicGeometry.IsIntegral (S ⊗ T).left := by
  have := LocallyOfFiniteType.isLocallyNoetherian S.hom
  rw [Over.tensorObj_left]
  infer_instance

def namedPoint (z : Pic c) : FieldPoint (JObj c) :=
  Over.homMk (rationalPoint c z).val (rationalPoint c z).property

def jClass (p : FieldPoint (JObj c)) : Pic c :=
  (rationalPoint c).symm ⟨p.left,Over.w p⟩

theorem jClass_named (z : Pic c) : jClass c (namedPoint c z) = z :=
  (rationalPoint c).symm_apply_apply z

theorem named_jClass (p : FieldPoint (JObj c)) : namedPoint c (jClass c p) = p :=
  Over.OverMorphism.ext (congrArg Subtype.val
    ((rationalPoint c).apply_symm_apply ⟨p.left,Over.w p⟩))

theorem jClass_injective : Function.Injective (jClass c) :=
  Function.LeftInverse.injective (named_jClass c)

attribute [local instance] jo_smooth jo_proper jo_geo jo_integral smooth_product integral_product

theorem jmap_ext {S : OverK K} [Smooth S.hom] [AlgebraicGeometry.IsIntegral S.left]
    {f g : S ⟶ JObj c}
    (h : ∀ p : FieldPoint S, jClass c (p ≫ f) = jClass c (p ≫ g)) :
    f = g := by
  apply Over.OverMorphism.ext
  apply separate S.hom (JObj c).hom (Over.w f) (Over.w g)
  intro p
  have a := jClass_injective c (h (Over.homMk p.val p.property))
  exact congrArg Over.Hom.left a

end ThetaSquare.Quintic
