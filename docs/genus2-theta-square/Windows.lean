import Ringed
import Mathlib.AlgebraicGeometry.GammaSpecAdjunction

/-! Affine coordinates of a scheme made from rational functions. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Functions
variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)
  (η : Generic X) (h : AffineCover (space L η))

abbrev spaceScheme := asScheme (space L η) h

variable {R : Type} [CommRing R] [IsDomain R] [Algebra R F] [IsFractionRing R F]
  (W : Opens X) (e : PrimeSpectrum R ≃ₜ W)
  (k : ∀ P, L (e P).val = Chart.localRing F P)

def window : Spec (CommRingCat.of R) ≅
    (show (spaceScheme L η h).Opens from W).toScheme :=
  Scheme.fullyFaithfulForgetToLocallyRingedSpace.preimageIso
    (LocallyRingedSpace.isoOfSheafedSpaceIso (chartIso L W e η k).symm)

def enter : Spec (CommRingCat.of R) ⟶ spaceScheme L η h :=
  (window L η h W e k).hom ≫ (show (spaceScheme L η h).Opens from W).ι

instance enter_open : IsOpenImmersion (enter L η h W e k) := by
  unfold enter
  infer_instance

theorem enter_point (P : PrimeSpectrum R) : enter L η h W e k P = (e P).val := rfl

theorem spec_eval (a : R) (P : PrimeSpectrum R) :
    (Chart.equivalence F (⊤ : Opens (PrimeSpectrum.Top R))
      ((Scheme.ΓSpecIso (CommRingCat.of R)).inv a)).val ⟨P,True.intro⟩ = algebraMap R F a := by
  change Chart.embed F P (algebraMap R (Localization P.asIdeal.primeCompl) a) = _
  exact IsLocalization.lift_eq _ _

theorem enter_eval (s : ringOn L ⊤) (P : PrimeSpectrum R) :
    (Chart.equivalence F (⊤ : Opens (PrimeSpectrum.Top R))
      ((enter L η h W e k).appTop s)).val ⟨P,True.intro⟩ = s.val ⟨(e P).val,True.intro⟩ := by
  let V : Opens W := ⊤
  let t := restrict L (show up W V ≤ ⊤ from le_top) s
  exact congrArg (fun u : ringOn (Chart.localRing (R := R) F) (pre W e V) =>
    u.val ⟨P,True.intro⟩) (chartEval L W e k V t)

end ThetaSquare.Functions
