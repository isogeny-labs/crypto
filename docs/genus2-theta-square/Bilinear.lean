import ModuleSections
import Mathlib.Topology.Sheaves.SheafCondition.UniqueGluing

/-! Bilinear pairings of modules on all opens. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.ModuleData
variable {X : TopCat} {O : TopCat.Presheaf RingCat X}
variable (M N L : ModuleData O)

/-- Bilinear sections compatible with restriction. -/
structure Pairing where
  app : ∀ U, M.obj U → N.obj U → L.obj U
  addLeft : ∀ U s t y, app U (s+t) y = app U s y + app U t y
  addRight : ∀ U x s t, app U x (s+t) = app U x s + app U x t
  smulLeft : ∀ U (r : O.obj (op U)) x y, app U (r • x) y = r • app U x y
  smulRight : ∀ U (r : O.obj (op U)) x y, app U x (r • y) = r • app U x y
  natural : ∀ {U V} (i : V ≤ U) x y, L.res i (app U x y) = app V (M.res i x) (N.res i y)

variable {M N L} {P : ModuleData O}

namespace Pairing
variable (b : Pairing M N L) (g : Pairing M N P)

/-- One vector spans the first module and pairing with it identifies the second
module with the target. Only a local condition will be imposed. -/
def BasisAt (U : Opens X) : Prop :=
  ∃ m : M.obj U, (∀ x : M.obj U, ∃ r : O.obj (op U), r • m = x) ∧
    Function.Bijective (b.app U m)

structure Cover where
  chart : X → Opens X
  center : ∀ p, p ∈ chart p
  basis : ∀ p V, V ≤ chart p → b.BasisAt V

variable {b}

theorem unambiguous {U : Opens X} (h : b.BasisAt U)
    (s x : M.obj U) (t y : N.obj U) (e : b.app U s t = b.app U x y) :
    g.app U s t = g.app U x y := by
  obtain ⟨m,a,c⟩ := h
  obtain ⟨r,rfl⟩ := a s
  obtain ⟨w,rfl⟩ := a x
  rw [b.smulLeft,b.smulLeft,← b.smulRight,← b.smulRight] at e
  rw [g.smulLeft,g.smulLeft,← g.smulRight,← g.smulRight,c.injective e]

def small {U : Opens X} (h : b.BasisAt U) : L.obj U → P.obj U :=
  fun t => g.app U h.choose ((h.choose_spec.2.surjective t).choose)

theorem small_app {U : Opens X} (h : b.BasisAt U) (s : M.obj U) (t : N.obj U) :
    small g h (b.app U s t) = g.app U s t :=
  unambiguous g h _ _ _ _ (h.choose_spec.2.surjective _).choose_spec

theorem small_natural {U V : Opens X} (h : b.BasisAt U) (k : b.BasisAt V)
    (i : V ≤ U) (t : L.obj U) :
    P.res i (small g h t) = small g k (L.res i t) := by
  obtain ⟨y,rfl⟩ := h.choose_spec.2.surjective t
  rw [small_app,g.natural,b.natural,small_app]

theorem small_add {U : Opens X} (h : b.BasisAt U) (s t : L.obj U) :
    small g h (s+t) = small g h s + small g h t := by
  obtain ⟨x,rfl⟩ := h.choose_spec.2.surjective s
  obtain ⟨y,rfl⟩ := h.choose_spec.2.surjective t
  rw [← b.addRight,small_app,g.addRight,small_app,small_app]

theorem small_smul {U : Opens X} (h : b.BasisAt U) (r : O.obj (op U)) (s : L.obj U) :
    small g h (r • s) = r • small g h s := by
  obtain ⟨x,rfl⟩ := h.choose_spec.2.surjective s
  rw [← b.smulRight,small_app,g.smulRight,small_app]

end Pairing
end ThetaSquare.ModuleData
