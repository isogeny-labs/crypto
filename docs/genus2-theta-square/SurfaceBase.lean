import SurfaceScheme
import StructureMap
import Mathlib.AlgebraicGeometry.Morphisms.FiniteType

/-! Structure map of the surface and its affine open immersions over K. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Functions

theorem constant_mem (a : K) (p : Surface c) : constantJ c a ∈ surfaceRing c p :=
  ⟨_,p.irr.nonempty.choose_spec,(rep_const c _ a).good c⟩

def constantsJ (U : Opens (Surface c)) : K →+* ringOn (surfaceRing c) U where
  toFun a := ⟨fun _ => constantJ c a,fun _ _ => rfl,fun p => constant_mem c a p.val⟩
  map_one' := rfl
  map_mul' _ _ := rfl
  map_zero' := rfl
  map_add' _ _ := rfl

def jacBase : jacScheme c ⟶ Spec (CommRingCat.of K) :=
  toField (X := SurfaceCat c) (surfaceRing c) (genericJ c) (affine_surface c) (constantsJ c ⊤)

def jacOpen (b : Pic c) : (jacScheme c).Opens :=
  ⟨Set.range (surfaceChart c b),(surface_embedding c b).isOpen_range⟩

theorem jacOpen_cover : iSup (jacOpen c) = ⊤ := by
  apply top_unique
  intro p _
  obtain ⟨b,e⟩ := surface_cover c p
  exact (le_iSup (jacOpen c) b : jacOpen c b ≤ _) e

def jacWindow (b : Pic c) : Spec (CommRingCat.of (datumRing c)) ≅ (jacOpen c b).toScheme :=
  let := chartAlgebra c b
  let := chart_fraction_field c b
  window (X := SurfaceCat c) (surfaceRing c) (genericJ c) (affine_surface c) (jacOpen c b)
    (surface_embedding c b).isEmbedding.toHomeomorph (surface_chart_ring c b)

def enterJac (b : Pic c) : Spec (CommRingCat.of (datumRing c)) ⟶ jacScheme c :=
  (jacWindow c b).hom ≫ (jacOpen c b).ι

instance enterJac_open (b : Pic c) : IsOpenImmersion (enterJac c b) := by
  unfold enterJac
  infer_instance

theorem enterJac_apply (b : Pic c) (P : PrimeSpectrum (datumRing c)) :
    enterJac c b P = surfaceChart c b P := rfl

theorem enterJac_over (b : Pic c) :
    enterJac c b ≫ jacBase c = Spec.map (CommRingCat.ofHom (algebraMap K (datumRing c))) := by
  let := chartAlgebra c b
  have := chart_fraction_field c b
  exact enter_over (X := SurfaceCat c) (surfaceRing c) (genericJ c) (affine_surface c) (constantsJ c ⊤) (jacOpen c b)
    (surface_embedding c b).isEmbedding.toHomeomorph (surface_chart_ring c b)
    (algebraMap K (datumRing c)) (fun a _ => ((embedAt c b).commutes a).symm)

theorem jac_local {P : MorphismProperty Scheme.{0}} [IsZariskiLocalAtSource P]
    (w : P (Spec.map (CommRingCat.ofHom (algebraMap K (datumRing c))))) : P (jacBase c) := by
  refine IsZariskiLocalAtSource.of_iSup_eq_top (jacOpen c) (jacOpen_cover c) fun b => ?_
  rw [← P.cancel_left_of_respectsIso (jacWindow c b).hom,← Category.assoc]
  change P (enterJac c b ≫ jacBase c)
  rw [enterJac_over]
  exact w

theorem surface_finiteType : LocallyOfFiniteType (jacBase c) := by
  apply jac_local c (P := (show MorphismProperty Scheme.{0} from @LocallyOfFiniteType))
  exact (HasRingHomProperty.Spec_iff (P := (show MorphismProperty Scheme.{0} from @LocallyOfFiniteType))).mpr
    (RingHom.finiteType_algebraMap.mpr (datum_finite c))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.surface_finiteType
