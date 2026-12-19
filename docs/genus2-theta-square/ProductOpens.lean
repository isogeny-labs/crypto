import AffineGenerate

/-! Affine products and their classical points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open Limits

def rectangle {S T : OverK K} (U : S.left.Opens) (V : T.left.Opens) :
    (S ⊗ T).left.Opens := (fst S T).left ⁻¹ᵁ U ⊓ (snd S T).left ⁻¹ᵁ V

theorem rectangle_affine {U : S.left.Opens} {V : T.left.Opens} (u : IsAffineOpen U)
    (v : IsAffineOpen V) : IsAffineOpen (rectangle (S := S) (T := T) U V) := by
  have : IsAffine U.toScheme := u
  have : IsAffine V.toScheme := v
  let d := pullback.map (U.ι ≫ S.hom) (V.ι ≫ T.hom) S.hom T.hom
    U.ι V.ι (𝟙 _) (Category.comp_id _) (Category.comp_id _)
  have e : rectangle (S := S) (T := T) U V = d.opensRange := by
    apply Opens.ext
    change _ = Set.range d
    simp [d,rectangle,Scheme.Pullback.range_map,Over.fst_left,Over.snd_left]
  rw [e]
  exact isAffineOpen_opensRange d

theorem mem_rectangle {U : S.left.Opens} {V : T.left.Opens} {z : FieldPoint (S ⊗ T)} :
    atPoint z ∈ rectangle (S := S) (T := T) U V ↔
      atPoint (z ≫ fst _ _) ∈ U ∧ atPoint (z ≫ snd _ _) ∈ V := by
  rw [at_comp,at_comp]
  rfl

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.rectangle_affine
