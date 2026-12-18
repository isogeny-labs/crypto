import LineOpen

/-! Local orders of an arbitrary integral power of a transported parameter. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b) {D : DivZero a b} {A B R S T : Point a b}

theorem unitOrder {u : Point a b → k} (H : Closed k) (h : CurveData a b)
    (w : UnitAt curve R u) :
    OrderAt R (fun x y => u (point a b x y)) 0 := by
  obtain ⟨_,_,p,q,n,m,d⟩ := unitTo H h w
  refine ⟨_,_,p,q,n,m,?_⟩
  simp only [Field.zpow_zero, Semiring.one_mul]
  exact d

theorem powerOrder (w : OrderAt R f 1) (n : Live a b f) (i : Int) :
    OrderAt R (fun x y => (f x y)^i) i := by
  have nat (j : Nat) : OrderAt R (fun x y => (f x y)^j) (j:Int) ∧
      Live a b (fun x y => (f x y)^j) := by
    induction j with
    | zero =>
      simp only [Semiring.pow_zero,Int.natCast_zero]
      exact ⟨.one R,Generic.all fun _ _ _ => Ne.symm Field.zero_ne_one⟩
    | succ j ih =>
      simp only [Semiring.pow_succ,Int.natCast_succ]
      exact ⟨ih.1.mul w,Generic.mono (Generic.and ih.2 n) fun _ _ _ e => nzMul e.1 e.2⟩
  cases i with
  | ofNat j =>
    simp only [show Int.ofNat j = (j:Int) from rfl,Field.zpow_natCast]
    exact (nat j).1
  | negSucc j =>
    simp only [show Int.negSucc j = -((j+1:Nat):Int) by omega,Field.zpow_neg,Field.zpow_natCast]
    exact (nat _).1.inv (nat _).2

theorem paramOrder (R : Point a b) : OrderAt R (param R) 1 := by
  have n : valueAt R (fun _ _ => (1:k)) ≠ 0 := by cases R <;> exact Ne.symm Field.zero_ne_one
  exact ⟨_,_,.const 1,.const 1,n,n,.all fun _ _ _ => by rw [Field.zpow_one]⟩

theorem weightCoord (D : DivZero a b) (R : Point a b) :
    Often (fun Q => weight D R Q = (coord R Q)^(-D.coeff R)) :=
  Generic.mono (weightGeneric D R) fun x y e m => by dsimp only; rw [coordAff R e,m]

include H in
theorem shiftedWeight (D : DivZero a b) (P R : Point a b) :
    OrderAt R (fun x y => weight D (plus h P R) (plus h P (point a b x y)))
      (-D.coeff (plus h P R)) := by
  obtain ⟨u,t,g⟩ := parameterUnit H h (shiftMap H h P) (shiftMap H h (opp P)) (undo h P) R
  let F := fun x y => param R x y * u (point a b x y)
  have d : OrderAt R F 1 := (paramOrder R).mul (unitOrder H h t)
  have n : Live a b F := Generic.mono (Generic.and (paramLive R) (dense H h (t.1.nonzero t.2)))
    fun _ _ _ e => nzMul e.1 e.2
  apply (powerOrder d n _).congr
  apply Generic.mono (Generic.and (dense H h g) (oftenShift H h P (weightCoord D (plus h P R))))
  intro x y e m
  dsimp only [F]
  have j := m.2
  dsimp only at j
  rw [comm h _ P] at j
  rw [j,m.1,coordAff R e]

theorem sliceOrder {u : Point a b → k} (w : Slice h (line H D) P u) (R : Point a b) :
    OrderAt R (fun x y => u (point a b x y)) (D.coeff R - D.coeff (plus h P R)) := by
  have d : OrderAt R (fun x y => weight D R (point a b x y)) (-D.coeff R) :=
    (powerOrder (paramOrder R) (paramLive R) _).congr
      ((weightGeneric D R).mono fun _ _ _ e => e.symm)
  have m := ((unitOrder H h (w.2 R)).mul (shiftedWeight H h D P R)).mul
    (d.inv (Generic.all fun _ _ _ => weightNZ _ _ _))
  rw [show 0 + -D.coeff (plus h P R) + - -D.coeff R =
    D.coeff R - D.coeff (plus h P R) by omega] at m
  apply m.congr
  apply Generic.all
  intro x y _
  dsimp only [line]
  have := Field.inv_mul_cancel (weightNZ D (plus h P R) (plus h P (point a b x y)))
  have := Field.mul_inv_cancel (weightNZ D R (point a b x y))
  grind

#print axioms unitOrder
#print axioms powerOrder
#print axioms paramOrder
#print axioms weightCoord
#print axioms shiftedWeight
#print axioms sliceOrder
end
end ThetaSections.Line
