import Clearing
import Sections

namespace ThetaWitness
open ThetaIntersection ThetaSections Lean.Grind

variable {dir : Fin 3} {K H : Triple → Plane → Prop}
variable {l : DeckData dir K} {t : DeckData (-dir) H}
variable {b : Ambient l t} {a : Polarization b}

/-- Geometric inputs on both Jacobians. The finite cover is multiplication
    by 18 on the source. The adjoint relation describes geometric
    homomorphisms, with no condition about their fields of definition. -/
structure Models (a : Polarization b) where
  k : Type
  [field : Field k]
  sigma : Frobenius k
  source : Space k l.geom.Z
  target : Space k t.geom.Z
  src : Model sigma source l.ar.F
  dst : Model sigma target t.ar.F
  cover : FiniteCover source (fun z => (18:Int) • z)
  regular : ∀ {f g}, a.ell.law.rel .Z .W f g → Regular source target f
  adjoint : ∀ f, (∀ x y, f (x+y) = f x + f y) → Regular source target f →
    ∃ g, a.ell.law.rel .Z .W f g

attribute [instance] Models.field

/-- An additive map that pulls back geometric regular functions and
    base sections on the respective opens. -/
structure Hom (m : Models a) where
  point : l.geom.Z → t.geom.Z
  add : ∀ x y, point (x+y) = point x + point y
  regular : Regular m.source m.target point
  definedOver : Model.Defined m.src m.dst point
  equiv : ∀ x, t.ar.F (point x) = point (l.ar.F x)

namespace Hom
variable {m : Models a} (f : Hom m)

noncomputable def dual : t.geom.Z → l.geom.Z :=
  Classical.choose (m.adjoint f.point f.add f.regular)

theorem adjoint : a.ell.law.rel .Z .W f.point f.dual :=
  Classical.choose_spec (m.adjoint f.point f.add f.regular)

theorem ext {g : Hom m} (e : f.point = g.point) : f = g := by
  cases f; cases g; cases e; rfl

end Hom

theorem Models.descend (m : Models a) (F : l.geom.Z → t.geom.Z)
    (add : ∀ x y, F (x+y) = F x + F y) (rat : ∀ x, t.ar.F (F x) = F (l.ar.F x))
    (col : a.Columns F) : ∃ f : Hom m, f.point = F := by
  obtain ⟨g,hg⟩ := a.multiple add col
  have reg : Regular m.source m.target F := m.cover.cancel (m.regular hg)
  exact ⟨⟨F,add,reg,Model.descend m.src m.dst reg rat,rat⟩,rfl⟩

/-- P represents geometric homomorphisms from the source to its dual
    in principal coordinates. -/
structure Covers (dir : Fin 3) (P : Type) where
  left : Triple → Plane → Prop
  right : Triple → Plane → Prop
  leftKer : DeckData dir left
  rightKer : DeckData (-dir) right
  ambient : Ambient leftKer rightKer
  polar : Polarization ambient
  models : Models polar
  lambda : P
  pullTarget : Hom models → P
  scaleP : Int → P → P
  form : P → leftKer.geom.Z → leftKer.geom.Z
  faithful : Function.Injective form
  pull : ∀ f z, form (pullTarget f) z = f.dual (f.point z)
  principal : ∀ k z, form (scaleP k lambda) z = k • z

variable {P : Type}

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

theorem factorThroughCover (m : Models a) (hd : dir ≠ 0) :
    ∃ s : Fin 3, s ≠ 0 ∧ ∃ f : Hom m, Along b s f.point ∧
      ∀ g : Hom m, Along b s g.point → f = g := by
  obtain ⟨s,hs,F,along,add,rat,cols,unique⟩ := pointWitness a hd
  obtain ⟨f,ef⟩ := m.descend F add rat cols
  refine ⟨s,hs,f,ef.symm ▸ along,?_⟩
  intro g hg
  exact f.ext (ef.trans (unique _ hg).symm)

theorem multiplierOnPoints (m : Models a) (hd : dir ≠ 0) :
    ∃ f : Hom m, (∀ z, f.dual (f.point z) = (p+1) • z) ∧
      ∃ s : Fin 3, s ≠ 0 ∧ Along b s f.point := by
  obtain ⟨s,hs,f,hf,_⟩ := factorThroughCover m hd
  exact ⟨f,a.full f.adjoint hf,s,hs,hf⟩

theorem polarizedDescent (h : Covers dir P) (hd : dir ≠ 0) :
    ∃ f : Hom h.models, h.pullTarget f = h.scaleP (p+1) h.lambda ∧
      ∃ s : Fin 3, s ≠ 0 ∧ Along h.ambient s f.point := by
  obtain ⟨f,hf,rest⟩ := multiplierOnPoints h.models hd
  refine ⟨f,h.faithful ?_,rest⟩
  funext z
  rw [h.pull,h.principal,hf]


#print axioms Hom.adjoint
#print axioms Hom.ext
#print axioms Models.descend
#print axioms pointWitness
#print axioms factorThroughCover
#print axioms multiplierOnPoints
#print axioms polarizedDescent

end ThetaWitness
