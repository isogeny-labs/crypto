import LineNormalize

/-! Orders of secants whose two given points have different abscissas.
    The third point can coincide with either of them. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b) {D : DivZero a b} {A B R S T : Point a b}

def dx (A B : Point a b) := entry false false B - entry false false A

def slope (A B : Point a b) := (entry false true B - entry false true A) * (dx A B)⁻¹

def intercept (A B : Point a b) := entry false true A - slope A B * entry false false A

def secant (A B : Point a b) := slantLine (slope A B) (intercept A B)

def lineValue (A B Q : Point a b) := secant A B (entry false false Q) (entry false true Q)

def proper (A B : Point a b) := A ≠ .origin ∧ B ≠ .origin ∧ dx A B ≠ 0

theorem secantOrder (t : proper A B) (R : Point a b) :
    OrderAt R (secant A B) (mark A R + mark B R + mark (opp (plus h A B)) R - 3*mark .origin R) := by
  cases A with
  | origin => exact False.elim (t.1 rfl)
  | aff x y e =>
    cases B with
    | origin => exact False.elim (t.2.1 rfl)
    | aff u v f =>
      have d : u-x ≠ 0 := t.2.2
      obtain ⟨m,c,z,l,r,s⟩ := existsSlice h e f (by grind)
      have nz := Field.mul_inv_cancel d
      have a1 : (v-y)*(u-x)⁻¹ = m := by grind
      have a2 : y-m*x = c := by grind
      have eq : (m*z+c)*(m*z+c) = poly a b z := by have := s.third; grind
      rw [slant h e f s l r,point_eq s.third]
      simp only [secant,intercept,slope,dx,entry,a1,a2,opp,AddCommGroup.neg_neg]
      exact slantOrder h s e f eq l r rfl R

def diffDiv (A B : Point a b) : DivZero a b := ⟨[A],[B],rfl⟩

theorem diffCoeff (A B R : Point a b) :
    (diffDiv A B).coeff R = mark A R - mark B R := by
  simp [DivZero.coeff,diffDiv,countAt]

theorem markShift (P A R : Point a b) :
    mark (plus h (opp P) A) R = mark A (plus h P R) := by
  have e : R = plus h (opp P) A ↔ plus h P R = A := by
    constructor
    · rintro rfl
      rw [comm h (opp P) A,comm h P,toPoint]
    · rintro rfl; rw [undo]
  simp only [mark,e]

#print axioms secantOrder
#print axioms diffCoeff
#print axioms markShift
end
end ThetaSections.Line
