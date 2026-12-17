import Ambient

namespace ThetaWitness
open ThetaIntersection Lean.Grind
open ThetaCover.Diagram (mapZero mapNeg)
variable {d : Fin 3} {K H : Triple → Plane → Prop}
variable {l : DeckData d K} {t : DeckData (-d) H}

/-- Principal adjunction on the two covers and their factors. Use the
    ordinary projection and a conjugate pair on that summand. -/
structure Polarization (b : Ambient l t) where
  ell : Polar b.rows.align
  ordinary : ell.law.rel .A .Z l.geom.i l.geom.u
  ordinary' : ell.law.rel .B .W t.geom.i t.geom.u
  back : t.geom.A → l.geom.A
  identify : ell.law.rel .A .B b.ident back
  undo : Function.LeftInverse back b.ident
  thetaChange : ThetaChange (l:=l) b.surface.pair ell.law
  equivA : ∀ x, t.ar.FA (b.ident x) = b.ident (l.ar.FA x)
  equivD : ∀ x, t.ar.pi (b.rows.align.ident x) = b.rows.align.ident (l.ar.pi x)
  piOnto : ∀ x, ∃ y, l.ar.pi y = x
  reflection : l.geom.ReflectionTrace
  thirds : ∀ x : l.geom.Z, ∃ y, x = y+y+y

variable {b : Ambient l t}

namespace Polarization
variable (a : Polarization b)
include a

theorem frobenius : a.ell.law.rel .A .A l.ar.FA (fun x => b.ord.ops.S x - l.ar.FA x) := by
  apply a.ell.law.changeMaps a.thetaChange.frobenius (fun _ => rfl)
  intro x
  change b.surface.pair.V x = l.ar.FA x + b.surface.pair.V x - l.ar.FA x
  grind

theorem generator : ∃ f, a.ell.law.rel .A .A b.ord.lam f :=
  ⟨_,a.thetaChange.generator⟩

theorem real : a.ell.law.rel .A .A b.ord.ops.S b.ord.ops.S := by
  apply a.ell.law.changeMaps (a.ell.law.sum a.frobenius (a.ell.law.swap a.frobenius))
  all_goals intro x; grind

theorem imaginary : a.ell.law.rel .A .A b.ord.J (fun x => -b.ord.J x) := by
  obtain ⟨u,hu⟩ := a.generator
  let L := a.ell.law
  have raw : ∃ v, L.rel .A .A b.ord.J v := by
    refine ⟨_,L.changeMaps (L.sum (L.sum (L.scale a.frobenius 2) (L.scale a.real 5))
      (L.scale (L.comp hu a.real) (-4))) ?_ (fun _ => rfl)⟩
    intro x
    rw [OrdinaryData.J,AddCommGroup.sub_eq_add_neg,IntModule.neg_zsmul]
  obtain ⟨v,hv⟩ := raw
  have seven := L.transfer (L.scale hv 7)
    (L.sum a.frobenius (L.scale (L.swap a.frobenius) (-1))) (by
      intro x
      rw [b.ord.seven,OrdinaryData.gap]; grind)
  apply L.changeMaps hv (fun _ => rfl)
  intro x
  obtain ⟨y,rfl⟩ := b.ord.sevenths x
  rw [mapCoeff (L.additive (L.swap hv)),mapCoeff b.ord.add,seven,b.ord.seven,OrdinaryData.gap]
  grind

end Polarization

namespace Ambient
variable (b : Ambient l t)

def T (s : Fin 3) := b.ord.evaluate (numerator d s)
def Tbar (s : Fin 3) (x : l.geom.A) :=
  (52684*signZ s) • x + (-4*signZ d*signZ s) • (-b.ord.J x)

theorem expand (s : Fin 3) (x : l.geom.A) :
    b.T s x = (52684*signZ s) • x + (-4*signZ d*signZ s) • b.ord.J x := by
  simp only [T,OrdinaryData.evaluate,numerator,IntModule.zero_zsmul,AddCommMonoid.add_zero]

theorem norm (s : Fin 3) (x : l.geom.A) : b.Tbar s (b.T s x) = (3*(p+1)) • x := by
  rw [Tbar,b.expand,b.ord.add,mapCoeff b.ord.add,mapCoeff b.ord.add,b.ord.square]
  unfold signZ p R
  split <;> split <;> grind

end Ambient

namespace Polarization
variable (a : Polarization b)
include a

theorem signed (s : Fin 3) : a.ell.law.rel .A .A (b.T s) (b.Tbar s) := by
  apply a.ell.law.changeMaps (a.ell.law.sum (a.ell.law.scale (a.ell.law.one .A) (52684*signZ s))
    (a.ell.law.scale a.imaginary (-4*signZ d*signZ s))) _ (fun _ => rfl)
  exact fun x => (b.expand s x).symm

end Polarization

