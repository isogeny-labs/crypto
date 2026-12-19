import FiniteValues

/-! The field-valued points of the projective curve, including W. -/
noncomputable section
open Polynomial Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open ThetaSquare.Geometric

namespace ThetaSquare.Functions
variable {X F : Type} [TopologicalSpace X] [Field F] (L : X → Subring F)

def readAt (U : Opens X) (p : U) : ringOn L U →+* F where
  toFun f := f.val p
  map_zero' := rfl
  map_add' _ _ := rfl
  map_one' := rfl
  map_mul' _ _ := rfl

theorem readAt_injective (U : Opens X) (p : U) :
    Function.Injective (readAt L U p) := by
  intro f g e
  apply Subtype.ext
  funext q
  exact (f.property.1 q p).trans (e.trans (g.property.1 p q))

theorem ringOn_domain (U : Opens X) (p : U) : IsDomain (ringOn L U) :=
  (readAt_injective L U p).isDomain (readAt L U p)

end ThetaSquare.Functions

namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra

theorem integral_curve : AlgebraicGeometry.IsIntegral (scheme c) := by
  refine ⟨⟨none⟩,fun U h => ?_⟩
  exact Functions.ringOn_domain (stalkRing c) U h.some

def finiteFieldPoint (p : Aff c) : Point (baseMap c) :=
  post (toField K (R c)) _ (enterFirst c) (overFirst c) (fromHom (frontEval c p))

theorem at_front (p : Aff c) :
    place (baseMap c) (finiteFieldPoint c p) = placeOf c (some p) :=
  place_front c p

theorem infinity_closed : IsClosed ({none} : Set (scheme c)) := by
  rw [← isOpen_compl_iff]
  have e : ({none} : Set (scheme c))ᶜ = (firstOpen c : Set (scheme c)) := by
    ext p
    cases p with
    | none =>
      exact iff_of_false (fun h => h rfl) (by rintro ⟨P,e⟩; cases e)
    | some P => exact iff_of_true (fun h => Option.some_ne_none P h) ⟨P,rfl⟩
  rw [e]
  exact (firstOpen c).isOpen

variable [CharZero K] [IsAlgClosed K]
attribute [local instance] schemeSmooth

omit [IsAlgClosed K] in
theorem place_injective : Function.Injective (placeOf c) := by
  intro p q e
  have h := (zeroSet c p p p).mpr (Or.inl rfl)
  rw [e] at h
  exact ((zeroSet c _ _ _).mp h).elim Eq.symm Eq.symm

theorem place_closed (p : Points c) : IsClosed ({placeOf c p} : Set (scheme c)) := by
  cases p with
  | none => exact infinity_closed c
  | some q =>
    rw [← at_front]
    exact (pointEquivClosedPoint (baseMap c) (finiteFieldPoint c q)).property

def curvePoint (p : Points c) : Point (baseMap c) :=
  (pointEquivClosedPoint (baseMap c)).symm ⟨placeOf c p,place_closed c p⟩

theorem curve_place (p : Points c) : place (baseMap c) (curvePoint c p) = placeOf c p :=
  congrArg Subtype.val ((pointEquivClosedPoint (baseMap c)).apply_symm_apply
    ⟨placeOf c p,place_closed c p⟩)

theorem point_of_place {p : Points c} {q : Point (baseMap c)}
    (e : place (baseMap c) q = placeOf c p) : curvePoint c p = q :=
  (pointEquivClosedPoint (baseMap c)).injective
    (Subtype.ext ((curve_place c p).trans e.symm))

theorem curve_surj : Function.Surjective (curvePoint c) := by
  intro q
  cases h : place (baseMap c) q with
  | none => exact ⟨none,point_of_place c h⟩
  | some P =>
    obtain ⟨x,e⟩ := lift_point (baseMap c) (enterFirst c) q ⟨P,h.symm⟩
    let u : Point (toField K (R c)) := ⟨x.val,by unfold toField; rw [← overFirst]; exact x.property⟩
    refine ⟨some (frontPoint c (asHom u)),point_of_place c ?_⟩
    rw [← e]
    exact place_away c u

def curvePoints : Points c ≃ Point (baseMap c) :=
  Equiv.ofBijective (curvePoint c)
    ⟨fun p q e => place_injective c ((curve_place c p).symm.trans
      ((congrArg (place (baseMap c)) e).trans (curve_place c q))),curve_surj c⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.integral_curve
#print axioms ThetaSquare.Quintic.curvePoints
