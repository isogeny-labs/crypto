import RestrictionOrder

/-! The ideal on the Abel curve cut by any different translate is the full
ideal of the indicated pair on every open, with both factors retained. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Scheme.Modules ThetaSquare.Sections Opposite ThetaSquare.Functions

omit [CharZero K] [IsAlgClosed K] in
theorem germ_constant {x : Patch c} {P : Place c} {r : FF c} (a : K)
    (h : germ c x P r) : germ c x P (ground c a * r) := by
  have d := product c 0 x P ((structure_test c _ _).mp (everywhere c a P)) h
  rwa [zero_add] at d

variable {a : Pic c} (n : a ≠ 0) {p q : Points c} (e : abel c p + abel c q = -a)
include n e in
theorem complete_cut (U : (scheme c).Opens) (s : Γ(scheme c, U)) :
    (∃ t, evalHom (restrictionMap c a) U t = s) ↔
      ∀ u : U, germ c (-pairLine c p q) u.val (s.val u) := by
  obtain ⟨d⟩ := negative_pair_iso c e
  obtain ⟨r,m,h⟩ := restriction_order c n e d
  constructor
  · rintro ⟨t,rfl⟩ u
    let b := evalHom d.inv U t
    have k : evalHom d.hom U b = t := eval_inv d.symm U t
    have w := h U b u
    rw [k] at w
    change germ c _ _ ((toRegular c (restrictionMap c a) U t).val u)
    rw [w]
    exact germ_constant c r ((show moduleSection c (-pairLine c p q) U from b).property.2 u)
  intro g
  let b : moduleSection c (-pairLine c p q) U :=
    ⟨fun u => ground c r⁻¹ * s.val u,
      fun u v => congrArg (ground c r⁻¹ * ·) (s.property.1 u v),
      fun u => germ_constant c _ (g u)⟩
  refine ⟨evalHom d.hom U b,?_⟩
  apply Subtype.ext
  funext u
  refine (h U b u).trans ?_
  change ground c r * (ground c r⁻¹ * s.val u) = s.val u
  rw [← mul_assoc,← map_mul,mul_inv_cancel₀ m,map_one,one_mul]

include n in
theorem restriction_mono : Mono (restrictionMap c a) := by
  obtain ⟨p,q,e⟩ := covers c (-a)
  obtain ⟨d⟩ := negative_pair_iso c e
  obtain ⟨r,m,h⟩ := restriction_order c n e d
  constructor
  intro A f g e'
  apply Sections.map_ext
  intro U t
  have k (s : Sections.Sec (restrictedIdeal c a) U) (u : U) :
      (toRegular c (restrictionMap c a) U s).val u =
        ground c r * readLine c (-pairLine c p q) U (evalHom d.inv U s) u := by
    have w := h U (evalHom d.inv U s) u
    rwa [show evalHom d.hom U (evalHom d.inv U s) = s from eval_inv d.symm U s] at w
  have l : evalHom d.inv U (evalHom f U t) = evalHom d.inv U (evalHom g U t) := by
    apply Subtype.ext
    funext u
    have w : toRegular c (restrictionMap c a) U (evalHom f U t) =
        toRegular c (restrictionMap c a) U (evalHom g U t) :=
      congrArg (fun z => evalHom z U t) e'
    have v := congrArg (fun z : ringOn (stalkRing c) U => z.val u) w
    exact mul_left_cancel₀ ((map_ne_zero_iff (ground c) (ground c).injective).mpr m)
      ((k _ u).symm.trans (v.trans (k _ u)))
  exact (eval_inv d.symm U _).symm.trans
    ((congrArg (evalHom d.hom U) l).trans (eval_inv d.symm U _))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.complete_cut
#print axioms ThetaSquare.Quintic.restriction_mono