namespace Ambient
variable (b : Ambient l t)

noncomputable abbrev alg := b.rows.align.rot.action b.ord.ops b.rows.third
noncomputable def dst (v : Points l) : Points t := (b.rows.align.ident v.1,b.rows.align.ident v.2)

def chart (x : l.geom.A) (v : Points l) :=
  l.geom.theta (b.ord.ops.S x, (6:Int) • v.1, (6:Int) • v.2)

noncomputable def imageAt (s : Fin 3) (x : l.geom.A) (v : Points l) :=
  t.geom.theta (b.ident (b.T s x),b.dst (b.alg.act (block d) v))

theorem blockAt (v : Points l) :
    b.rows.apply ((6:Int) • v.1,(6:Int) • v.2) = b.dst (b.alg.act (block d) v) := by
  change _ = b.dst (b.rows.align.rot.act (block d) v)
  simp only [PrymBlock.apply,dst,RotationData.act,b.rows.align.add,
    b.rows.aa _,b.rows.bb _,b.rows.cc _,b.rows.ll _]

theorem chartSplit (x : l.geom.A) (v : Points l) :
    b.chart x v = l.geom.i (b.ord.ops.S x) +
      l.geom.includeP ((6:Int) • v.1,0) + l.geom.includeP (0,(6:Int) • v.2) := by
  rw [chart,l.geom.thetaSplit,AddCommMonoid.add_assoc,← l.geom.includeAdd,
    AddCommMonoid.add_zero,AddCommMonoid.zero_add]

end Ambient

namespace Polarization
variable (a : Polarization b)
include a

theorem onto (z : l.geom.Z) : ∃ x v, b.chart x v = z := by
  obtain ⟨y,hy⟩ := a.thirds z
  obtain ⟨⟨u,v,w⟩,he⟩ := l.geom.liftTriple a.reflection y
  obtain ⟨x,hx⟩ := b.ord.thirds u
  obtain ⟨j,hj⟩ := sixthRoot (s:=l) b.rows.third v
  obtain ⟨k,hk⟩ := sixthRoot (s:=l) b.rows.third w
  refine ⟨b.ord.ops.S x,(j,k),?_⟩
  rw [Ambient.chart,b.ord.ops.square,hx,hj,hk,he,hy]

end Polarization

variable {F : l.geom.Z → t.geom.Z} {G : t.geom.Z → l.geom.Z} {s : Fin 3}

def Along (b : Ambient l t) (s : Fin 3) (F : l.geom.Z → t.geom.Z) :=
  ∀ x v, F (b.chart x v) = b.imageAt s x v

theorem Along.prym (eq : Along b s F) (v : Points l) :
    F (l.geom.includeP ((6:Int) • v.1,(6:Int) • v.2)) =
      t.geom.includeP (b.dst (b.alg.act (block d) v)) := by
  have h := eq 0 v
  rw [Ambient.chart,mapZero b.ord.ops.add,Ambient.imageAt,
    Ambient.T,mapZero (b.ord.evaluateAdd _),mapZero b.add] at h
  exact h

theorem Along.ordinary (eq : Along b s F) (x : l.geom.A) :
    F (l.geom.i (b.ord.ops.S x)) = t.geom.i (b.ident (b.T s x)) := by
  have h := eq x (0,0)
  rw [Ambient.chart,Ambient.imageAt,← b.blockAt] at h
  simp only [IntModule.zsmul_zero,PrymBlock.apply,mapZero b.rows.add11,mapZero b.rows.add12,
    mapZero b.rows.add21,mapZero b.rows.add22,AddCommMonoid.add_zero,
    l.geom.thetaOrigin,t.geom.thetaOrigin] at h
  exact h

namespace Polarization
variable (a : Polarization b)
include a

