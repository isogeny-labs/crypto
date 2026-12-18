import ModelAxes

/-! Affine formulas from the line sections of the projective cubic.
    Repeated roots of the restricted cubics are counted with multiplicity. -/
namespace ThetaWitness.OrdinaryModel
open Lean.Grind

variable {k E : Type} [Field k] [IntModule E]

def poly (a b t : k) := t*t*t + a*t + b

def line (m x y t : k) := m*(t-x)+y

def quotient (a x y m t : k) :=
  t*t+t*x+x*x+a-m*(line m x y t+y)

theorem firstRoot {a b x y : k} (pt : y*y = x*x*x+a*x+b) (m t : k) :
    poly a b t - line m x y t * line m x y t =
      (t-x)*quotient a x y m t := by
  unfold poly quotient line
  grind

theorem secondRoot {a b x y u v m : k} (pt : y*y = x*x*x+a*x+b)
    (other : v*v = u*u*u+a*u+b)
    (s : x = u ∧ y = v ∧ y ≠ 0 ∧ (y+y)*m = x*x+(x*x+x*x)+a ∨
      u-x ≠ 0 ∧ (u-x)*m = v-y) : line m x y u = v ∧ quotient a x y m u = 0 := by
  rcases s with ⟨rfl,rfl,_,e⟩ | ⟨ne,e⟩
  · unfold quotient line
    grind
  have l : line m x y u = v := by unfold line; grind
  refine ⟨l,(Field.of_mul_eq_zero ?_).resolve_left ne⟩
  rw [← firstRoot pt,l,other,poly]
  grind

theorem cut {a b x y u m z : k} (pt : y*y = x*x*x+a*x+b)
    (root : quotient a x y m u = 0) (third : z = m*m-x-u) (t : k) :
    poly a b t - line m x y t * line m x y t = (t-x)*(t-u)*(t-z) := by
  have q : quotient a x y m t = (t-u)*(t-z) := by
    unfold quotient line at root ⊢
    grind
  rw [firstRoot pt,q,Semiring.mul_assoc]

/-- The Abel map takes a line section minus three origins to zero.
    A vertical line already contains the origin. Its remaining degree
    two intersection is written in the y coordinate. -/
structure LineSections (pi : E → E) (a b : k) where
  pt : k → k → E
  affine : ∀ x y, y*y = x*x*x+a*x+b → pt x y ≠ 0
  inject : ∀ x y u v, y*y = x*x*x+a*x+b → v*v = u*u*u+a*u+b →
    pt x y = pt u v → x = u
  frob : ∀ x y, y*y = x*x*x+a*x+b → pi (pt x y) = pt (x^size) (y^size)
  vertical : ∀ x y v, (∀ t, t*t-poly a b x = (t-y)*(t-v)) → pt x y + pt x v = 0
  oblique : ∀ m x y u z,
    (∀ t, poly a b t - line m x y t * line m x y t = (t-x)*(t-u)*(t-z)) →
      pt x y + pt u (line m x y u) + pt z (line m x y z) = 0

namespace LineSections
variable {pi : E → E} {a b : k} (L : LineSections pi a b)

theorem opposite (x y : k) (e : y*y = x*x*x+a*x+b) : L.pt x (-y) = -L.pt x y := by
  have cutY : ∀ t, t*t-poly a b x = (t-y)*(t-(-y)) := by
    intro t; unfold poly; grind
  have eq := L.vertical x y (-y) cutY
  grind

def model : PlaneModel pi a b where
  pt := L.pt
  affine := L.affine
  inject := L.inject
  frob := L.frob
  opposite := L.opposite
  chord x y u v m z w e f s third sign := by
    obtain ⟨l,q⟩ := secondRoot e f s
    have splitCubic := cut e q third
    have h := L.oblique _ _ _ _ _ splitCubic
    have ez := splitCubic z
    have g : line m x y z * line m x y z = z*z*z+a*z+b := by
      unfold poly at ez
      grind
    have ne : w = -line m x y z := by unfold line; grind
    rw [ne,L.opposite _ _ g]
    rw [l] at h
    grind

end LineSections

#print axioms firstRoot
#print axioms secondRoot
#print axioms cut
#print axioms LineSections.opposite
#print axioms LineSections.model
end ThetaWitness.OrdinaryModel
