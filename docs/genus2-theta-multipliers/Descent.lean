import Rationality

namespace ThetaWitness
open ThetaIntersection Lean.Grind

/-- M is the set of base-field homomorphisms between the two Jacobians.
    P is the Hom group to the source dual. Realization asks for geometric
    descent through the chart and descent of a Frobenius-equivariant map
    to the base field. No ambient composite morphisms are supplied. -/
structure Covers (dir : Fin 3) (M P : Type) where
  left : Triple → Plane → Prop
  right : Triple → Plane → Prop
  leftKer : DeckData dir left
  rightKer : DeckData (-dir) right
  ambient : Ambient leftKer rightKer
  polar : Polarization ambient
  point : M → leftKer.geom.Z → rightKer.geom.Z
  dual : M → rightKer.geom.Z → leftKer.geom.Z
  adjoint : ∀ f, polar.ell.law.rel .Z .W (point f) (dual f)
  realize : ∀ f : leftKer.geom.Z → rightKer.geom.Z, (∀ x y, f (x+y) = f x + f y) →
    (∀ x, rightKer.ar.F (f x) = f (leftKer.ar.F x)) →
    polar.Columns f → ∃ u : M, point u = f
  lambda : P
  pullTarget : M → P
  scaleP : Int → P → P
  form : P → leftKer.geom.Z → leftKer.geom.Z
  faithful : Function.Injective form
  pull : ∀ f z, form (pullTarget f) z = dual f (point f z)
  principal : ∀ k z, form (scaleP k lambda) z = k • z

variable {dir : Fin 3} {M P : Type}

/-- Construct the additive equivariant map before introducing any
    type of rational morphisms or a geometric realization principle. -/
theorem pointWitness {K H : Triple → Plane → Prop}
    {l : DeckData dir K} {t : DeckData (-dir) H}
    {b : Ambient l t} (a : Polarization b) (hd : dir ≠ 0) :
    ∃ s : Fin 3, s ≠ 0 ∧ ∃ F : l.geom.Z → t.geom.Z,
      Along b s F ∧ (∀ x y, F (x+y) = F x + F y) ∧
      (∀ x, t.ar.F (F x) = F (l.ar.F x)) ∧ a.Columns F ∧
      ∀ G, Along b s G → G = F := by
  obtain ⟨g,hg,_,src⟩ := kernelGraph (factorKernels l hd)
  obtain ⟨g',hg',_,tgt⟩ := kernelGraph (factorKernels t
    ((by decide : ∀ b : Fin 3, b ≠ 0 → -b ≠ 0) dir hd))
  obtain ⟨s,hs,matchAll⟩ := mapsKernel hd hg hg'
  suffices ker : ∀ x : l.geom.Product, b.ord.roots.chart.cover x = 0 →
      t.geom.theta (b.move s x) = 0 by
    have reduced : ∀ x v, b.chart x v = 0 → b.imageAt s x v = 0 := by
      intro x v hx
      have eq := ker (x,(6:Int) • v.1,(6:Int) • v.2) hx
      rw [Ambient.move,b.blockAt] at eq
      exact eq
    obtain ⟨F,along⟩ := a.chooseMap reduced
    refine ⟨s,hs,F,along,a.additive along,a.rational hd along,a.columns along,?_⟩
    intro G other
    funext z
    obtain ⟨x,v,rfl⟩ := a.onto z
    rw [other,along]
  intro x hx
  obtain ⟨w,z,hz,rfl⟩ := (b.ord.roots.chart.coverKernel hd x).mp hx
  obtain ⟨z',target,eq⟩ := matchAll w z ((src _ _).mp hz)
  rw [antiAction dir hd] at eq
  have zEq : prym dir z = z' := congrArg (fun y : (Bool × Plane) × (Bool × Plane) => y.1.2) eq
  apply b.vanish hd s w z
  rw [zEq]
  exact (tgt _ _).mpr target

theorem factorThroughCover (h : Covers dir M P) (hd : dir ≠ 0) :
    ∃ s : Fin 3, s ≠ 0 ∧ ∃ f : M, Along h.ambient s (h.point f) := by
  obtain ⟨s,hs,F,along,add,rat,cols,_⟩ := pointWitness h.polar hd
  obtain ⟨f,ef⟩ := h.realize F add rat cols
  exact ⟨s,hs,f,ef.symm ▸ along⟩

/-- Realize the two forms on points and use the computed full multiplier. -/
theorem polarizedDescent (h : Covers dir M P) (hd : dir ≠ 0) :
    ∃ f : M, h.pullTarget f = h.scaleP (p+1) h.lambda ∧
      ∃ s : Fin 3, s ≠ 0 ∧ Along h.ambient s (h.point f) := by
  obtain ⟨s,hs,f,hf⟩ := factorThroughCover h hd
  refine ⟨f,h.faithful ?_,s,hs,hf⟩
  funext z
  rw [h.pull,h.principal]
  exact h.polar.full (h.adjoint f) hf z

#print axioms pointWitness
#print axioms factorThroughCover
#print axioms polarizedDescent

end ThetaWitness
