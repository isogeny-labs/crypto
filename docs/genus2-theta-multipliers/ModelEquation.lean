import ModelProof

/-! The discriminant and field of definition of the short equation. -/
namespace ThetaWitness.OrdinaryModel
open Lean.Grind
attribute [local instance] Semiring.natCast Ring.intCast

def discr (c : Curve) := add (mul (4,0) (cube c.A)) (mul (27,0) (sq c.B))
def jnum (c : Curve) := mul (6912,0) (cube c.A)

/-- A projective singular point would be a nonzero triple on the cubic
    where its three partial derivatives vanish. -/
def Smooth {k : Type} [Field k] (a b : k) : Prop :=
  ∀ x y z : k,
    y*y*z = x*x*x + a*x*z*z + b*z*z*z →
    3*x*x + a*z*z = 0 → 2*y*z = 0 → y*y = 2*a*x*z + 3*b*z*z →
    x = 0 ∧ y = 0 ∧ z = 0

variable {k : Type} [Field k] (h : FieldData k)

theorem smooth {a b : k} (two : (2:k) ≠ 0) (delta : 4*(a*a*a) + 27*(b*b) ≠ 0) :
    Smooth a b := by
  intro x y z cubic dx dy dz
  by_cases zero : z = 0
  · rw [zero] at cubic dz
    grind
  have ey : y = 0 := (Field.of_mul_eq_zero
    ((Field.of_mul_eq_zero dy).resolve_right zero)).resolve_left two
  rw [ey] at cubic
  have ea : a*z*z = -(3*x*x) := by grind
  have eb : b*z*z*z = 2*x*x*x := by grind
  have e : (4*(a*a*a)+27*(b*b))*(z*z*z*z*z*z) = 0 := by
    calc
      _ = 4*((a*z*z)*(a*z*z)*(a*z*z))+27*((b*z*z*z)*(b*z*z*z)) := by grind
      _ = 0 := by rw [ea,eb]; grind
  have v := (Field.of_mul_eq_zero e).resolve_left delta
  grind

theorem FieldData.readNum (n : Int) : h.read (n,0) = (n:k) := by
  change (n:k) + ((0:Int):k)*h.i = _
  rw [Ring.intCast_zero,Semiring.zero_mul,AddCommMonoid.add_zero]

theorem FieldData.readDelta (c : Curve) :
    h.read (discr c) = 4*(h.read c.A*h.read c.A*h.read c.A) + 27*(h.read c.B*h.read c.B) := by
  simp only [discr,cube,sq,h.readMul,h.readAdd]
  rw [h.readNum 4,Ring.intCast_ofNat 4,h.readNum 27,Ring.intCast_ofNat 27]

structure Identifies (c : Curve) (j : R) where
  inverseDelta : R
  nonzero : mul (discr c) inverseDelta = (1,0)
  jEq : mul j (discr c) = jnum c
  outside : R
  different : mul (sub (power j 1638609503 31) j) outside = (1,0)
  af : power c.A size 62 = c.A
  bf : power c.B size 62 = c.B
  jf : power j size 62 = j

theorem equation {c : Curve} {j : R} (s : Identifies c j) :
    Smooth (h.read c.A) (h.read c.B) ∧
    (h.read c.A)^size = h.read c.A ∧ (h.read c.B)^size = h.read c.B ∧
    h.read j * h.read (discr c) = 6912*(h.read c.A*h.read c.A*h.read c.A) ∧
    (h.read j)^size = h.read j ∧ (h.read j)^(1638609503:Nat) ≠ h.read j := by
  refine ⟨smooth ?_ ?_,Chart.fixed h _ s.af,Chart.fixed h _ s.bf,?_,Chart.fixed h _ s.jf,?_⟩
  · have z : h.read (2,0) ≠ 0 := h.nonzero (w:=(819304752,0)) (by decide)
    rw [h.readNum 2,Ring.intCast_ofNat 2] at z
    exact z
  · rw [← h.readDelta]
    exact h.nonzero s.nonzero
  · rw [← h.readMul,s.jEq,jnum,h.readMul,h.readNum 6912,Ring.intCast_ofNat 6912,cube,sq,h.readMul,h.readMul]
  · have e := h.nonzero s.different
    rw [h.readSub,h.readPower _ _ _ (by decide)] at e
    intro eq
    apply e
    rw [eq]
    grind

theorem minusI : h.i^(1638609503:Nat) = -h.i := by
  have e : h.read (0,1) = h.i := by
    change ((0:Int):k) + ((1:Int):k)*h.i = h.i
    rw [Ring.intCast_zero,Ring.intCast_one,Semiring.one_mul,AddCommMonoid.zero_add]
  have m := h.readPower (0,1) 1638609503 31 (by decide)
  have calcI : power (0,1) 1638609503 31 = neg (0,1) := by decide +kernel
  rw [calcI,h.readNeg,e] at m
  exact m.symm

theorem noBaseRoot {u : k} (eu : u*u = -1) (fix : u^(1638609503:Nat) = u)
    (char : (p:k) = 0) : False := by
  let g : FieldData k := ⟨u,eu,char⟩
  have e : u^(1638609503:Nat) = -u := minusI g
  have z : g.read (2,0) ≠ 0 := g.nonzero (w:=(819304752,0)) (by decide)
  rw [g.readNum 2,Ring.intCast_ofNat 2] at z
  grind

#print axioms minusI
#print axioms noBaseRoot
#print axioms smooth
#print axioms equation
end ThetaWitness.OrdinaryModel
