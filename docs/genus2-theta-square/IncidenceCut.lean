import TranslatedTheta

/-! Choose a translated chart in which the theta equation restricts to
the abscissa difference times a nonzero scalar on the Abel image. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Polynomial

def incidenceEquation (p q : Aff c) : Pic c → K :=
  inCoords c (-addr c q) (rootAt c p.val.1)

theorem incidence_equation {p q : Aff c} (n : p.val.1 ≠ q.val.1) (o : p.val.2 ≠ 0) :
    Equation c (-(pairSum c p q)) (addr c p) (incidenceEquation c p q) := by
  obtain ⟨d,h⟩ := presents_exists c (conjugate c q) p
    (fun e => n.symm (show (conjugate c (conjugate c q)).val.1 = p.val.1 by rw [e]))
  have e : chart c (-addr c q) d = addr c p := by
    rw [chart,h.value c]
    change addr c (conjugate c q) + addr c p - _ = _
    rw [addr_bar,add_comm,add_sub_cancel_right]
  have t : chart c (-addr c q) ⁻¹' thetaAt c (-(pairSum c p q)) =
      chartTheta c (addr c p) := by
    ext y
    change datumClass c y - -addr c q + -(addr c p + addr c q) ∈ thetaSet c ↔
      datumClass c y - addr c p ∈ thetaSet c
    rw [show datumClass c y - -addr c q + -(addr c p + addr c q) =
        datumClass c y - addr c p by abel]
  have a := single_cut c h n.symm o
  rw [← t] at a
  unfold Equation
  conv => rhs; rw [← e]
  rw [chart_near]
  exact a.near.mono fun _ j => cuts_equation c j

theorem incidence_value (p q r : Aff c) (h : r ≠ q) :
    incidenceEquation c p q (addr c r) = (r.val.1 - p.val.1) * (q.val.1 - p.val.1) := by
  have n : conjugate c r ≠ conjugate c q := by
    intro e
    apply h
    exact Option.some.inj (show some r = some q from (bar_bar c (some r)).symm.trans
      ((congrArg (bar c) (congrArg some e)).trans (bar_bar c (some q))))
  obtain ⟨d,e⟩ := presents_exists c r (conjugate c q) n
  have t : datumClass c d = addr c r + -addr c q := by
    rw [e.value c]
    exact congrArg (addr c r + ·) (addr_bar c q)
  rw [incidenceEquation,inCoords,← t,read_datum,rootAt,e.1]
  simp only [u,base,eval_mul,eval_sub,eval_X,eval_C]
  change (p.val.1 - r.val.1) * (p.val.1 - q.val.1) = _
  ring

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.incidence_equation
#print axioms ThetaSquare.Quintic.incidence_value
