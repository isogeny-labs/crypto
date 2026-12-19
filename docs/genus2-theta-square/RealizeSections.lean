import AffineValues
import PointGerms
import OpenExt

/-! A point rule taking values in an affine open comes from a
morphism if it pulls every coordinate back to a regular section. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}

local instance sub_finite (S : OverK K) [LocallyOfFiniteType S.hom] (U : S.left.Opens) :
    LocallyOfFiniteType (sub S U).hom :=
  inferInstanceAs (LocallyOfFiniteType (U.ι ≫ S.hom))

local instance sub_reduced (S : OverK K) [AlgebraicGeometry.IsReduced S.left]
    (U : S.left.Opens) : AlgebraicGeometry.IsReduced (sub S U).left :=
  inferInstanceAs (AlgebraicGeometry.IsReduced U.toScheme)

theorem from_sections [IsAlgClosed K] [LocallyOfFiniteType S.hom]
    [AlgebraicGeometry.IsReduced S.left] {U : S.left.Opens} {V : T.left.Opens}
    (m : atPoint p ∈ U) (v : IsAffineOpen V)
    (i : ∀ q, atPoint q ∈ U → atPoint (F q) ∈ V)
    (h : ∀ s : Γ(T.left, V), ∃ t : Γ(S.left, U), ∀ q (e : atPoint q ∈ U),
      openValue S.hom (toPoint S q) e t =
        openValue T.hom (toPoint T (F q)) (i q e) s) : MapAt F p := by
  choose f b using h
  have ext {a d : Γ(S.left, U)}
      (k : ∀ q (e : atPoint q ∈ U), openValue S.hom (toPoint S q) e a =
        openValue S.hom (toPoint S q) e d) : a = d :=
    openValue_ext S.hom fun r => k ((toPoint S).symm r)
  let φ : Γ(T.left, V) →+* Γ(S.left, U) := {
    toFun := f
    map_zero' := ext fun q e => by rw [b,map_zero,map_zero]
    map_one' := ext fun q e => by rw [b,map_one,map_one]
    map_add' := fun a d => ext fun q e => by rw [map_add,b,b,b,map_add]
    map_mul' := fun a d => ext fun q e => by rw [map_mul,b,b,b,map_mul] }
  let g : (sub S U).left ⟶ T.left := U.toSpecΓ ≫ Spec.map (CommRingCat.ofHom φ) ≫ v.fromSpec
  have e (t : FieldPoint (sub S U)) : t.left ≫ g = (F (t ≫ inc S U)).left := by
    let q := t ≫ inc S U
    have w : CommRingCat.ofHom φ ≫ CommRingCat.ofHom
        (openValue S.hom (toPoint S q) (mem_inc t)) =
        CommRingCat.ofHom (openValue T.hom (toPoint T (F q)) (i q (mem_inc t))) :=
      CommRingCat.hom_ext (RingHom.ext fun a => b a q (mem_inc t))
    let b₁ := CommRingCat.ofHom (openValue S.hom (toPoint S q) (mem_inc t))
    let b₂ := CommRingCat.ofHom (openValue T.hom (toPoint T (F q)) (i q (mem_inc t)))
    let l := CommRingCat.ofHom φ
    calc
      _ = (t.left ≫ U.toSpecΓ) ≫ Spec.map l ≫ v.fromSpec :=
        (Category.assoc t.left U.toSpecΓ _).symm
      _ = Spec.map b₁ ≫ Spec.map l ≫ v.fromSpec :=
        congrArg (· ≫ Spec.map l ≫ v.fromSpec) (spec_on_open t)
      _ = (Spec.map b₁ ≫ Spec.map l) ≫ v.fromSpec := (Category.assoc _ _ _).symm
      _ = Spec.map b₂ ≫ v.fromSpec :=
        congrArg (· ≫ v.fromSpec) ((Spec.map_comp l b₁).symm.trans (congrArg Spec.map w))
      _ = _ := from_values v (i q (mem_inc t))
  exact ⟨U,m,Over.homMk g (over_of_points (F := fun t => F (t ≫ inc S U)) g e),
    fun q => Over.OverMorphism.ext (e q)⟩

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.from_sections
