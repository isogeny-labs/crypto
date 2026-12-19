import AbelIncrement

/-! Regularity across the origin and realization of the pointed
extension as a homomorphism of group schemes. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
attribute [local instance] jo_proper jo_integral
attribute [local instance] co_smooth co_proper co_integral co_geo smooth_product
  integral_product proper_prod
attribute [local instance] jo_smooth jo_geo
variable {A : OverK K} [GrpObj A] [IsCommMonObj A]
variable (h : CObj c ⟶ A) (w : readC c h none = 1)
variable [LocallyOfFiniteType A.hom] [IsSeparated A.hom]

include w in
theorem symmetric_regular (p : FieldPoint (JObj c)) :
    MapAt (symmetricRule c h ∘ jClass c) p := by
  obtain ⟨b,t⟩ := (gen_out c (jClass c p)).exists
  have j : jClass c (p ≫ shiftJ c b) ≠ 0 := by
    rw [shift_point,add_comm]
    exact Outside.ne_zero c t
  have a := (regular_away c h j).pre (shiftJ c b)
  apply (a.div (map_const (symmetricRule c h b) p)).congr
  exact Eventually.of_forall fun x => by
    simp only [Function.comp_apply,shift_point,symmetric_add c h w,mul_div_cancel_right]

theorem named_add (x y : Pic c) :
    namedPoint c (x+y) = namedPoint c x * namedPoint c y :=
  congrArg Additive.toMul ((pointGroup c).map_add x y)

include w in
theorem extension_hom (g : JObj c ⟶ A)
    (e : ∀ p : FieldPoint (JObj c), p ≫ g = symmetricRule c h (jClass c p)) :
    IsMonHom g := by
  constructor
  · change namedPoint c 0 ≫ g = _
    rw [e,jClass_named,symmetric_zero,MonObj.one_eq_one]
  · apply kext
    intro p
    obtain ⟨x,y,rfl⟩ : ∃ x y, lift x y = p := ⟨_,_,pair_id p⟩
    rw [← Category.assoc,← Category.assoc,lift_map]
    change (x*y) ≫ g = (x ≫ g) * (y ≫ g)
    rw [e,e,e,jClass_mul,symmetric_add c h w]

include w in
theorem exists_extension :
    ∃ g : JObj c ⟶ A, IsMonHom g ∧ abelOver c ≫ g = h := by
  obtain ⟨g,e⟩ := KPoints.realize (symmetric_regular c h w)
  refine ⟨g,extension_hom c h w g e,?_⟩
  apply kext
  intro p
  obtain ⟨x,rfl⟩ := (nameC c).surjective p
  rw [← Category.assoc,abel_named,e,Function.comp_apply,jClass_named,symmetric_abel c h w]
  rfl

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.exists_extension
