import Support
import SpecValues
import OverBase

/-! Finite points of the completed curve are evaluations on the plane model. -/
noncomputable section
open Polynomial Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra

def frontEval (p : Aff c) : R c →ₐ[K] K :=
  Plane.evaluate c.f p.val.1 p.val.2 p.property

def frontPoint (φ : R c →ₐ[K] K) : Aff c :=
  ⟨(φ (Plane.px c.f),φ (Plane.py c.f)),Plane.relation c.f φ⟩

theorem front_inverse (φ : R c →ₐ[K] K) : frontEval c (frontPoint c φ) = φ :=
  Plane.eval_ext c.f (Plane.eval_x c.f _ _ _) (Plane.eval_y c.f _ _ _)

theorem front_value (p : Aff c) : (frontEval c p).toRingHom = atPoint c p :=
  RingHom.ext fun _ => rfl

theorem place_from {A : Type} [CommRing A] [Algebra K A] (φ : A →ₐ[K] K) :
    (show PrimeSpectrum A from place _ (fromHom φ)).asIdeal = RingHom.ker φ.toRingHom := by
  ext a
  change φ a ∈ IsLocalRing.maximalIdeal K ↔ φ a = 0
  rw [IsLocalRing.maximalIdeal_eq_bot,Ideal.mem_bot]

theorem place_front (p : Aff c) :
    enterFirst c (place _ (fromHom (frontEval c p))) = placeOf c (some p) := by
  apply congrArg some
  apply PrimeSpectrum.ext
  exact (place_from (frontEval c p)).trans (congrArg RingHom.ker (front_value c p))

theorem place_away (p : Point (toField K (R c))) :
    enterFirst c (place _ p) = placeOf c (some (frontPoint c (asHom p))) := by
  have h := place_front c (frontPoint c (asHom p))
  rw [front_inverse,from_as] at h
  exact h

end ThetaSquare.Quintic
