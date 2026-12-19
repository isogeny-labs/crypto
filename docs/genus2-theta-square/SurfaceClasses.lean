import SurfaceRecovery
import SchemeSquare
import ModulePic

/-! All line-bundle classes on the surface and their laws under tensor and pullback. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions

def surfaceBundle (D : Cartier c) : LineClasses (jacScheme c) :=
  lineClass (cartierModule c D) (cartierRank c D)

theorem surfaceBundle_surj : Function.Surjective (surfaceBundle c) := by
  intro a
  obtain ⟨⟨M,h⟩,rfl⟩ := Quotient.exists_rep a
  obtain ⟨D,⟨e⟩⟩ := surface_all_modules c M h
  exact ⟨D,(lineClass_eq _ M _ h).mpr ⟨e.symm⟩⟩

theorem surfaceBundle_eq (D E : Cartier c) :
    surfaceBundle c D = surfaceBundle c E ↔ divisorClass c D = divisorClass c E :=
  (lineClass_eq _ _ _ _).trans (cartier_module_iff c D E)

def surfaceClasses : LineClasses (jacScheme c) ≃ PicJ c where
  toFun a := divisorClass c (surfaceBundle_surj c a).choose
  invFun b := surfaceBundle c (class_onto c b).choose
  left_inv a := ((surfaceBundle_eq c _ _).mpr (class_onto c _).choose_spec).trans
    (surfaceBundle_surj c a).choose_spec
  right_inv b := ((surfaceBundle_eq c _ _).mp (surfaceBundle_surj c _).choose_spec).trans
    (class_onto c b).choose_spec

theorem surfaceClasses_bundle (D : Cartier c) :
    surfaceClasses c (surfaceBundle c D) = divisorClass c D :=
  (surfaceBundle_eq c _ D).mp (surfaceBundle_surj c _).choose_spec

theorem rank_iso {X : Scheme.{0}} {M N : X.Modules} (e : M ≅ N) (h : RankOne N) :
    RankOne M := by
  intro p
  obtain ⟨W,m,⟨a⟩⟩ := h p
  exact ⟨W,m,⟨(Scheme.Modules.restrictFunctor W.ι).mapIso e ≪≫ a⟩⟩

theorem tensor_law (M N : (jacScheme c).Modules) (m : RankOne M) (n : RankOne N)
    (P : TensorObject M N) :
    ∃ h : RankOne P.obj, surfaceClasses c (lineClass P.obj h) =
      surfaceClasses c (lineClass M m) + surfaceClasses c (lineClass N n) := by
  obtain ⟨D,⟨e⟩⟩ := surface_all_modules c M m
  obtain ⟨E,⟨f⟩⟩ := surface_all_modules c N n
  let t := tensorIso P.universal (cartierTensor c D E) e f
  let h := rank_iso t (cartierRank c _)
  have p : lineClass P.obj h = surfaceBundle c (D*E) := (lineClass_eq _ _ _ _).mpr ⟨t⟩
  have a : lineClass M m = surfaceBundle c D := (lineClass_eq _ _ _ _).mpr ⟨e⟩
  have b : lineClass N n = surfaceBundle c E := (lineClass_eq _ _ _ _).mpr ⟨f⟩
  exact ⟨h,by rw [p,a,b,surfaceClasses_bundle,surfaceClasses_bundle,surfaceClasses_bundle,class_mul]⟩

theorem pull_law (M : (jacScheme c).Modules) (m : RankOne M)
    {t : Pic c ≃ₜ Pic c} (a : BiRegular c t) :
    let Q := (Scheme.Modules.pullback (a.iso c).hom).obj M
    ∃ h : RankOne Q, surfaceClasses c (lineClass Q h) =
      a.onPic c (surfaceClasses c (lineClass M m)) := by
  obtain ⟨D,⟨e⟩⟩ := surface_all_modules c M m
  let P := Scheme.Modules.pullback (a.iso c).hom
  let f := P.mapIso e ≪≫ a.pullIso c D
  let h := rank_iso f (cartierRank c _)
  have p : lineClass (P.obj M) h = surfaceBundle c (a.onData c D) :=
    (lineClass_eq _ _ _ _).mpr ⟨f⟩
  have q : lineClass M m = surfaceBundle c D := (lineClass_eq _ _ _ _).mpr ⟨e⟩
  exact ⟨h,by rw [p,q,surfaceClasses_bundle,surfaceClasses_bundle,class_pull]⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.surfaceClasses
#print axioms ThetaSquare.Quintic.tensor_law
#print axioms ThetaSquare.Quintic.pull_law
