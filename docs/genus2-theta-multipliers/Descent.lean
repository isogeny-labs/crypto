import Pullback

namespace ThetaWitness
open ThetaIntersection Lean.Grind

/-- M and L are the Hom sets from the source Jacobian and its covering
    product to the target Jacobian. P is the Hom group to the source dual.
    Realization in the principal coordinates is faithful on P. -/
structure Covers (dir : Fin 3) (M L P : Type) where
  left : Triple → Plane → Prop
  right : Triple → Plane → Prop
  leftKer : DeckData dir left
  rightKer : DeckData (-dir) right
  ambient : Ambient leftKer rightKer
  polar : Polarization ambient
  point : M → leftKer.geom.Z → rightKer.geom.Z
  dual : M → rightKer.geom.Z → leftKer.geom.Z
  adjoint : ∀ f, polar.ell.law.rel .Z .W (point f) (dual f)
  h : Fin 3 → L
  pre : M → L
  eval : L → leftKer.geom.Product → rightKer.geom.Z
  preEval : ∀ f x, eval (pre f) x = point f (ambient.ord.roots.chart.cover x)
  composite : ∀ s x, s ≠ 0 → eval (h s) x = rightKer.geom.theta (ambient.move s x)
  quotient : ∀ l, (∀ x, ambient.ord.roots.chart.cover x = 0 → eval l x = 0) → ∃ f, pre f = l
  lambda : P
  pullTarget : M → P
  scaleP : Int → P → P
  form : P → leftKer.geom.Z → leftKer.geom.Z
  faithful : Function.Injective form
  pull : ∀ f z, form (pullTarget f) z = dual f (point f z)
  principal : ∀ k z, form (scaleP k lambda) z = k • z

variable {dir : Fin 3} {M L P : Type}

theorem factorThroughCover (h : Covers dir M L P) (hd : dir ≠ 0) :
    ∃ s : Fin 3, s ≠ 0 ∧ ∃ f : M, h.pre f = h.h s := by
  obtain ⟨g,hg,_,src⟩ := kernelGraph (factorKernels h.leftKer hd)
  obtain ⟨g',hg',_,tgt⟩ := kernelGraph (factorKernels h.rightKer
    ((by decide : ∀ b : Fin 3, b ≠ 0 → -b ≠ 0) dir hd))
  obtain ⟨s,hs,matchAll⟩ := mapsKernel hd hg hg'
  refine ⟨s,hs,h.quotient (h.h s) ?_⟩
  intro x hx
  obtain ⟨w,z,hz,rfl⟩ := (h.ambient.ord.roots.chart.coverKernel hd x).mp hx
  obtain ⟨z',target,eq⟩ := matchAll w z ((src _ _).mp hz)
  rw [antiAction dir hd] at eq
  have zEq : prym dir z = z' := congrArg (fun y : (Bool × Plane) × (Bool × Plane) => y.1.2) eq
  rw [h.composite s _ hs]
  apply h.ambient.vanish hd s w z
  rw [zEq]
  exact (tgt _ _).mpr target

theorem onChart (h : Covers dir M L P) {s : Fin 3} {f : M}
    (hs : s ≠ 0) (hf : h.pre f = h.h s) : Along h.ambient s (h.point f) := by
  intro x v
  have eq := h.preEval f (x,(6:Int) • v.1,(6:Int) • v.2)
  rw [hf,h.composite s _ hs,Ambient.move,h.ambient.blockAt] at eq
  exact eq.symm

/-- Realize the two forms on points and use the computed full multiplier. -/
theorem polarizedDescent (h : Covers dir M L P) (hd : dir ≠ 0) :
    ∃ f : M, h.pullTarget f = h.scaleP (p+1) h.lambda ∧
      ∃ s : Fin 3, s ≠ 0 ∧ h.pre f = h.h s := by
  obtain ⟨s,hs,f,hf⟩ := factorThroughCover h hd
  refine ⟨f,h.faithful ?_,s,hs,hf⟩
  funext z
  rw [h.pull,h.principal]
  exact h.polar.full (h.adjoint f) (onChart h hs hf) z

#print axioms factorThroughCover
#print axioms onChart
#print axioms polarizedDescent

end ThetaWitness
