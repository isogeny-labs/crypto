import Intersection
import Ordinary

namespace ThetaWitness
open ThetaIntersection Lean.Grind
variable {d : Fin 3} {K H : Triple → Plane → Prop}

/-- The four entries of the proposed Prym block, in the same sixfold
    quaternion convention as for competitors. -/
structure PrymBlock (l : DeckData d K) (t : DeckData (-d) H) where
  align : Alignment l t
  third : ∀ x : l.geom.D, ∃ y, x = y+y+y
  f11 : l.geom.D → t.geom.D
  f12 : l.geom.D → t.geom.D
  f21 : l.geom.D → t.geom.D
  f22 : l.geom.D → t.geom.D
  add11 : ∀ x y, f11 (x+y) = f11 x + f11 y
  add12 : ∀ x y, f12 (x+y) = f12 x + f12 y
  add21 : ∀ x y, f21 (x+y) = f21 x + f21 y
  add22 : ∀ x y, f22 (x+y) = f22 x + f22 y
  aa : align.Represents (block d).1 f11
  bb : align.Represents (block d).2.1 f12
  cc : align.Represents (block d).2.2.1 f21
  ll : align.Represents (block d).2.2.2 f22

variable {l : DeckData d K} {t : DeckData (-d) H}

def PrymBlock.apply (b : PrymBlock l t) (v : l.geom.D × l.geom.D) :=
  (b.f11 v.1 + b.f12 v.2,b.f21 v.1 + b.f22 v.2)

theorem PrymBlock.anti (b : PrymBlock l t) (a : Factors l) (hd : d ≠ 0) (z : Plane) :
    b.apply (l.ell z,-l.ell z) = (t.ell (prym d z),-t.ell (prym d z)) := by
  obtain ⟨r⟩ := b.align.existsPair a b.third
  have eq := antiAction d hd z
  have top := (liftValue (difference (b.align.entry a r b.aa) (b.align.entry a r b.bb)) z).2
  have bot := (liftValue (difference (b.align.entry a r b.cc) (b.align.entry a r b.ll)) z).2
  change b.f11 (l.ell z) - b.f12 (l.ell z) = t.ell (onAnti (block d) z).1.2 at top
  change b.f21 (l.ell z) - b.f22 (l.ell z) = t.ell (onAnti (block d) z).2.2 at bot
  rw [eq] at top bot
  simp only [apply,ThetaCover.Diagram.mapNeg b.add12,ThetaCover.Diagram.mapNeg b.add22,
    ← AddCommGroup.sub_eq_add_neg,top,bot]
  exact Prod.ext rfl (negChart (b.align.target (r.frame a)) _).symm

/-- On the common ordinary surface only the three-torsion labels need
    identification. The target lists the two summands in reverse order. -/
structure Ambient (l : DeckData d K) (t : DeckData (-d) H) where
  ord : OrdinaryData l
  ident : l.geom.A → t.geom.A
  add : ∀ x y, ident (x+y) = ident x + ident y
  basis : ∀ v, ident (l.ar.read v) = t.ar.read (v.2,v.1)
  rows : PrymBlock l t

namespace Ambient
variable (b : Ambient l t)

def move (s : Fin 3) (x : l.geom.Product) : t.geom.Product :=
  (b.ident (b.ord.evaluate (numerator d s) x.1),b.rows.apply x.2)

theorem transfer (hd : d ≠ 0) (s : Fin 3) (w : Lift) (z : Plane) :
    b.move s (b.ord.roots.chart.point w z) =
      (b.ident (b.ord.roots.read (image s w)),t.ell (prym d z),-t.ell (prym d z)) := by
  change (b.ident (b.ord.evaluate (numerator d s) (b.ord.roots.read w)),
    b.rows.apply (l.ell z,-l.ell z)) = _
  rw [Roots.imageRead,b.rows.anti b.ord.ops hd]

