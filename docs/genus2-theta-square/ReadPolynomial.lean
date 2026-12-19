import CurveResidue

/-! Determine the rational value of a section from its values on the finite chart. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
open ThetaSquare.Geometric Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] placeTopology schemeSmooth integral_curve
variable {V : (scheme c).Opens}

theorem determines_near {p : Aff c} (m : placeOf c (some p) ∈ V)
    (s : Γ(scheme c, V)) (b : R c) (q : Aff c) (n : p ≠ q)
    (e : ∀ r : Aff c, ∀ h : placeOf c (some r) ∈ V, r ≠ q →
      cEval c (some r) h s = atPoint c r b) :
    s.val ⟨_,m⟩ = inc c b := by
  let B : (scheme c).Opens :=
    ⟨{placeOf c (some q)}ᶜ,(place_closed c (some q)).isOpen_compl⟩
  let W : (scheme c).Opens := V ⊓ firstOpen c ⊓ B
  have i : W ≤ V := inf_le_left.trans inf_le_left
  have w : placeOf c (some p) ∈ W :=
    ⟨⟨m,⟨_,rfl⟩⟩,fun t => n (Option.some.inj (place_injective c t))⟩
  let a : Γ(scheme c, W) := ⟨fun _ => inc c b,fun _ _ => rfl,by
    rintro ⟨_,⟨_,P,rfl⟩,_⟩
    exact Chart.base_mem (FF c) P b⟩
  have g : (scheme c).presheaf.map (homOfLE i).op s = a := by
    apply cEval_ext c
    rintro (_|r) h
    · obtain ⟨_,b⟩ := h.1.2
      cases b
    have t : r ≠ q := by
      rintro rfl
      exact h.2 rfl
    have d : cEval c (some r) h ((scheme c).presheaf.map (homOfLE i).op s) =
        cEval c (some r) (i h) s :=
      openValue_restrict (baseMap c) (curvePoint c (some r))
        (show place (baseMap c) (curvePoint c (some r)) ∈ W from (curve_place c _).symm ▸ h) i s
    exact d.trans ((e r (i h) t).trans (cEval_polynomial c r h a b rfl).symm)
  exact congrArg (fun z : Γ(scheme c, W) => z.val ⟨_,w⟩) g

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.determines_near
