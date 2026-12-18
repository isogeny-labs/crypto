import LineParameter

/-! The bundle O([R]) of a single point and its degree-zero difference
    with O([O]). No translation formula is assumed. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

def piece (R P Q : Point a b) : k := if P = R then pad ((coord P Q)⁻¹) else 1

theorem pieceNZ (R P Q : Point a b) : piece R P Q ≠ 0 := by
  unfold piece; split
  · exact padNZ _
  exact Ne.symm Field.zero_ne_one

theorem pieceSelf (R P : Point a b) : piece R P P = 1 := by
  simp [piece,coordZero,Field.inv_zero,pad]

theorem pieceGerm (R P : Point a b) :
    Generic a b (fun x y => piece R P (point a b x y) = (param P x y)^(-mark R P)) := by
  apply Generic.mono (paramLive P)
  intro x y e n
  by_cases v : P = R
  · have nz : (param P x y)⁻¹ ≠ 0 := fun t => n (Field.inv_eq_zero_iff.mp t)
    rw [piece,ite_eq_left v,coordAff P e,pad,ite_eq_right nz,mark,ite_eq_left v,
      Field.zpow_neg,Field.zpow_one]
  rw [piece,ite_eq_right v,mark,ite_eq_right v,show -(0:Int) = 0 by decide,Field.zpow_zero]

def atom (H : Closed k) (R : Point a b) : Frames (curve (a:=a) (b:=b)) where
  scale := piece R
  nz := pieceNZ R
  overlap P := by
    have t := ratioUnits H (pieceNZ R P) (ratioChange (ratioPower (paramRatio P) _)
      ((pieceGerm R P).mono fun _ _ _ h => h.symm))
    apply shrink H
    · apply Generic.mono (Generic.and t (avoidPoint R))
      intro x y _ m
      apply m.1.eq
      intro Q
      have v : piece R (point a b x y) Q = 1 := by rw [piece,ite_eq_right m.2]
      rw [v,Field.inv_one,Semiring.mul_one]
    exact (UnitAt.one (here P)).eq fun Q => (Field.mul_inv_cancel (pieceNZ R P Q)).symm

theorem atomDiff (H : Closed k) (R : Point a b) :
    cls (atom H R) = times (realize H (abel R)) (cls (atom H .origin)) := by
  change cls (atom H R) = cls (tensor (line H (.single R)) (atom H .origin))
  apply sameNear H
  · intro P; simp only [tensor,atom,line,pieceSelf,weightSelf,Semiring.mul_one]
  intro P
  apply Generic.mono (Generic.and ((pieceGerm R P).and (pieceGerm .origin P))
    ((weightGeneric (.single R) P).and (paramLive P)))
  intro x y _ m
  dsimp only [atom,tensor,line]
  rw [m.1.1,m.1.2,m.2.1,DivZero.coeffSingle,based,← Field.zpow_add m.2.2]
  congr 1; omega

theorem pieceActive {Q R : Point a b} (t : coord R Q ≠ 0) :
    piece R R Q = (coord R Q)⁻¹ := by
  rw [piece,ite_eq_left rfl,pad,ite_eq_right (show (coord R Q)⁻¹ ≠ 0 from
    fun h => t (Field.inv_eq_zero_iff.mp h))]

#print axioms pieceNZ
#print axioms pieceSelf
#print axioms pieceGerm
#print axioms atomDiff
#print axioms pieceActive
end
end ThetaSections.Line
