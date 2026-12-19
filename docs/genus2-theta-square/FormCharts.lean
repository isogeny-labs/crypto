import BackDifferential
import CurveSmooth
import LineRank
import PlaneForms

/-! Rational data on one chart of the completed double cover. -/
noncomputable section
open Polynomial AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
open ThetaSquare.Sections
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra

abbrev canonicalPatch : Patch c := (0, 2)
abbrev forms := lineModule c (canonicalPatch c)

structure FormChart (U : (scheme c).Opens) where
  f : K[X]
  p : Plane.A f →+* FF c
  constant : ∀ t, p (Plane.base _ t) = ground c t
  regular : ∀ z x, x ∈ U → p z ∈ stalkRing c x
  fraction : ∀ x, x ∈ U → ∀ r ∈ stalkRing c x,
    ∃ a b, Chart.UnitAt (stalkRing c x) (p b) ∧ p b * r = p a
  frame : (FF c)ˣ
  test : ∀ x ∈ U, ∀ r, germ c 0 x r ↔ germ c (canonicalPatch c) x (frame.val*r)
  scaled : ∀ z, diff c (p z) = p (Plane.slope f z) * frame.val
  coprime : IsCoprime f f.derivative

theorem front_coprime [IsAlgClosed K] : IsCoprime c.f c.f.derivative := by
  rw [Polynomial.isCoprime_iff_aeval_ne_zero_of_isAlgClosed K K]
  intro x
  change c.f.eval x ≠ 0 ∨ c.f.derivative.eval x ≠ 0
  exact or_iff_not_imp_left.mpr (fun t => c.simple x (not_not.mp t))

def frontForms [IsAlgClosed K] : FormChart c (firstOpen c) where
  f := c.f
  p := inc c
  constant t := congrArg (inc c) (Plane.incl_C c.f t).symm
  regular z _ h := by
    obtain ⟨P,rfl⟩ := h
    exact Chart.base_mem (FF c) P z
  fraction x hx r hr := by
    obtain ⟨P,rfl⟩ := hx
    obtain ⟨a,b,h,e⟩ := (Chart.regular_iff (FF c) P r).mp hr
    have u := (Chart.avoids (FF c) P b).mp h
    exact ⟨a,b,u, (mul_comm _ _).trans ((eq_div_iff u.1).mp e)⟩
  frame := 1
  test x h r := by
    obtain ⟨P,rfl⟩ := h
    rw [Units.val_one,one_mul]
    rfl
  scaled z := by rw [Units.val_one,mul_one]; exact diff_inc c _
  coprime := front_coprime c

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.frontForms