theorem ordinaryAdj (adj : a.ell.law.rel .Z .W F G) (eq : Along b s F) (z : t.geom.Z) :
    b.ord.ops.S (l.geom.u (G z)) = b.Tbar s (a.back (t.geom.u z)) :=
  a.ell.law.transfer (a.ell.law.comp (a.ell.law.comp a.real a.ordinary) adj)
    (a.ell.law.comp (a.ell.law.comp (a.signed s) a.identify) a.ordinary') eq.ordinary z

theorem ordinaryGram (adj : a.ell.law.rel .Z .W F G) (eq : Along b s F) (z : l.geom.Z) :
    b.ord.ops.S (l.geom.u (G (F z))) = b.ord.ops.S (l.geom.u ((p+1) • z)) := by
  obtain ⟨x,v,rfl⟩ := a.onto z
  have u (g : ThetaCover.Diagram) (i : g.A) (w : g.D × g.D) :
      g.u (g.theta (i,w)) = i+i+i :=
    congrArg Prod.fst (g.polarization i w.1 w.2)
  rw [a.ordinaryAdj adj eq,eq,Ambient.imageAt,u,← b.add,← b.add,a.undo,
    mapCoeff l.geom.uAdd,Ambient.chart,u,mapCoeff b.ord.ops.add,b.ord.ops.add,
    b.ord.ops.add,b.ord.ops.square]
  have add := a.ell.law.additive (a.ell.law.swap (a.signed s))
  rw [add,add,b.norm]
  unfold p
  grind

theorem targetProjection (x : l.geom.A) (v : Points l) :
    a.ell.pull (t.geom.theta (b.ident x,b.dst v)) =
      b.alg.act (sym 2 (-1)) v := by
  have e := congrArg Prod.snd (t.geom.polarization (b.ident x) (b.dst v).1 (b.dst v).2)
  change t.geom.projectP (t.geom.theta (b.ident x,b.dst v)) = weighted (s:=t) (b.dst v) at e
  have dst : weighted (s:=t) (b.dst v) = b.dst (weighted (s:=l) v) := by
    simp only [weighted,Ambient.dst,AddCommGroup.sub_eq_add_neg,b.rows.align.add,
      mapNeg b.rows.align.add]
  rw [Polar.pull,e,dst,b.alg.form]
  exact Prod.ext (a.ell.undo _) (a.ell.undo _)

theorem prymGram (adj : a.ell.law.rel .Z .W F G) (eq : Along b s F) (z : l.geom.Z) :
    b.alg.act (sym 6 0) (l.geom.projectP (G (F z))) =
      b.alg.act (sym 6 0) (l.geom.projectP ((p+1) • z)) := by
  obtain ⟨x,v,rfl⟩ := a.onto z
  have ad := a.ell.columns b.ord.ops a.piOnto (block d) adj eq.prym (F (b.chart x v))
  have scaled := l.geom.projectScale (p+1).toNat (b.chart x v)
  rw [show ((p+1).toNat:Int) = p+1 by decide] at scaled
  have u : l.geom.projectP (b.chart x v) =
      b.alg.act (sym 2 (-1)) (b.alg.act (sym 6 0) v) := by
    rw [b.alg.form,b.alg.scalar]
    exact congrArg Prod.snd (l.geom.polarization _ _ _)
  have product : mm (mm (star (block d)) (sym 2 (-1))) (block d) =
      mm (sym 6 0) (mm (sym (p+1) 0) (mm (sym 2 (-1)) (sym 6 0))) := by
    unfold block
    split <;> rfl
  rw [b.alg.scalar,← ad,scaled,u,← b.alg.scalar (p+1),eq,Ambient.imageAt,a.targetProjection]
  change b.alg.act (star (block d)) _ = _
  rw [← b.alg.compose,← b.alg.compose,product,b.alg.compose,b.alg.compose,b.alg.compose]

end Polarization

namespace Polarization
variable (a : Polarization b)
include a

/-- Taking adjoints a second time recovers the equality on the three
    inclusions. This needs no cancellation of an integer on torsion. -/
theorem full (adj : a.ell.law.rel .Z .W F G) (eq : Along b s F) (z : l.geom.Z) :
    G (F z) = (p+1) • z := by
  let L := a.ell.law
  have gram := L.comp adj (L.swap adj)
  have scalar := L.scale (L.one .Z) (p+1)
  have leg := L.comp a.real a.ordinary
  have ordinary := L.transfer (L.comp gram (L.swap leg))
    (L.comp scalar (L.swap leg)) (a.ordinaryGram adj eq)
  have six := L.scale (L.one .D) 6
  have first := L.comp six a.ell.srcOne
  have second := L.comp six a.ell.srcTwo
  have both (u : l.geom.Z) := a.prymGram adj eq u
  simp only [b.alg.scalar] at both
  have left := L.transfer (L.comp gram (L.swap first)) (L.comp scalar (L.swap first))
    (fun u => congrArg Prod.fst (both u))
  have right := L.transfer (L.comp gram (L.swap second)) (L.comp scalar (L.swap second))
    (fun u => congrArg Prod.snd (both u))
  obtain ⟨x,v,rfl⟩ := a.onto z
  rw [b.chartSplit,L.additive gram,L.additive gram,ordinary,left,right,
    IntModule.zsmul_add,IntModule.zsmul_add]

end Polarization

#print axioms Polarization.frobenius
#print axioms Polarization.generator
#print axioms Polarization.real
#print axioms Polarization.imaginary
#print axioms Ambient.expand
#print axioms Ambient.norm
#print axioms Polarization.signed
#print axioms Ambient.blockAt
#print axioms Ambient.chartSplit
#print axioms Polarization.onto
#print axioms Along.prym
#print axioms Along.ordinary
#print axioms Polarization.ordinaryAdj
#print axioms Polarization.ordinaryGram
#print axioms Polarization.targetProjection
#print axioms Polarization.prymGram
#print axioms Polarization.full

end ThetaWitness
