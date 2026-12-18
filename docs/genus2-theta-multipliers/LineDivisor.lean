import LineUnits

/-! In the generic basis the local generator of O(D) at P has coefficient
    t_P^(-D(P)). Its exceptional pointwise values are fixed to one. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

theorem avoidPoint (P : Point a b) : Often (fun Q => Q ≠ P) := by
  cases P with
  | origin => exact Generic.all fun _ _ e => by rw [point_eq e]; simp
  | aff u v h =>
    exact (Generic.away a b u).mono fun _ _ e n => by rw [point_eq e]; simp [n]

theorem countZero (s : List (Point a b)) : Often (fun Q => countAt Q s = 0) := by
  induction s with
  | nil => exact oftenAll fun _ => rfl
  | cons P s h =>
    exact Generic.mono (Generic.and (avoidPoint P) h) fun _ _ _ m => by
      dsimp only; rw [countAt,m.2,mark,ite_eq_right m.1]; rfl

theorem supported (D : DivZero a b) : Often (fun Q => D.coeff Q = 0) :=
  Generic.mono (Generic.and (countZero D.pos) (countZero D.neg)) fun _ _ _ m =>
    by dsimp only; rw [DivZero.coeff,m.1,m.2]; rfl

def pad (x : k) : k := if x = 0 then 1 else x

theorem padNZ (x : k) : pad x ≠ 0 := by
  unfold pad; split
  · exact Ne.symm Field.zero_ne_one
  assumption

def weight (D : DivZero a b) (P Q : Point a b) :=
  if P = Q then (1:k) else pad ((param P (entry false false Q) (entry false true Q))^(-D.coeff P))

theorem weightNZ (D : DivZero a b) (P Q : Point a b) : weight D P Q ≠ 0 := by
  unfold weight; split
  · exact Ne.symm Field.zero_ne_one
  exact padNZ _

theorem weightSelf (D : DivZero a b) (P : Point a b) : weight D P P = 1 := by simp [weight]

theorem weightOff (D : DivZero a b) (d : D.coeff P = 0) (Q : Point a b) :
    weight D P Q = 1 := by
  simp [weight,d,Field.zpow_zero,pad,Ne.symm Field.zero_ne_one]

theorem weightGeneric (D : DivZero a b) (P : Point a b) :
    Generic a b (fun x y => weight D P (point a b x y) = (param P x y)^(-D.coeff P)) := by
  have l := (ratioPower (paramRatio P) (-D.coeff P)).1
  apply Generic.mono (Generic.and (avoidPoint P) l)
  intro x y e m
  rw [weight,ite_eq_right (Ne.symm m.1),point_eq e,entry,entry,pad,ite_eq_right m.2]

theorem weightUnits (H : Closed k) (D : DivZero a b) (P : Point a b) :
    Often (fun Q => UnitAt curve Q (weight D P)) :=
  ratioUnits H (weightNZ D P) (ratioChange (ratioPower (paramRatio P) _)
    ((weightGeneric D P).mono fun _ _ _ e => e.symm))

def line (H : Closed k) (D : DivZero a b) : Frames (curve (a:=a) (b:=b)) where
  scale := weight D
  nz := weightNZ D
  overlap P := by
    apply shrink H
    · apply Generic.mono (Generic.and (weightUnits H D P) (supported D))
      intro x y _ m
      apply m.1.eq
      intro Q
      rw [weightOff D m.2 Q,Field.inv_one,Semiring.mul_one]
    apply (UnitAt.one (here P)).eq
    exact fun Q => (Field.mul_inv_cancel (weightNZ D P Q)).symm

#print axioms avoidPoint
#print axioms countZero
#print axioms supported
#print axioms padNZ
#print axioms weightNZ
#print axioms weightSelf
#print axioms weightOff
#print axioms weightGeneric
#print axioms weightUnits
end
end ThetaSections.Line
