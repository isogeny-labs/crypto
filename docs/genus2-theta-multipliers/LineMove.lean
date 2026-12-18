import LinePoint

/-! Transport a point divisor by an isomorphism, then specialize to
    translation on either smooth cubic. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

theorem atomMove (H : Closed k) (h : CurveData a b) {u v : Point a b → Point a b}
    (m : Map curve curve u) (n : Map curve curve v) (e : ∀ z, v (u z) = z) (R : Point a b) :
    back m (cls (atom H (u R))) = cls (atom H R) := by
  obtain ⟨A,t,s⟩ := parameterUnit H h m n e R
  let b' : Point a b → k := fun z => if z = R then A R else 1
  have g : Often (fun z => b' z = 1) := Generic.mono (avoidPoint R)
    fun _ _ _ j => by dsimp only [b']; rw [ite_eq_right j]
  apply same.mpr
  refine ⟨b',fun z => ?_,fun P => ?_⟩
  · unfold b'; split
    · exact t.2
    exact Ne.symm Field.zero_ne_one
  change UnitAt curve P (fun Q => b' Q * piece R P Q * (piece (u R) (u P) (u Q))⁻¹)
  by_cases p : P = R
  · subst P
    have c : b' R * piece R R R * (piece (u R) (u R) (u R))⁻¹ = A R := by
      simp [pieceSelf,b',Field.inv_one,Semiring.mul_one]
    refine ⟨t.1.agree (shrink H ?_ c.symm),?_⟩
    · apply Generic.mono (Generic.and (Generic.and g (dense H h s))
        (Generic.and (dense H h (t.1.nonzero t.2)) (paramLive R)))
      intro x y d w
      have j := w.1.2
      have l : coord R (point a b x y) ≠ 0 := by rw [coordAff R d]; exact w.2.2
      have r : coord (u R) (u (point a b x y)) ≠ 0 := by
        rw [j]; exact nzMul l w.2.1
      dsimp only
      rw [w.1.1,pieceActive l,pieceActive r,Semiring.one_mul,
        (ThetaWitness.OrdinaryModel.Cubic.inverseFacts r).2,j,← Semiring.mul_assoc,
        Field.inv_mul_cancel l,Semiring.one_mul]
    dsimp only; rw [c]; exact t.2
  have q : u P ≠ u R := fun k => p ((e P).symm.trans ((congrArg v k).trans (e R)))
  have eq (Q) : b' Q * piece R P Q * (piece (u R) (u P) (u Q))⁻¹ = b' Q := by
    rw [piece,piece,ite_eq_right p,ite_eq_right q,Field.inv_one,Semiring.mul_one,Semiring.mul_one]
  have y : b' P = 1 := by unfold b'; rw [ite_eq_right p]
  have a : UnitAt curve P b' := ⟨((Atlas.Poly.const 1).frac (here P)).agree
    ((shrink H g y).mono fun _ l => l.symm),by rw [y]; exact Ne.symm Field.zero_ne_one⟩
  exact a.eq fun Q => (eq Q).symm

theorem shiftMap (H : Closed k) (h : CurveData a b) (P : Point a b) :
    Map curve curve (plus h P) := by
  intro Q
  have i : Addition.Good (curve Q) Q id :=
    ⟨side Q,here Q,neighborhood (here Q),fun j => (Atlas.Poly.var j).frac (here Q)⟩
  have c := Addition.everywhere h H (Addition.Good.constant (here Q) P) i
  have w := c.atPatch (j:=side (plus h P Q)) (here (plus h P Q))
  exact ⟨w.src,w.dom,w.coords⟩

theorem translateOrigin (H : Closed k) (h : CurveData a b) (P : Point a b) :
    back (shiftMap H h P) (cls (atom H .origin)) =
      times (realize H (abel (opp P))) (cls (atom H .origin)) := by
  have d := atomMove H h (shiftMap H h P) (shiftMap H h (opp P)) (undo h P) (opp P)
  rw [inverse] at d
  exact d.trans (atomDiff H (opp P))

#print axioms atomMove
#print axioms shiftMap
#print axioms translateOrigin
end
end ThetaSections.Line
