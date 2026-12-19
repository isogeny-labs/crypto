import Windows
import Mathlib.AlgebraicGeometry.Morphisms.Smooth

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Functions
variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)
  (η : Generic X) (h : AffineCover (space L η))
variable {K : Type} [Field K] (s : K →+* ringOn L ⊤)

def toField : spaceScheme L η h ⟶ Spec (CommRingCat.of K) :=
  (spaceScheme L η h).toSpecΓ ≫ Spec.map (CommRingCat.ofHom s)

variable {R : Type} [CommRing R] [IsDomain R] [Algebra R F] [IsFractionRing R F]
  (W : Opens X) (e : PrimeSpectrum R ≃ₜ W)
  (k : ∀ P, L (e P).val = Chart.localRing F P)
  (r : K →+* R) (hs : ∀ (a : K) (p : (⊤ : Opens X)),
    (s a).val p = algebraMap R F (r a))

include hs in
theorem enter_scalars :
    CommRingCat.ofHom s ≫ (enter L η h W e k).appTop =
      CommRingCat.ofHom r ≫ (Scheme.ΓSpecIso (CommRingCat.of R)).inv := by
  apply ConcreteCategory.hom_ext
  intro a
  apply (Chart.equivalence F (⊤ : Opens (PrimeSpectrum.Top R))).injective
  apply Subtype.ext
  funext p
  exact (enter_eval L η h W e k (s a) p.val).trans
    ((hs a _).trans (spec_eval (F := F) (r a) p.val).symm)

theorem over_field {Y : Scheme.{0}} {A B : CommRingCat.{0}}
    (i : Spec A ⟶ Y) (a : B ⟶ Γ(Y, ⊤)) (f : B ⟶ A)
    (w : a ≫ i.appTop = f ≫ (Scheme.ΓSpecIso A).inv) :
    i ≫ Y.toSpecΓ ≫ Spec.map a = Spec.map f := by
  rw [← Category.assoc,Scheme.toSpecΓ_naturality,Category.assoc,← Spec.map_comp,
    w,Spec.map_comp,← Category.assoc,toSpecΓ_SpecMap_ΓSpecIso_inv,Category.id_comp]

include hs in
theorem enter_over : enter L η h W e k ≫ toField L η h s = Spec.map (CommRingCat.ofHom r) := by
  exact over_field (enter L η h W e k) (CommRingCat.ofHom s) (CommRingCat.ofHom r)
    (enter_scalars L η h s W e k r hs)

include k hs in
theorem smooth_open (a : RingHom.Smooth r) :
    Smooth ((show (spaceScheme L η h).Opens from W).ι ≫ toField L η h s) := by
  have b : Smooth (enter L η h W e k ≫ toField L η h s) := by
    rw [enter_over L η h s W e k r hs]
    exact (HasRingHomProperty.Spec_iff (P := @Smooth)).mpr a
  unfold enter at b
  rw [Category.assoc] at b
  exact (MorphismProperty.cancel_left_of_respectsIso (show MorphismProperty Scheme.{0} from @Smooth) (window L η h W e k).hom _).mp b

end ThetaSquare.Functions