theorem vanish (hd : d ≠ 0) (s : Fin 3) (w : Lift) (z : Plane)
    (target : graphAt H ((image s w).2,(image s w).1) (prym d z)) :
    t.geom.theta (b.move s (b.ord.roots.chart.point w z)) = 0 := by
  obtain ⟨i,j,k,he,hk⟩ := target
  have ef : image s w = ThetaTwist.inc ((0,k),(i,j)) :=
    congrArg (fun x : Lift => (x.2,x.1)) he
  rw [b.transfer hd,ef,Roots.incRead,b.basis]
  exact (t.coords _ _).mp hk

end Ambient

/-- Interface to a pair of polarized isogeny presentations. M is the type of
    base-field homomorphisms between the two Jacobians. L is the type from
    the source product to the target Jacobian. P and U are homomorphisms to the duals of
    the source Jacobian and source product. No map in M is supplied. -/
structure Covers (dir : Fin 3) (M L P U : Type) where
  left : Triple → Plane → Prop
  right : Triple → Plane → Prop
  leftKer : DeckData dir left
  rightKer : DeckData (-dir) right
  ambient : Ambient leftKer rightKer
  /- h_s = Θ_target ∘ move_s. pre f means f ∘ d. -/
  h : Fin 3 → L
  pre : M → L
  eval : L → leftKer.geom.Product → rightKer.geom.Z
  composite : ∀ s x, s ≠ 0 → eval (h s) x = rightKer.geom.theta (ambient.move s x)
  quotient : ∀ l, (∀ x, ambient.ord.roots.chart.cover x = 0 → eval l x = 0) → ∃ f, pre f = l
  /- Pullback into the dual Hom groups. rep encodes the form multiplied
     by 36 in the coordinates used in gram36. -/
  lambda : P
  pullTarget : M → P
  pullLift : L → U
  pullD : P → U
  rep : Form → U
  scaleP : Int → P → P
  scaleU : Int → U → U
  functorial : ∀ f, pullD (pullTarget f) = pullLift (pre f)
  cancel : Function.Injective pullD
  linear : ∀ n x, pullD (scaleP n x) = scaleU n (pullD x)
  homogeneous : ∀ n v, rep (timesForm n v) = scaleU n (rep v)
  inputForm : ∀ n x y, leftKer.geom.GramAt n x y →
    pullD lambda = rep (gramAt36 n x y (0,1,0,0) (sym 6 0))
  outputForm : ∀ n x y, rightKer.geom.GramAt n x y → ∀ s, s ≠ 0 →
    pullLift (h s) = rep (gramAt36 n x y (numerator dir s) (block dir))

variable {dir : Fin 3} {M L P U : Type}

theorem factorThroughCover (h : Covers dir M L P U) (hd : dir ≠ 0) :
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

/-- Existence of a morphism with the polarization equality. The argument
    factors an actual ambient morphism via the quotient law, then cancels d*. -/
theorem polarizedDescent (h : Covers dir M L P U) (hd : dir ≠ 0) :
    ∃ f : M, h.pullTarget f = h.scaleP (p+1) h.lambda ∧
      ∃ s : Fin 3, s ≠ 0 ∧ h.pre f = h.h s := by
  obtain ⟨s,hs,f,hf⟩ := factorThroughCover h hd
  refine ⟨f,h.cancel ?_,s,hs,hf⟩
  calc
    h.pullD (h.pullTarget f) = h.pullLift (h.pre f) := h.functorial f
    _ = h.pullLift (h.h s) := congrArg h.pullLift hf
    _ = h.rep (targetGram dir s) := h.outputForm 3 2 (-1) h.rightKer.geom.coefficients s hs
    _ = h.rep (timesForm (p+1) sourceGram) := congrArg h.rep (gramIdentity dir s hd hs)
    _ = h.scaleU (p+1) (h.rep sourceGram) := h.homogeneous _ _
    _ = h.scaleU (p+1) (h.pullD h.lambda) := congrArg (h.scaleU (p+1)) (h.inputForm 3 2 (-1) h.leftKer.geom.coefficients).symm
    _ = h.pullD (h.scaleP (p+1) h.lambda) := (h.linear _ _).symm

#print axioms PrymBlock.anti
#print axioms Ambient.transfer
#print axioms Ambient.vanish
#print axioms factorThroughCover
#print axioms polarizedDescent

end ThetaWitness
