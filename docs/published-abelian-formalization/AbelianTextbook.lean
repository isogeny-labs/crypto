import Std

set_option autoImplicit false
set_option maxRecDepth 4096

namespace AbelianTextbook

namespace Cubic

abbrev F := Fin 7

def power (x : F) : Nat → F
  | 0 => 1
  | n + 1 => x * power x n

inductive Point where
  | infinity
  | affine (x y : F)
  deriving DecidableEq, Repr

def onCurve : Point → Bool
  | .infinity => true
  | .affine x y => y * y == x * x * x + x + 3

def add : Point → Point → Point
  | .infinity, q => q
  | p, .infinity => p
  | .affine x y, .affine u v =>
    if x = u ∧ y + v = 0 then .infinity
    else
      let slope := if x = u then (3 * x * x + 1) * power (2 * y) 5
                   else (v - y) * power (u - x) 5
      let w := slope * slope - x - u
      .affine w (slope * (x - w) - y)

def mul (p : Point) : Nat → Point
  | 0 => .infinity
  | n + 1 => add (mul p n) p

def psi2 (y : F) : F := 2 * y

def psi3 (x : F) : F := 3 * power x 4 + 6 * (power x 2) + 36 * x - 1

def points : List Point :=
  .infinity :: ((List.finRange 7).flatMap fun x =>
    (List.finRange 7).map (Point.affine x)).filter onCurve

def torsion (n : Nat) : List Point :=
  points.filter fun p => mul p n == .infinity

theorem smoothDiscriminant : (4 * (1 : F) + 27 * 3 * 3) ≠ 0 := by decide

theorem fieldInverse : ∀ t : F, t ≠ 0 → t * power t 5 = 1 := by decide

theorem pointEnumeration : points =
    [.infinity, .affine 4 1, .affine 4 6, .affine 5 0, .affine 6 1, .affine 6 6] := by
  decide

theorem twoTorsion : torsion 2 = [.infinity, .affine 5 0] := by decide

theorem threeTorsion : torsion 3 = [.infinity, .affine 6 1, .affine 6 6] := by decide

theorem psi2Kernel : ∀ x y : F, onCurve (.affine x y) = true →
    (mul (.affine x y) 2 = .infinity ↔ psi2 y = 0) := by decide

theorem psi3Kernel : ∀ x y : F, onCurve (.affine x y) = true →
    (mul (.affine x y) 3 = .infinity ↔ psi3 x = 0) := by decide

def phi2 (x : F) : F := power x 4 - 2 * power x 2 - 24 * x + 1

theorem doublingFormula : ∀ x y : F, onCurve (.affine x y) = true → y ≠ 0 →
    ∃ v : F, mul (.affine x y) 2 = .affine (phi2 x * power (psi2 y * psi2 y) 5) v := by
  decide

def psi4 (x y : F) : F :=
  4 * y * (power x 6 + 5 * power x 4 + 60 * power x 3 -
    5 * power x 2 - 12 * x - 73)

def phi3 (x y : F) : F := x * power (psi3 x) 2 - psi4 x y * psi2 y

theorem triplingFormula : ∀ x y : F, onCurve (.affine x y) = true → psi3 x ≠ 0 →
    ∃ v : F, mul (.affine x y) 3 = .affine (phi3 x y * power (power (psi3 x) 2) 5) v := by
  decide

theorem torsionCounts : (torsion 2).length = 2 ∧ (torsion 3).length = 3 := by decide

def frobenius : Point → Point
  | .infinity => .infinity
  | .affine x y => .affine (power x 7) (power y 7)

theorem rationalFrobenius : ∀ x y : F, frobenius (.affine x y) = .affine x y := by decide

theorem rationalExchange (p : Point) :
    frobenius (mul p 7) = mul p 7 ∧ mul (frobenius p) 7 = mul p 7 := by
  have fixed (q : Point) : frobenius q = q := by
    cases q with
    | infinity => rfl
    | affine x y => exact rationalFrobenius x y
  simp only [fixed, and_self]

end Cubic

namespace Frobenius

variable {A B : Type}

theorem reverseFactorization (f : A → B) (v : B → A) (pA : A → A) (pB : B → B)
    (onto : ∀ b, ∃ a, f a = b) (vf : ∀ a, v (f a) = pA a)
    (commutes : ∀ a, f (pA a) = pB (f a)) (b : B) : f (v b) = pB b := by
  obtain ⟨a, rfl⟩ := onto b
  rw [vf, commutes]

theorem uniqueFactor (f : A → B) (v w : B → A)
    (onto : ∀ b, ∃ a, f a = b) (same : ∀ a, v (f a) = w (f a)) (b : B) :
    v b = w b := by
  obtain ⟨a, rfl⟩ := onto b
  exact same a

end Frobenius

namespace Theta

structure Lift where
  x : Int
  y : Int
  z : Int
  deriving DecidableEq

def mul (a b : Lift) : Lift :=
  ⟨a.x + b.x, a.y + b.y, a.z + b.z + a.x * b.y⟩

def inv (a : Lift) : Lift := ⟨-a.x, -a.y, -a.z + a.x * a.y⟩

def central (z : Int) : Lift := ⟨0, 0, z⟩

def pairing (a b : Lift) : Int := a.x * b.y - b.x * a.y

def commutator (a b : Lift) : Lift := mul (mul (mul a b) (inv a)) (inv b)

theorem mulAssoc (a b c : Lift) : mul (mul a b) c = mul a (mul b c) := by
  cases a; cases b; cases c
  simp only [mul, Lift.mk.injEq]
  grind

theorem inverses (a : Lift) : mul a (inv a) = central 0 ∧ mul (inv a) a = central 0 := by
  cases a
  simp only [mul, inv, central, Lift.mk.injEq]
  grind

theorem commutatorFormula (a b : Lift) : commutator a b = central (pairing a b) := by
  cases a; cases b
  simp only [commutator, mul, inv, pairing, central, Lift.mk.injEq]
  grind

def scale (r s : Int) (a : Lift) : Lift := ⟨r * a.x, s * a.y, (r * s) * a.z⟩

theorem scaleMultiplicative (r s : Int) (a b : Lift) :
    scale r s (mul a b) = mul (scale r s a) (scale r s b) := by
  cases a; cases b
  simp only [scale, mul, Lift.mk.injEq]
  grind

theorem pullbackWeight (r s : Int) (a b : Lift) :
    pairing (scale r s a) (scale r s b) = (r * s) * pairing a b := by
  simp only [pairing, scale]
  grind

theorem commutatorCompatible (r s : Int) (a b : Lift) :
    commutator (scale r s a) (scale r s b) = scale r s (commutator a b) := by
  rw [commutatorFormula, pullbackWeight, commutatorFormula]
  simp only [central, scale, Int.mul_zero]

end Theta
namespace Polarization

variable {A B L M : Type}

-- A point of the dual is represented by a translation difference of line classes.
-- The two geometric input laws are explicit in the theorem.
theorem pullbackTranslationDifference
    (f : A → B) (pull : M → L)
    (translateA : A → L → L) (translateB : B → M → M)
    (differenceA : L → L → L) (differenceB : M → M → M)
    (equivariant : ∀ a m, translateA a (pull m) = pull (translateB (f a) m))
    (preservesDifference : ∀ m n, differenceA (pull m) (pull n) = pull (differenceB m n))
    (a : A) (m : M) :
    differenceA (translateA a (pull m)) (pull m) =
      pull (differenceB (translateB (f a) m) m) := by
  rw [equivariant, preservesDifference]

end Polarization
end AbelianTextbook
