import ThetaIdeal
import BundleRestriction
import SectionMorphism

/-! The inverse theta line as an actual subsheaf of the structure sheaf. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Opposite ThetaSquare.Functions Scheme.Modules
variable (a : Pic c)

def idealLine := cartierModule c (thetaData c a)⁻¹

theorem theta_regular (U : JOpen c) (s : surfaceSections c (thetaData c a)⁻¹ U) :
    s.val ∈ ringOn (surfaceRing c) U := by
  apply (on_classical c U s.val s.property.1).mpr
  intro z h
  have k := s.property.2 z h
  rw [cartierGerm,factor_inv] at k
  have d := ((theta_frame c a z).good c).mul c k
  rwa [mul_inv_cancel_left₀ (factor_ne c _ _)] at d

def regularPart (U : JOpen c) (s : surfaceSections c (thetaData c a)⁻¹ U) :
    ringOn (surfaceRing c) U := ⟨s.val,theta_regular c a U s⟩

def idealInclusion : idealLine c a ⟶ trivial (jacScheme c) where
  val := {
    app V := ModuleCat.ofHom (R := (jacScheme c).ringCatSheaf.obj.obj V) (X := (idealLine c a).val.obj V)
      (Y := (trivial (jacScheme c)).val.obj V) {
        toFun := regularPart c a V.unop
        map_add' := fun _ _ => rfl
        map_smul' := fun _ _ => rfl }
    naturality _ := by
      apply ModuleCat.hom_ext
      apply LinearMap.ext
      exact fun _ => rfl }

theorem inclusion_mono : Mono (idealInclusion c a) := by
  constructor
  intro A f g e
  apply Sections.map_ext
  intro V s
  have d : evalHom (idealInclusion c a) V (evalHom f V s) =
      evalHom (idealInclusion c a) V (evalHom g V s) :=
    congrArg (fun h => evalHom h V s) e
  exact Subtype.ext (congrArg (fun z : ringOn (surfaceRing c) V => z.val) d)

theorem inclusion_image (V : (jacScheme c).Opens) (s : Γ(jacScheme c, V)) :
    (∃ t, evalHom (idealInclusion c a) V t = s) ↔
      s ∈ RingHom.ker ((shiftedAbel c a).app V).hom := by
  refine Iff.trans ?_ (ideal_sections c a (U := V) s).symm
  constructor
  · rintro ⟨t,rfl⟩
    exact (show surfaceSections c (thetaData c a)⁻¹ V from t).property
  intro h
  exact ⟨(⟨_,h⟩ : surfaceSections c (thetaData c a)⁻¹ V),rfl⟩

def restrictedIdeal := (pullback (abelMap c)).obj (idealLine c a)
def restrictionMap : restrictedIdeal c a ⟶ trivial (scheme c) :=
  Sections.pulledMap (abelMap c) (idealInclusion c a)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.inclusion_mono
#print axioms ThetaSquare.Quintic.inclusion_image
