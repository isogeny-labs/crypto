import CurveValues
import BackValues
import AbelMap

/-! The two scheme charts form regular families in the plane coordinates. -/
noncomputable section
open Polynomial Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra
open ThetaSquare.Affine

theorem at_back (p : Point (toField K (second c))) {z : Points c}
    (e : enterSecond c (place _ p) = placeOf c z) :
    AtBack c z (asHom p (uChart c)) (asHom p (vChart c)) := by
  let Q : SecondPlace c := place _ p
  have t : Q.asIdeal = RingHom.ker (asHom p).toRingHom := by
    have a := place_from (asHom p)
    rw [from_as] at a
    exact a
  have v (a : second c) (m : a ∈ Q.asIdeal) : asHom p a = 0 :=
    RingHom.mem_ker.mp (t ▸ m)
  cases z with
  | none =>
    obtain ⟨h,k⟩ := back_origin c (Q := Q) e
    exact Or.inl ⟨rfl,v _ h,v _ k⟩
  | some r =>
    obtain ⟨h,k⟩ := back_finite c (Q := Q) (p := r) e
    have s (a : K) : asHom p (scalarChart c a) = a := (asHom p).commutes a
    have x := v _ h
    have y := v _ k
    rw [map_sub,map_mul,s,map_one,sub_eq_zero] at x
    rw [map_sub,map_mul,map_pow,s,sub_eq_zero] at y
    exact Or.inr ⟨r,rfl,x,y⟩

variable [CharZero K] [IsAlgClosed K]

def curveRule (p : Point (baseMap c)) : Points c := (curvePoints c).symm p

theorem rule_place (p : Point (baseMap c)) :
    placeOf c (curveRule c p) = place _ p :=
  (curve_place c _).symm.trans (congrArg (place _) ((curvePoints c).apply_symm_apply p))

theorem regular_first (p : Point (enterFirst c ≫ baseMap c)) :
    RegularC c (functions (enterFirst c ≫ baseMap c)) p
      (curveRule c ∘ includePoint (baseMap c) (enterFirst c)) := by
  let k := enterFirst c ≫ baseMap c
  let m := 𝟙 (Spec (CommRingCat.of (R c)))
  have e : m ≫ toField K (R c) = k :=
    (Category.id_comp _).trans (overFirst c).symm
  let f := fun q => frontPoint c (asHom (post k _ m e q))
  refine Or.inl ⟨f,⟨global (coordinate k m e (Plane.px c.f)),
    global (coordinate k m e (Plane.py c.f))⟩,Eventually.of_forall fun q => ?_⟩
  apply place_injective c
  rw [Function.comp_apply,rule_place]
  have h := place_away c (post k _ m e q)
  have w : (post k _ m e q).val = q.val := Category.comp_id _
  unfold place at h
  rw [w] at h
  exact h

theorem regular_second (p : Point (enterSecond c ≫ baseMap c)) :
    RegularC c (functions (enterSecond c ≫ baseMap c)) p
      (curveRule c ∘ includePoint (baseMap c) (enterSecond c)) := by
  let k := enterSecond c ≫ baseMap c
  let m := 𝟙 (Spec (CommRingCat.of (second c)))
  have e : m ≫ toField K (second c) = k :=
    (Category.id_comp _).trans (overSecond c).symm
  refine Or.inr ⟨_,_,global (coordinate k m e (uChart c)),global (coordinate k m e (vChart c)),
    Eventually.of_forall fun q => at_back c (post k _ m e q) ?_⟩
  rw [Function.comp_apply,rule_place]
  have w : (post k _ m e q).val = q.val := Category.comp_id _
  unfold place
  rw [w]
  rfl

end ThetaSquare.Quintic
